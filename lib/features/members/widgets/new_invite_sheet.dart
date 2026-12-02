import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/utils/time_ago.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/widgets/custom_banner.dart';
import 'package:palvo/core/widgets/custom_button.dart';
import 'package:palvo/core/widgets/dashed_border.dart';
import 'package:palvo/core/widgets/sheet_title.dart';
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
      showDragHandle: true,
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
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SheetTitle(
                  AppConstants.newInviteCode,
                  onClose: () => Navigator.of(context).pop(created),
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
                    fontSize: 15,
                    color: context.palette.textPrimary,
                  ),
                  decoration: filledInputDecoration(
                    context,
                    hint: AppConstants.labelHint,
                    fillColor: context.palette.surfaceMuted,
                    borderColor: Colors.transparent,
                  ),
                ),
                const SizedBox(height: 20),
                const FieldLabel(AppConstants.expiresAfter),
                // Segmented control; the selected option is indigo.
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: context.palette.surfaceMuted,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      for (final (label, duration) in _expiryOptions)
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
                  ),
                ),
                const SizedBox(height: 20),
                if (created == null) ...[
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CustomBanner.error(message: _error!),
                    ),
                  CustomButton.primary(
                    label: AppConstants.createCode,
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
                        child: CustomButton(
                          icon: _copied ? LucideIcons.check : LucideIcons.copy,
                          label: _copied
                              ? AppConstants.copied
                              : AppConstants.copy,
                          height: 52,
                          onPressed: _copy,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Builder(
                          builder: (buttonContext) => CustomButton.primary(
                            icon: LucideIcons.share,
                            label: AppConstants.shareLink,
                            height: 52,
                            onPressed: () => _share(buttonContext),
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
    final palette = context.palette;
    return Material(
      color: selected ? palette.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 40,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: selected ? palette.onPrimary : palette.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The new code in a dashed, tinted box: 26px mono, shown only once.
class _CodeBox extends StatelessWidget {
  final String code;
  final String caption;

  const _CodeBox({required this.code, required this.caption});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DashedBorder(
      color: palette.primary.withValues(alpha: 0.6),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          color: palette.primarySoft,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            FittedBox(
              child: SelectableText(
                code,
                style: inviteCodeTextStyle.copyWith(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              caption,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: palette.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
