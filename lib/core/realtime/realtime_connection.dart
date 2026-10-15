import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:palvo/core/config/api_config.dart';
import 'package:palvo/features/auth/models/auth_tokens.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

/// A server → client event, e.g. `message:new`, with its JSON payload.
class RealtimeEvent {
  final String name;
  final Map<String, dynamic> data;

  const RealtimeEvent(this.name, this.data);
}

/// The live updates the repositories listen to. Screens don't use it
/// directly.
abstract class RealtimeConnection {
  /// Every server event (see palvo-api `app/realtime/broadcast.py`).
  Stream<RealtimeEvent> get events;

  /// Fires on every connection after the first. Events sent while we were
  /// disconnected are lost, so listeners should refetch what they show.
  Stream<void> get reconnected;

  /// Sends a client event. Dropped while disconnected.
  void emit(String event, Map<String, dynamic> data);

  void close();
}

/// The Socket.IO connection to palvo-api, mounted at `/ws`.
///
/// Receive-mostly, like palvo-web: messages are sent over REST and the API
/// broadcasts each change to everyone who can see the channel, including our
/// own socket. Only `typing` is sent here, because it isn't stored.
///
/// The access token is read on every (re)connect and sent as
/// `auth: {token}`, never in the URL. A socket lives no longer than the token
/// it connected with, so it reconnects with a fresh one shortly before that
/// one expires, and again whenever the server sends `auth:expired` or refuses
/// the connection. While signed in it never gives up: socket.io retries
/// network drops itself, and after a server-side disconnect or a refusal we
/// retry with a backoff.
///
/// The OS suspends sockets in the background anyway, so it disconnects when
/// the app is paused and reconnects (and fires [reconnected]) on resume.
class SocketIoConnection implements RealtimeConnection {
  /// Our own retries (when socket.io won't retry by itself): 0.5 s, 1 s,
  /// 2 s, … up to 30 s.
  static const _retryBase = Duration(milliseconds: 500);
  static const _retryMax = Duration(seconds: 30);

  /// Reconnect with a new token this long before the current one expires.
  static const _renewAhead = Duration(seconds: 30);

  /// Events the connection handles itself rather than passing on.
  static const _authExpired = 'auth:expired';
  static const _forceLogout = 'force_logout';
  static const _accessRemoved = 'access_removed';

  final Future<AuthTokens?> Function() _readTokens;

  /// Refreshes the token pair; false if offline or the session has ended
  /// (which signs the user out).
  final Future<bool> Function() _refreshSession;

  /// Signs the user out, e.g. after `force_logout`.
  final Future<void> Function() _endSession;

  late final io.Socket _socket;
  late final AppLifecycleListener _lifecycle;

  final _events = StreamController<RealtimeEvent>.broadcast();
  final _reconnected = StreamController<void>.broadcast();

  bool _everConnected = false;
  bool _closed = false;
  bool _paused = false;

  /// The server ended this user's sessions; signing out closes us next.
  bool _sessionEnded = false;

  /// Nothing should (re)connect.
  bool get _stopped => _closed || _paused || _sessionEnded;

  /// True from `auth:expired` until the refresh behind it settles.
  bool _renewing = false;

  /// True while [_restart] drops the socket on purpose.
  bool _restarting = false;

  /// The access token sent with the latest attempt, and the last one the
  /// server refused (so each token is refreshed at most once).
  String? _sentToken;
  String? _refusedToken;

  int _retries = 0;
  Timer? _retryTimer;
  Timer? _renewTimer;

  SocketIoConnection({
    required Future<AuthTokens?> Function() readTokens,
    required Future<bool> Function() refreshSession,
    required Future<void> Function() endSession,
    String url = ApiConfig.baseUrl,
  }) : _readTokens = readTokens,
       _refreshSession = refreshSession,
       _endSession = endSession {
    _socket = io.io(
      url,
      io.OptionBuilder()
          .setPath('/ws')
          .setTransports(['websocket'])
          .disableAutoConnect()
          // A fresh manager per sign-in, not one cached by URL.
          .enableForceNew()
          .build(),
    );
    // Called on every connection attempt, so it always sends the latest
    // token.
    _socket.auth = (dynamic send) =>
        _authPayload().then((payload) => send(payload));
    _socket
      ..onConnect((_) => _onConnect())
      ..onDisconnect(_onDisconnect)
      ..onConnectError((error) => _onConnectError(error))
      ..onAny(_onEvent);
    _lifecycle = AppLifecycleListener(onPause: _onPause, onResume: _onResume);
    _socket.connect();
  }

  @override
  Stream<RealtimeEvent> get events => _events.stream;

  @override
  Stream<void> get reconnected => _reconnected.stream;

  @override
  void emit(String event, Map<String, dynamic> data) {
    if (_socket.connected) _socket.emit(event, data);
  }

  @override
  void close() {
    if (_closed) return;
    _closed = true;
    _retryTimer?.cancel();
    _renewTimer?.cancel();
    _lifecycle.dispose();
    _socket.dispose();
    _events.close();
    _reconnected.close();
  }

  Future<Map<String, String>> _authPayload() async {
    AuthTokens? tokens;
    try {
      tokens = await _readTokens();
    } catch (_) {
      // Unreadable storage: the server refuses the empty token below.
    }
    _sentToken = tokens?.accessToken;
    _scheduleRenew(tokens);
    return {'token': _sentToken ?? ''};
  }

  void _onConnect() {
    _retries = 0;
    _refusedToken = null;
    if (_everConnected) _reconnected.add(null);
    _everConnected = true;
  }

  void _onDisconnect(dynamic reason) {
    if (_stopped || _restarting || _renewing) return;
    debugPrint('[palvo] live updates disconnected: $reason');
    // socket.io retries network drops itself. After a server-side disconnect
    // (e.g. removed from a space) it doesn't, so we do: the server then only
    // rejoins the spaces they still belong to.
    if (!_socket.active) _scheduleRetry();
  }

  Future<void> _onConnectError(dynamic error) async {
    // Network trouble (or a sleeping server): socket.io keeps retrying.
    if (_stopped || _socket.active) return;

    final code = error is Map ? error['message'] : '$error';
    debugPrint('[palvo] live updates refused: $code');
    if (code == _accessRemoved) {
      await _endSession();
      return;
    }
    // Refused by the server (expired or revoked token). Refresh once per
    // token, then keep retrying with a backoff; if the session is really
    // over, the refresh signs the user out.
    final sent = _sentToken;
    if (sent != _refusedToken) {
      _refusedToken = sent;
      if (await _hasNewToken(sent)) {
        if (!_stopped) _socket.connect();
        return;
      }
    }
    _scheduleRetry();
  }

  void _onEvent(String event, [dynamic data]) {
    switch (event) {
      case _authExpired:
        _renew();
      case _forceLogout:
        // Every session of this user was ended; the server disconnects next.
        _sessionEnded = true;
        _retryTimer?.cancel();
        _renewTimer?.cancel();
        _endSession();
      default:
        if (_closed) return;
        if (data is Map) {
          _events.add(RealtimeEvent(event, data.cast<String, dynamic>()));
        }
    }
  }

  /// A token other than [sent] is stored (a REST call refreshed it), or a
  /// refresh succeeded.
  Future<bool> _hasNewToken(String? sent) async {
    try {
      final current = (await _readTokens())?.accessToken;
      if (current != null && current != sent) return true;
    } catch (_) {
      return false;
    }
    return _refreshSession();
  }

  void _scheduleRenew(AuthTokens? tokens) {
    _renewTimer?.cancel();
    if (tokens == null) return;
    var delay = tokens.expiresAt.difference(DateTime.now()) - _renewAhead;
    if (delay.isNegative) delay = Duration.zero;
    _renewTimer = Timer(delay, _renew);
  }

  /// Our token expired or is about to: reconnect with a fresh one.
  Future<void> _renew() async {
    if (_stopped || _renewing) return;
    _renewing = true;
    final ok = await _hasNewToken(_sentToken);
    _renewing = false;
    if (_stopped) return;
    if (ok) {
      _restart();
    } else if (!_socket.connected) {
      // Offline: keep trying. (A refused refresh has already signed the
      // user out, which closes this connection.)
      _scheduleRetry();
    }
  }

  /// Drops the connection and opens a new one, which reads the token again.
  void _restart() {
    _retryTimer?.cancel();
    _refusedToken = null;
    _restarting = true;
    _socket.disconnect();
    _restarting = false;
    _socket.connect();
  }

  void _scheduleRetry() {
    if (_stopped) return;
    _retryTimer?.cancel();
    final delay = _retryBase * (1 << _retries.clamp(0, 6));
    _retries++;
    _retryTimer = Timer(delay > _retryMax ? _retryMax : delay, () {
      if (_stopped || _socket.connected || _socket.active) return;
      _socket.connect();
    });
  }

  void _onPause() {
    if (_closed) return;
    _paused = true;
    _retryTimer?.cancel();
    _renewTimer?.cancel();
    _socket.disconnect();
  }

  void _onResume() {
    if (!_paused) return;
    _paused = false;
    if (_stopped) return;
    _retries = 0;
    _refusedToken = null;
    _socket.connect();
  }
}
