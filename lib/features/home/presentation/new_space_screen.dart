import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/utils/validators.dart';
import 'package:palvo/core/widgets/custom_button.dart';
import 'package:palvo/core/widgets/field_styles.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/models/space.dart';

enum _SpaceType {
  organization(
    'organization',
    AppConstants.organization,
    AppConstants.organizationHint,
  ),
  community('community', AppConstants.community, AppConstants.communityHint);

  final String apiValue;
  final String label;
  final String hint;

  const _SpaceType(this.apiValue, this.label, this.hint);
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
      appBar: AppBar(
        backgroundColor: context.palette.surface,
        surfaceTintColor: context.palette.surface,
        scrolledUnderElevation: 0,
        toolbarHeight: 72,
        titleSpacing: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: context.palette.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppConstants.newSpace,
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
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const FieldLabel(AppConstants.spaceName),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        validator: Validators.spaceName,
                        style: TextStyle(
                          fontSize: 18,
                          color: context.palette.textPrimary,
                        ),
                        onTapOutside: (_) =>
                            FocusManager.instance.primaryFocus?.unfocus(),
                        decoration: filledInputDecoration(context),
                      ),
                      const SizedBox(height: 24),
                      const FieldLabel(AppConstants.spaceType),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final type in _SpaceType.values) ...[
                              if (type.index > 0) const SizedBox(width: 16),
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
                        const SizedBox(height: 24),
                        const FieldLabel(
                          AppConstants.workEmailDomain,
                          suffix: AppConstants.optional,
                        ),
                        TextFormField(
                          controller: _domainController,
                          keyboardType: TextInputType.url,
                          autocorrect: false,
                          enableSuggestions: false,
                          validator: Validators.emailDomain,
                          style: TextStyle(
                            fontSize: 18,
                            color: context.palette.textPrimary,
                          ),
                          onTapOutside: (_) =>
                              FocusManager.instance.primaryFocus?.unfocus(),
                          decoration: filledInputDecoration(
                            context,
                            hint: 'example.com',
                            prefixIcon: Padding(
                              padding: const EdgeInsets.only(
                                left: 20,
                                right: 8,
                              ),
                              child: Text(
                                '@',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: context.palette.textMuted,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          AppConstants.workEmailDomainHelp,
                          style: TextStyle(
                            fontSize: 14,
                            color: context.palette.textMuted,
                          ),
                        ),
                      ],
                      const SizedBox(height: 28),
                      const _InfoBox(),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: CustomButton(
                  label: AppConstants.createSpace,
                  isBackgroundColor: true,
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
    return Material(
      color: selected ? context.palette.primarySoft : context.palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: selected
            ? BorderSide(color: context.palette.primary, width: 2)
            : BorderSide(color: context.palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                type.label,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: context.palette.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                type.hint,
                style: TextStyle(
                  fontSize: 14,
                  color: context.palette.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox();

  @override
  Widget build(BuildContext context) {
    const bold = TextStyle(fontWeight: FontWeight.w700);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.palette.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 22, color: context.palette.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: "You'll be the owner. We'll create "),
                  TextSpan(text: '#general', style: bold),
                  const TextSpan(text: ' and '),
                  TextSpan(text: '#announcements', style: bold),
                  const TextSpan(text: ' (admins post, everyone reads).'),
                ],
              ),
              style: TextStyle(
                fontSize: 16,
                height: 1.4,
                color: context.palette.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
