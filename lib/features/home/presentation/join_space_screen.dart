import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/core/utils/setup_code_formatter.dart';
import 'package:palvo/core/utils/time_ago.dart';
import 'package:palvo/core/widgets/custom_button.dart';
import 'package:palvo/core/widgets/field_styles.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/models/space_invite.dart';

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
    if (_lookingUp) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    if (_invite != null) {
      return Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Icon(Icons.check, color: context.palette.success),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final invite = _invite;

    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        backgroundColor: context.palette.surface,
        surfaceTintColor: context.palette.surface,
        scrolledUnderElevation: 0,
        toolbarHeight: 72,
        titleSpacing: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: context.palette.textPrimary,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppConstants.joinSpace,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: context.palette.textPrimary,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: context.palette.border,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConstants.joinSpaceIntro,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.4,
                        color: context.palette.textMuted,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const FieldLabel(AppConstants.inviteCode),
                    TextField(
                      controller: _codeController,
                      autofocus: true,
                      autocorrect: false,
                      enableSuggestions: false,
                      textCapitalization: TextCapitalization.characters,
                      inputFormatters: [SetupCodeFormatter()],
                      onChanged: _onCodeChanged,
                      onTapOutside: (_) =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                      style: inviteCodeTextStyle,
                      decoration: filledInputDecoration(
                        context,
                        hint: 'XXXX-XXXX-XXXX',
                        suffixIcon: _codeSuffix,
                        errorText: _codeError,
                      ),
                    ),
                    if (invite != null) ...[
                      const SizedBox(height: 20),
                      _InviteCard(invite: invite),
                      const SizedBox(height: 24),
                      const FieldLabel(
                        AppConstants.noteForAdmins,
                        suffix: AppConstants.optional,
                      ),
                      TextField(
                        controller: _noteController,
                        minLines: 2,
                        maxLines: 4,
                        maxLength: _noteMaxLength,
                        textCapitalization: TextCapitalization.sentences,
                        onTapOutside: (_) =>
                            FocusManager.instance.primaryFocus?.unfocus(),
                        style: TextStyle(
                          fontSize: 18,
                          height: 1.4,
                          color: context.palette.textPrimary,
                        ),
                        buildCounter:
                            (
                              context, {
                              required currentLength,
                              required isFocused,
                              required maxLength,
                            }) => Text(
                              '$currentLength / $maxLength',
                              style: TextStyle(
                                fontSize: 14,
                                color: context.palette.textMuted,
                              ),
                            ),
                        decoration: filledInputDecoration(context),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                children: [
                  Text(
                    AppConstants.joinFooter,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: context.palette.textMuted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomButton(
                    label: AppConstants.askToJoin,
                    isBackgroundColor: true,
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

  String get _expiry =>
      'Code expires in ${durationLabel(invite.expiresAt.difference(DateTime.now()))}';

  @override
  Widget build(BuildContext context) {
    final space = invite.space;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppConstants.youreInvitedTo.toUpperCase(),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
              color: context.palette.textMuted,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: space.color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  space.initial,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      space.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: context.palette.textPrimary,
                      ),
                    ),
                    Text(
                      space.typeLabel,
                      style: TextStyle(
                        fontSize: 15,
                        color: context.palette.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Divider(
              height: 1,
              thickness: 1,
              color: context.palette.border,
            ),
          ),
          Row(
            children: [
              Icon(
                Icons.person_outline,
                size: 20,
                color: context.palette.textMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: '${AppConstants.invitedBy}  ',
                    children: [
                      TextSpan(
                        text: invite.invitedBy,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: context.palette.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: 15,
                    color: context.palette.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.schedule, size: 20, color: context.palette.textMuted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _expiry,
                  style: TextStyle(
                    fontSize: 15,
                    color: context.palette.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
