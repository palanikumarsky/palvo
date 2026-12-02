import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/utils/setup_code_formatter.dart';
import 'package:palvo/core/utils/time_ago.dart';
import 'package:palvo/core/widgets/custom_button.dart';
import 'package:palvo/core/widgets/app_card.dart';
import 'package:palvo/core/widgets/field_styles.dart';
import 'package:palvo/core/widgets/focus_glow.dart';
import 'package:palvo/core/widgets/page_header.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/models/space_invite.dart';
import 'package:palvo/features/profile/widgets/space_tile.dart';

/// Enter an invite code, preview the space, and ask to join. Calls
/// [onRequested] with the pending [Space] and the note once the request is
/// sent; the caller decides where to go next.
class JoinSpaceScreen extends StatefulWidget {
  final void Function(Space space, String? note) onRequested;

  const JoinSpaceScreen({super.key, required this.onRequested});

  @override
  State<JoinSpaceScreen> createState() => _JoinSpaceScreenState();
}

class _JoinSpaceScreenState extends State<JoinSpaceScreen> {
  static const _noteMaxLength = 200;

  final _codeController = TextEditingController();
  final _noteController = TextEditingController();

  SpaceInvite? _invite;
  String? _codeError;
  bool _lookingUp = false;
  bool _submitting = false;

  @override
  void dispose() {
    _codeController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String get _rawCode => _codeController.text.replaceAll('-', '');

  Future<void> _onCodeChanged(String _) async {
    final code = _rawCode;
    setState(() {
      _invite = null;
      _codeError = null;
      _lookingUp = code.length == SetupCodeFormatter.length;
    });
    if (!_lookingUp) return;

    FocusManager.instance.primaryFocus?.unfocus();
    try {
      final invite = await context.read<SpacesRepository>().lookupInvite(code);
      // Ignore results for a code the user has since changed.
      if (!mounted || code != _rawCode) return;
      setState(() {
        _invite = invite;
        _lookingUp = false;
      });
    } catch (e) {
      if (!mounted || code != _rawCode) return;
      setState(() {
        _codeError = e.toString();
        _lookingUp = false;
      });
    }
  }

  Future<void> _submit() async {
    final invite = _invite;
    if (invite == null) return;

    final note = _noteController.text.trim();
    setState(() => _submitting = true);
    try {
      final space = await context.read<SpacesRepository>().requestToJoin(
        code: invite.code,
        note: note.isEmpty ? null : note,
      );
      if (mounted) widget.onRequested(space, note.isEmpty ? null : note);
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Widget? get _codeSuffix {
    final palette = context.palette;
    if (_lookingUp) {
      return const Padding(
        padding: EdgeInsets.all(14),
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    if (_invite != null) {
      // Mint check badge on a valid code.
      return Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: palette.successSoft,
            shape: BoxShape.circle,
          ),
          child: Icon(LucideIcons.check, size: 15, color: palette.success),
        ),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final invite = _invite;

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppBackButton(),
                    const SizedBox(height: 24),
                    const Headline(
                      AppConstants.joinSpace,
                      subtitle: AppConstants.joinSpaceIntro,
                    ),
                    const SizedBox(height: 24),
                    const FieldLabel(AppConstants.inviteCode),
                    FocusGlow(
                      error: _codeError != null,
                      child: TextField(
                        controller: _codeController,
                        autofocus: true,
                        autocorrect: false,
                        enableSuggestions: false,
                        textCapitalization: TextCapitalization.characters,
                        inputFormatters: [SetupCodeFormatter()],
                        onChanged: _onCodeChanged,
                        onTapOutside: (_) =>
                            FocusManager.instance.primaryFocus?.unfocus(),
                        style: inviteCodeTextStyle.copyWith(
                          color: palette.textPrimary,
                        ),
                        decoration: filledInputDecoration(
                          context,
                          hint: 'XXXX-XXXX-XXXX',
                          suffixIcon: _codeSuffix,
                          forceError: _codeError != null,
                          // A valid code turns the border mint.
                          borderColor: invite != null ? palette.mint : null,
                        ),
                      ),
                    ),
                    if (_codeError != null) FieldMessage.error(_codeError!),
                    if (invite != null) ...[
                      const SizedBox(height: 16),
                      _InviteCard(invite: invite),
                      const SizedBox(height: 24),
                      const FieldLabel(
                        AppConstants.noteForAdmins,
                        suffix: AppConstants.optional,
                      ),
                      FocusGlow(
                        child: TextField(
                          controller: _noteController,
                          minLines: 3,
                          maxLines: 5,
                          maxLength: _noteMaxLength,
                          textCapitalization: TextCapitalization.sentences,
                          onTapOutside: (_) =>
                              FocusManager.instance.primaryFocus?.unfocus(),
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.45,
                            color: palette.textPrimary,
                          ),
                          // The counter is drawn inside the box below.
                          buildCounter:
                              (
                                context, {
                                required currentLength,
                                required isFocused,
                                required maxLength,
                              }) => null,
                          decoration: filledInputDecoration(context).copyWith(
                            contentPadding: const EdgeInsets.fromLTRB(
                              16,
                              16,
                              16,
                              32,
                            ),
                          ),
                        ),
                      ),
                      ValueListenableBuilder(
                        valueListenable: _noteController,
                        builder: (context, value, _) => Align(
                          alignment: Alignment.centerRight,
                          child: Transform.translate(
                            // Sits inside the field's bottom-right corner.
                            offset: const Offset(-14, -26),
                            child: Text(
                              '${value.text.length} / $_noteMaxLength',
                              style: TextStyle(
                                fontSize: 12,
                                color: palette.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Icon(
                          LucideIcons.shield,
                          size: 15,
                          color: palette.textMuted,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppConstants.joinFooter,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: palette.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  CustomButton.primary(
                    label: AppConstants.askToJoin,
                    isLoading: _submitting,
                    onPressed: invite == null ? null : _submit,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InviteCard extends StatelessWidget {
  final SpaceInvite invite;

  const _InviteCard({required this.invite});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final space = invite.space;
    final expiresIn = durationLabel(
      invite.expiresAt.difference(DateTime.now()),
    );

    Widget column(String label, String value, Color color) => Expanded(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 12, color: palette.textMuted),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );

    return AppCard(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                SpaceAvatar(space: space, size: 48),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConstants.youreInvitedTo.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                          color: palette.textMuted,
                        ),
                      ),
                      Text(
                        space.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: palette.textPrimary,
                        ),
                      ),
                      Text(
                        space.typeLabel,
                        style: TextStyle(
                          fontSize: 13,
                          color: palette.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: palette.divider),
          IntrinsicHeight(
            child: Row(
              children: [
                column(
                  AppConstants.invitedBy,
                  invite.invitedBy,
                  palette.textPrimary,
                ),
                VerticalDivider(width: 1, thickness: 1, color: palette.divider),
                // Expiry reads amber: it's time-limited.
                column(
                  AppConstants.codeExpires,
                  'in $expiresIn',
                  palette.warning,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
