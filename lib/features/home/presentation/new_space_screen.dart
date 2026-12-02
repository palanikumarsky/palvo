import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/utils/validators.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/widgets/custom_banner.dart';
import 'package:palvo/core/widgets/custom_button.dart';
import 'package:palvo/core/widgets/focus_glow.dart';
import 'package:palvo/core/widgets/icon_tile.dart';
import 'package:palvo/core/widgets/page_header.dart';
import 'package:palvo/core/widgets/field_styles.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/models/space.dart';

enum _SpaceType {
  organization(
    'organization',
    AppConstants.organization,
    AppConstants.organizationHint,
    LucideIcons.building2,
  ),
  community(
    'community',
    AppConstants.community,
    AppConstants.communityHint,
    LucideIcons.users,
  );

  final String apiValue;
  final String label;
  final String hint;
  final IconData icon;

  const _SpaceType(this.apiValue, this.label, this.hint, this.icon);
}

/// Form for creating a space. Pops with the created [Space].
class NewSpaceScreen extends StatefulWidget {
  const NewSpaceScreen({super.key});

  @override
  State<NewSpaceScreen> createState() => _NewSpaceScreenState();
}

class _NewSpaceScreenState extends State<NewSpaceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _domainController = TextEditingController();
  _SpaceType _type = _SpaceType.organization;
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _domainController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final domain = _domainController.text.trim().toLowerCase();
    setState(() => _submitting = true);
    try {
      final space = await context.read<SpacesRepository>().createSpace(
        name: _nameController.text.trim(),
        type: _type.apiValue,
        // Only organizations restrict by work email.
        allowedEmailDomain:
            _type == _SpaceType.organization && domain.isNotEmpty
            ? domain
            : null,
      );
      if (mounted) Navigator.of(context).pop(space);
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOrganization = _type == _SpaceType.organization;

    return Scaffold(
      backgroundColor: context.palette.background,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const PageHeader(title: AppConstants.newSpace, close: true),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const FieldLabel(AppConstants.spaceName),
                      FocusGlow(
                        child: TextFormField(
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          validator: Validators.spaceName,
                          style: TextStyle(
                            fontSize: 15,
                            color: context.palette.textPrimary,
                          ),
                          onTapOutside: (_) =>
                              FocusManager.instance.primaryFocus?.unfocus(),
                          decoration: filledInputDecoration(
                            context,
                            hideErrorText: false,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const FieldLabel(AppConstants.spaceType),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final type in _SpaceType.values) ...[
                              if (type.index > 0) const SizedBox(width: 10),
                              Expanded(
                                child: _TypeCard(
                                  type: type,
                                  selected: type == _type,
                                  onTap: () => setState(() => _type = type),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (isOrganization) ...[
                        const SizedBox(height: 20),
                        const FieldLabel(
                          AppConstants.workEmailDomain,
                          suffix: AppConstants.optional,
                        ),
                        FocusGlow(
                          child: TextFormField(
                            controller: _domainController,
                            keyboardType: TextInputType.url,
                            autocorrect: false,
                            enableSuggestions: false,
                            validator: Validators.emailDomain,
                            style: TextStyle(
                              fontSize: 15,
                              color: context.palette.textPrimary,
                            ),
                            onTapOutside: (_) =>
                                FocusManager.instance.primaryFocus?.unfocus(),
                            decoration: filledInputDecoration(
                              context,
                              hint: 'example.com',
                              hideErrorText: false,
                              prefixIcon: Center(
                                widthFactor: 1,
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    left: 16,
                                    right: 6,
                                  ),
                                  child: Icon(
                                    LucideIcons.atSign,
                                    size: 16,
                                    color: context.palette.textMuted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const FieldMessage(AppConstants.workEmailDomainHelp),
                      ],
                      const SizedBox(height: 20),
                      const _InfoBox(),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: CustomButton.primary(
                  label: AppConstants.createSpace,
                  isLoading: _submitting,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  final _SpaceType type;
  final bool selected;
  final VoidCallback onTap;

  const _TypeCard({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: selected ? palette.primarySoft : palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? palette.primary : palette.border,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconTile(
                icon: type.icon,
                size: 36,
                background: selected ? palette.primary : palette.surfaceMuted,
                foreground: selected
                    ? palette.onPrimary
                    : palette.textSecondary,
              ),
              const SizedBox(height: 12),
              Text(
                type.label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                type.hint,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.35,
                  color: palette.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What happens next, in an indigo info card.
class _InfoBox extends StatelessWidget {
  const _InfoBox();

  @override
  Widget build(BuildContext context) {
    const bold = TextStyle(fontWeight: FontWeight.w800);
    return const CustomBanner(
      message: '',
      icon: LucideIcons.info,
      rich: TextSpan(
        children: [
          TextSpan(text: "You'll be the owner. We'll create "),
          TextSpan(text: '#general', style: bold),
          TextSpan(text: ' and '),
          TextSpan(text: '#announcements', style: bold),
          TextSpan(text: ' (admins post, everyone reads).'),
        ],
      ),
    );
  }
}
