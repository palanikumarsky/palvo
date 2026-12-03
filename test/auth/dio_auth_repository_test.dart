@Tags(['unit'])
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:palvo/core/errors/auth_exception.dart';
import 'package:palvo/core/network/auth_interceptor.dart';
import 'package:palvo/core/storage/token_storage.dart';
import 'package:palvo/features/auth/data/dio_auth_repository.dart';
import 'package:palvo/features/auth/models/auth_tokens.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers every request with [handler] and records what was sent.
class _FakeAdapter implements HttpClientAdapter {
  final FutureOr<ResponseBody> Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  _FakeAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int status, Object body, {Map<String, String>? headers}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
      for (final e in (headers ?? {}).entries) e.key: [e.value],
    },
  );
}

const _user = {
  'id': '6f1c1e9a-0000-4000-8000-000000000001',
  'email': 'ravi@palvo.com',
  'name': 'Ravi',
  'avatar_url': null,
  'is_platform_admin': false,
  'created_at': '2026-10-01T09:00:00Z',
};

const _loginBody = {
  'user': _user,
  'tokens': {
    'access_token': 'access-1',
    'refresh_token': 'refresh-1',
    'token_type': 'bearer',
    'expires_in': 900,
  },
};

void main() {
  late TokenStorage storage;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    storage = TokenStorage();
  });

  late AuthInterceptor auth;

  /// A repository over the real [AuthInterceptor]; every request, refreshes
  /// and retries included, goes to [handler].
  (DioAuthRepository, _FakeAdapter) build(
    FutureOr<ResponseBody> Function(RequestOptions) handler,
  ) {
    final adapter = _FakeAdapter(handler);
    final options = BaseOptions(baseUrl: 'https://api.test/api/v1');
    auth = AuthInterceptor(
      storage,
      plainDio: Dio(options)..httpClientAdapter = adapter,
      baseUrl: options.baseUrl,
    );
    final dio = Dio(options)
      ..httpClientAdapter = adapter
      ..interceptors.add(auth);
    return (
      DioAuthRepository(dio, storage, sessionExpired: auth.sessionExpired),
      adapter,
    );
  }

  test('signIn trims the email, keeps the password, saves tokens', () async {
    final (repo, adapter) = build((_) => _json(200, _loginBody));

    final session = await repo.signIn(
      email: '  ravi@palvo.com ',
      password: ' p@ss word ',
    );

    final sent = adapter.requests.single;
    expect(sent.method, 'POST');
    expect(sent.path, '/auth/login');
    expect(sent.data, {'email': 'ravi@palvo.com', 'password': ' p@ss word '});
    expect(sent.headers['Authorization'], isNull);
    expect(session.user.name, 'Ravi');
    expect(session.user.avatarUrl, isNull);
    expect((await storage.read())!.accessToken, 'access-1');
  });

  test('signIn turns an API error into AuthException by code', () async {
    final (repo, _) = build(
      (_) => _json(
        429,
        {
          'error': {'code': 'rate_limited', 'message': 'x'},
        },
        headers: {'retry-after': '7'},
      ),
    );

    await expectLater(
      repo.signIn(email: 'a@b.co', password: 'x'),
      throwsA(
        isA<AuthException>()
            .having((e) => e.code, 'code', AuthException.rateLimited)
            .having((e) => e.retryAfter, 'retryAfter', Duration(seconds: 7)),
      ),
    );
    expect(await storage.read(), isNull);
  });

  group('restoreSession', () {
    Future<void> saveTokens() => storage.save(
      AuthTokens(
        accessToken: 'access-1',
        refreshToken: 'refresh-1',
        tokenType: 'bearer',
        expiresIn: 900,
        expiresAt: DateTime.now().add(const Duration(minutes: 15)),
      ),
    );

    test(
      'returns null without calling the API when nothing is stored',
      () async {
        final (repo, adapter) = build((_) => _json(200, _user));
        expect(await repo.restoreSession(), isNull);
        expect(adapter.requests, isEmpty);
      },
    );

    test('calls /me with the bearer token', () async {
      await saveTokens();
      final (repo, adapter) = build((_) => _json(200, _user));

      final user = await repo.restoreSession();

      expect(user!.email, 'ravi@palvo.com');
      expect(adapter.requests.single.path, '/me');
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer access-1',
      );
    });

    test('an expired access token is refreshed and /me retried', () async {
      await saveTokens();
      final (repo, adapter) = build((o) {
        if (o.path == '/auth/refresh') {
          return _json(200, {
            'access_token': 'access-2',
            'refresh_token': 'refresh-2',
            'token_type': 'bearer',
            'expires_in': 900,
          });
        }
        return o.headers['Authorization'] == 'Bearer access-2'
            ? _json(200, _user)
            : _json(401, {
                'error': {'code': 'invalid_token', 'message': 'x'},
              });
      });

      final user = await repo.restoreSession();

      expect(user!.email, 'ravi@palvo.com');
      expect(adapter.requests.map((r) => r.path), [
        '/me',
        '/auth/refresh',
        '/me',
      ]);
      expect(adapter.requests[1].data, {'refresh_token': 'refresh-1'});
      expect(adapter.requests[1].headers['Authorization'], isNull);
      final saved = (await storage.read())!;
      expect(
        (saved.accessToken, saved.refreshToken),
        ('access-2', 'refresh-2'),
      );
    });

    test('a rejected refresh clears the tokens and ends the session', () async {
      await saveTokens();
      final (repo, _) = build(
        (_) => _json(401, {
          'error': {'code': 'invalid_refresh_token', 'message': 'x'},
        }),
      );
      var expired = 0;
      repo.sessionExpired.listen((_) => expired++);

      expect(await repo.restoreSession(), isNull);
      expect(await storage.read(), isNull);
      await pumpEventQueue();
      expect(expired, 1);
    });

    test('concurrent 401s refresh once', () async {
      await saveTokens();
      final (repo, adapter) = build((o) {
        if (o.path == '/auth/refresh') {
          return _json(200, {
            'access_token': 'access-2',
            'refresh_token': 'refresh-2',
            'token_type': 'bearer',
            'expires_in': 900,
          });
        }
        return o.headers['Authorization'] == 'Bearer access-2'
            ? _json(200, _user)
            : _json(401, {
                'error': {'code': 'invalid_token', 'message': 'x'},
              });
      });

      await Future.wait([repo.restoreSession(), repo.restoreSession()]);

      expect(
        adapter.requests.where((r) => r.path == '/auth/refresh'),
        hasLength(1),
      );
    });

    test('a socket refresh during a REST 401 refreshes once', () async {
      await saveTokens();
      final (repo, adapter) = build((o) {
        if (o.path == '/auth/refresh') {
          return _json(200, {
            'access_token': 'access-2',
            'refresh_token': 'refresh-2',
            'token_type': 'bearer',
            'expires_in': 900,
          });
        }
        return o.headers['Authorization'] == 'Bearer access-2'
            ? _json(200, _user)
            : _json(401, {
                'error': {'code': 'invalid_token', 'message': 'x'},
              });
      });

      final results = await Future.wait([
        auth.refreshSession(),
        repo.restoreSession(),
      ]);

      expect(results.first, isTrue);
      expect(results.last, isNotNull);
      expect(
        adapter.requests.where((r) => r.path == '/auth/refresh'),
        hasLength(1),
      );
      expect((await storage.read())!.accessToken, 'access-2');
    });

    test('a rejected socket refresh ends the session', () async {
      await saveTokens();
      final (repo, _) = build(
        (_) => _json(401, {
          'error': {'code': 'invalid_refresh_token', 'message': 'x'},
        }),
      );
      var expired = 0;
      repo.sessionExpired.listen((_) => expired++);

      expect(await auth.refreshSession(), isFalse);
      expect(await storage.read(), isNull);
      await pumpEventQueue();
      expect(expired, 1);
    });

    test('other failures throw and keep the tokens', () async {
      await saveTokens();
      final (repo, _) = build(
        (_) => _json(503, {
          'error': {'code': 'http_error', 'message': 'x'},
        }),
      );

      await expectLater(repo.restoreSession(), throwsA(isA<AuthException>()));
      expect(await storage.read(), isNotNull);
    });

    group('an expired access token whose refresh fails for now', () {
      /// `/me` is refused with 401 (the access token expired), and the
      /// refresh goes to [refresh].
      (DioAuthRepository, _FakeAdapter) buildWithRefresh(
        ResponseBody Function(RequestOptions) refresh,
      ) => build(
        (o) => o.path == '/auth/refresh'
            ? refresh(o)
            : _json(401, {
                'error': {'code': 'invalid_token', 'message': 'x'},
              }),
      );

      /// Restoring fails without ending the session: the refresh token may
      /// still be good, so the tokens stay for the next try.
      Future<AuthException> expectSessionKept(DioAuthRepository repo) async {
        var expired = 0;
        repo.sessionExpired.listen((_) => expired++);

        late AuthException error;
        await expectLater(
          repo.restoreSession(),
          throwsA(
            isA<AuthException>().having((e) => error = e, 'error', anything),
          ),
        );
        expect((await storage.read())?.refreshToken, 'refresh-1');
        await pumpEventQueue();
        expect(expired, 0);
        return error;
      }

      test('server error (503) keeps the tokens', () async {
        await saveTokens();
        final (repo, adapter) = buildWithRefresh(
          (_) => _json(503, {
            'error': {'code': 'http_error', 'message': 'x'},
          }),
        );

        await expectSessionKept(repo);
        expect(
          adapter.requests.where((r) => r.path == '/auth/refresh'),
          hasLength(1),
        );
      });

      test(
        'rate limited (429) keeps the tokens and reads Retry-After',
        () async {
          await saveTokens();
          final (repo, _) = buildWithRefresh(
            (_) => _json(
              429,
              {
                'error': {'code': 'rate_limited', 'message': 'x'},
              },
              headers: {'retry-after': '30'},
            ),
          );

          final error = await expectSessionKept(repo);
          expect(error.code, AuthException.rateLimited);
          expect(error.retryAfter, const Duration(seconds: 30));
        },
      );

      test('offline keeps the tokens and reports a network error', () async {
        await saveTokens();
        final (repo, _) = buildWithRefresh(
          (o) => throw DioException.connectionError(
            requestOptions: o,
            reason: 'offline',
          ),
        );

        final error = await expectSessionKept(repo);
        expect(error.code, AuthException.network);
      });

      test('a refresh that times out keeps the tokens', () async {
        await saveTokens();
        final (repo, _) = buildWithRefresh(
          (o) => throw DioException.receiveTimeout(
            timeout: const Duration(seconds: 60),
            requestOptions: o,
          ),
        );

        await expectSessionKept(repo);
      });
    });
  });

  test('signOut clears tokens and revokes the refresh token', () async {
    final (repo, adapter) = build(
      (o) => o.path == '/auth/login'
          ? _json(200, _loginBody)
          : ResponseBody.fromString('', 204),
    );
    await repo.signIn(email: 'ravi@palvo.com', password: 'x');

    await repo.signOut();
    await pumpEventQueue(); // the logout request isn't awaited

    expect(await storage.read(), isNull);
    expect(adapter.requests.last.path, '/auth/logout');
    expect(adapter.requests.last.data, {'refresh_token': 'refresh-1'});
  });

  group('signing out while a refresh is in flight', () {
    late Completer<void> releaseRefresh;

    const refreshed = {
      'access_token': 'access-2',
      'refresh_token': 'refresh-2',
      'token_type': 'bearer',
      'expires_in': 900,
    };

    /// Signed in with an expired access token; the refresh is held until
    /// [releaseRefresh] completes.
    Future<(DioAuthRepository, _FakeAdapter)> buildWithHeldRefresh() async {
      releaseRefresh = Completer<void>();
      final built = build((o) async {
        switch (o.path) {
          case '/auth/login':
            return _json(200, _loginBody);
          case '/auth/refresh':
            await releaseRefresh.future;
            return _json(200, refreshed);
          case '/auth/logout':
            return ResponseBody.fromString('', 204);
        }
        return o.headers['Authorization'] == 'Bearer access-2'
            ? _json(200, _user)
            : _json(401, {
                'error': {'code': 'invalid_token', 'message': 'x'},
              });
      });
      await built.$1.signIn(email: 'ravi@palvo.com', password: 'x');
      return built;
    }

    Future<void> untilRefreshSent(_FakeAdapter adapter) async {
      while (!adapter.requests.any((r) => r.path == '/auth/refresh')) {
        await pumpEventQueue();
      }
    }

    test('the refreshed tokens are not saved', () async {
      final (repo, adapter) = await buildWithHeldRefresh();

      final restoring = repo.restoreSession();
      await untilRefreshSent(adapter);
      await repo.signOut();
      releaseRefresh.complete();

      expect(await restoring, isNull);
      expect(await storage.read(), isNull);
      // Nothing is sent with the refreshed token after signing out.
      expect(
        adapter.requests.where(
          (r) => r.headers['Authorization'] == 'Bearer access-2',
        ),
        isEmpty,
      );
    });

    test('the refreshed refresh token is revoked', () async {
      final (repo, adapter) = await buildWithHeldRefresh();

      final restoring = repo.restoreSession();
      await untilRefreshSent(adapter);
      await repo.signOut();
      releaseRefresh.complete();
      await restoring;
      await pumpEventQueue(); // the logout request isn't awaited

      expect(
        adapter.requests
            .where((r) => r.path == '/auth/logout')
            .map((r) => r.data),
        containsAll([
          {'refresh_token': 'refresh-1'},
          {'refresh_token': 'refresh-2'},
        ]),
      );
    });

    // While using the app (restoreSession only runs behind the splash,
    // before the sign-in form can be used).
    test('a new sign-in is not overwritten', () async {
      final (repo, adapter) = await buildWithHeldRefresh();

      final refreshing = auth.refreshSession();
      await untilRefreshSent(adapter);
      await repo.signOut();
      await storage.save(
        AuthTokens.fromJson({
          'access_token': 'access-other',
          'refresh_token': 'refresh-other',
          'token_type': 'bearer',
          'expires_in': 900,
        }),
      );
      releaseRefresh.complete();

      expect(await refreshing, isFalse);

      expect((await storage.read())!.refreshToken, 'refresh-other');
    });

    test('a socket refresh reports false and saves nothing', () async {
      final (repo, adapter) = await buildWithHeldRefresh();
      var expired = 0;
      repo.sessionExpired.listen((_) => expired++);

      final refreshing = auth.refreshSession();
      await untilRefreshSent(adapter);
      await repo.signOut();
      releaseRefresh.complete();

      expect(await refreshing, isFalse);
      expect(await storage.read(), isNull);
      await pumpEventQueue();
      // Signing out is not the session expiring.
      expect(expired, 0);
    });
  });

  group('TokenStorage.clearIfFreshInstall', () {
    test('clears tokens left in the Keychain by a previous install', () async {
      await storage.save(
        AuthTokens.fromJson(_loginBody['tokens'] as Map<String, dynamic>),
      );
      await storage.clearIfFreshInstall();
      expect(await storage.read(), isNull);
    });

    test('keeps tokens on later launches', () async {
      await storage.clearIfFreshInstall();
      await storage.save(
        AuthTokens.fromJson(_loginBody['tokens'] as Map<String, dynamic>),
      );
      await storage.clearIfFreshInstall();
      expect((await storage.read())!.refreshToken, 'refresh-1');
    });
  });
}
