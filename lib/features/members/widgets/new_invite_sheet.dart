import 'dart:async';

import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/utils/time_ago.dart';
import 'package:palvo/core/widgets/custom_button.dart';
import 'package:palvo/core/widgets/field_styles.dart';
import 'package:palvo/features/members/models/invite_code.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:share_plus/share_plus.dart';

/// Bottom sheet that creates a single-use invite code, then shows it once
/// with copy and share. Pops with the created [InviteCode], if any.
class NewInviteSheet extends StatefulWidget {
  final Space space;

  const NewInviteSheet({super.key, required this.space});

  static Future<InviteCode?> show(BuildContext context, Space space) {
    final repository = context.read<SpacesRepository>();
    return showModalBottomSheet<InviteCode>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => RepositoryProvider.value(
        value: repository,
        child: NewInviteSheet(space: space),
      ),
    );
  }

  @override
  State<NewInviteSheet> createState() => _NewInviteSheetState();
}

class _NewInviteSheetState extends State<NewInviteSheet> {
  static const _expiryOptions = [
    ('10m', Duration(minutes: 10)),
    ('1h', Duration(hours: 1)),
    ('24h', Duration(hours: 24)),
    ('7d', Duration(days: 7)),
  ];

  final _formKey = GlobalKey<FormState>();
  final _labelController = TextEditingController();
  Duration _expiresIn = const Duration(days: 7);
  InviteCode? _created;
  bool _creating = false;
  String? _error;
  bool _copied = false;
  Timer? _copiedTimer;

  @override
  void dispose() {
    _labelController.dispose();
    _copiedTimer?.cancel();
    super.dispose();
  }

  /// 7FK2X9QMTP4H → 7FK2-X9QM-TP4H
  static String _formatCode(String code) => [
    for (var i = 0; i < code.length; i += 4)
      code.substring(i, (i + 4).clamp(0, code.length)),
  ].join('-');

  String get _code => _formatCode(_created!.code!);

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _creating = true;
      _error = null;
    });
    try {
      final invite = await context.read<SpacesRepository>().createInvite(
        widget.space.id,
        label: _labelController.text.trim(),
        expiresIn: _expiresIn,
      );
      if (mounted) setState(() => _created = invite);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _code));
    _copiedTimer?.cancel();
    setState(() => _copied = true);
    _copiedTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  Future<void> _share(BuildContext buttonContext) async {
    final box = buttonContext.findRenderObject() as RenderBox?;
    final link = '${AppConstants.inviteLinkBase}${_created!.code}';
    await SharePlus.instance.share(
      ShareParams(
        text:
            'Join ${widget.space.name} on ${AppConstants.appName} with invite '
            'code $_code: $link',
        subject: 'Join ${widget.space.name}',
        // Needed for the popover on iPad.
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final created = _created;

    return Padding(
      // Lift above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: context.palette.divider,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppConstants.newInviteCode,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: context.palette.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(created),
                      icon: Icon(
                        Icons.close,
                        color: context.palette.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const FieldLabel(
                  AppConstants.label,
                  suffix: AppConstants.onlyAdminsSeeIt,
                ),
                TextFormField(
                  controller: _labelController,
                  enabled: created == null,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? AppConstants.pleaseEnterLabel
                      : null,
                  style: TextStyle(
                    fontSize: 18,
                    color: context.palette.textPrimary,
                  ),
                  decoration: filledInputDecoration(
                    context,
                    hint: AppConstants.labelHint,
                    fillColor: context.palette.background,
                  ),
                ),
                const SizedBox(height: 20),
                const FieldLabel(AppConstants.expiresAfter),
                Row(
                  children: [
                    for (final (label, duration) in _expiryOptions) ...[
                      if (duration != _expiryOptions.first.$2)
                        const SizedBox(width: 10),
                      Expanded(
                        child: _ExpiryOption(
                          label: label,
                          selected: duration == _expiresIn,
                          onTap: created == null
                              ? () => setState(() => _expiresIn = duration)
                              : null,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 20),
                if (created == null) ...[
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        _error!,
                        style: TextStyle(color: context.palette.error),
                      ),
                    ),
                  CustomButton(
                    label: AppConstants.createCode,
                    isBackgroundColor: true,
                    isLoading: _creating,
                    onPressed: _create,
                  ),
                ] else ...[
                  _CodeBox(
                    code: _code,
                    caption:
                        'Shown only once. Works for one person, expires in '
                        '${durationLabel(_expiresIn)}.',
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _copy,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: context.palette.textPrimary,
                            minimumSize: const Size.fromHeight(56),
                            side: BorderSide(color: context.palette.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          icon: Icon(
                            _copied ? Icons.check : Icons.copy_outlined,
                            size: 20,
                          ),
                          label: Text(
                            _copied ? AppConstants.copied : AppConstants.copy,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Builder(
                          builder: (buttonContext) => FilledButton.icon(
                            onPressed: () => _share(buttonContext),
                            style: FilledButton.styleFrom(
                              backgroundColor: context.palette.primary,
                              minimumSize: const Size.fromHeight(56),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            icon: const Icon(Icons.ios_share, size: 20),
                            label: const Text(AppConstants.shareLink),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExpiryOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _ExpiryOption({
    required this.label,
    required this.selected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? context.palette.primarySoft : context.palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: selected
            ? BorderSide(color: context.palette.primary, width: 2)
            : BorderSide(color: context.palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: selected
                    ? context.palette.primary
                    : context.palette.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CodeBox extends StatelessWidget {
  final String code;
  final String caption;

  const _CodeBox({required this.code, required this.caption});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(color: context.palette.primary),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
        decoration: BoxDecoration(
          color: context.palette.primarySoft,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            FittedBox(
              child: SelectableText(
                code,
                style: inviteCodeTextStyle.copyWith(
                  fontSize: 32,
                  letterSpacing: 3,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              caption,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                color: context.palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;

  _DashedBorderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(1),
          const Radius.circular(16),
        ),
      );

    const dash = 7.0;
    const gap = 5.0;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += dash + gap) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
