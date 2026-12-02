import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/features/auth/widgets/auth_layout.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/utils/setup_code_formatter.dart';
import 'package:palvo/core/utils/validators.dart';
import 'package:palvo/core/widgets/custom_banner.dart';
import 'package:palvo/core/widgets/custom_button.dart';
import 'package:palvo/core/widgets/custom_text_form_field.dart';
import 'package:palvo/core/widgets/field_styles.dart';
import 'package:palvo/core/widgets/page_header.dart';
import 'package:palvo/features/auth/bloc/auth_bloc.dart';
import 'package:palvo/features/auth/widgets/auth_header.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController setupCodeController = TextEditingController();

  /// The failure shown above the button. Every sign-up failure is the same
  /// generic message, so there's nothing to attach to a single field.
  String? _error;

  @override
  void initState() {
    super.initState();
    // Repaint the password rule as it's typed.
    passwordController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    setupCodeController.dispose();
    super.dispose();
  }

  void _onCreateAccount() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    context.read<AuthBloc>().add(
      SignUpSubmitted(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        setupCode: setupCodeController.text.trim(),
      ),
    );
  }

  /// Success is handled at the app root, which replaces this whole stack
  /// with the shell.
  void _onAuthStateChanged(BuildContext context, AuthState state) {
    // AuthBloc is app-wide; only react while this screen is on top.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;

    if (state is SignInInProgress && _error != null) {
      setState(() => _error = null);
    } else if (state is SignInFailure) {
      setState(() => _error = state.error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final passwordMet = passwordController.text.length >= 8;
    return AuthLayout(
      child: Scaffold(
        backgroundColor: palette.authBackground,
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppBackButton(),
                        const SizedBox(height: 24),
                        const Headline(AppConstants.createYourAccount),
                        const SizedBox(height: 16),
                        const CustomBanner(
                          message: AppConstants.inviteOnlyNotice,
                        ),
                        const SizedBox(height: 24),
                        CustomTextFormField(
                          controller: nameController,
                          label: AppConstants.name,
                          hintText: AppConstants.enterName,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.name],
                          validator: Validators.name,
                        ),
                        const SizedBox(height: 18),
                        CustomTextFormField(
                          controller: emailController,
                          label: AppConstants.email,
                          hintText: AppConstants.enterEmail,
                          keyboardType: TextInputType.emailAddress,
                          autocorrect: false,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          validator: Validators.email,
                        ),
                        const SizedBox(height: 18),
                        CustomTextFormField(
                          controller: setupCodeController,
                          label: AppConstants.setupCode,
                          hintText: 'XXXX-XXXX-XXXX',
                          // Letters and numbers, no emoji or suggestions bar.
                          keyboardType: TextInputType.visiblePassword,
                          autocorrect: false,
                          textInputAction: TextInputAction.next,
                          inputFormatters: [SetupCodeFormatter()],
                          validator: Validators.setupCode,
                          style: inviteCodeTextStyle,
                          helperText: AppConstants.setupCodeHelp,
                        ),
                        const SizedBox(height: 18),
                        CustomTextFormField(
                          controller: passwordController,
                          label: AppConstants.password,
                          hintText: AppConstants.enterPassword,
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.newPassword],
                          validator: Validators.password,
                          onFieldSubmitted: (_) => _onCreateAccount(),
                          helper: passwordMet
                              ? const FieldMessage.success(
                                  AppConstants.passwordRule,
                                )
                              : const FieldMessage(AppConstants.passwordRule),
                        ),
                      ],
                    ),
                  ),
                ),

                // Fixed bottom button
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                  child: BlocConsumer<AuthBloc, AuthState>(
                    listener: _onAuthStateChanged,
                    builder: (context, state) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_error != null) ...[
                          CustomBanner.error(message: _error!),
                          const SizedBox(height: 12),
                        ],
                        CustomButton.primary(
                          label: AppConstants.createAccountButton,
                          isLoading: state is SignInInProgress,
                          onPressed: _onCreateAccount,
                        ),
                      ],
                    ),
                  ),
                ),
                AuthFooterLink(
                  prompt: AppConstants.alreadyHaveAccount,
                  action: AppConstants.signIn,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
