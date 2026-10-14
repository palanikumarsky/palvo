import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_text_styles.dart';
import 'package:palvo/core/utils/setup_code_formatter.dart';
import 'package:palvo/core/utils/validators.dart';
import 'package:palvo/core/widgets/custom_banner.dart';
import 'package:palvo/core/widgets/custom_button.dart';
import 'package:palvo/core/widgets/custom_text_form_field.dart';
import 'package:palvo/features/auth/bloc/auth_bloc.dart';
import 'package:palvo/features/shell/presentation/main_shell.dart';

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
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController setupCodeController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    setupCodeController.dispose();
    super.dispose();
  }

  void _onCreateAccount() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    context.read<AuthBloc>().add(
      AuthSignUpRequested(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        setupCode: setupCodeController.text.trim(),
      ),
    );
  }

  void _onAuthStateChanged(BuildContext context, AuthState state) {
    // AuthBloc is app-wide; only react while this screen is on top.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;

    if (state is AuthAuthenticated) {
      // Clear the stack so the sign-in screen underneath is removed too.
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const MainShell()),
        (route) => false,
      );
    } else if (state is AuthFailure) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final double spaceHeight = 5.0;
    final palette = context.palette;
    return Scaffold(
      backgroundColor: palette.authBackground,
      appBar: AppBar(
        backgroundColor: palette.authBackground,
        title: Text(
          AppConstants.createYourAccount,
          style: TextStyles.blackBold20.copyWith(color: palette.textPrimary),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Scrollable fields
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: spaceHeight),
                      const CustomBanner(
                        message:
                            'Palvo is invite-only right now. Use the email and setup code you were given.',
                      ),
                      const SizedBox(height: 20),
                      CustomTextFormField(
                        controller: nameController,
                        label: AppConstants.name,
                        hintText: AppConstants.enterName,
                        validator: Validators.name,
                      ),
                      SizedBox(height: spaceHeight),
                      CustomTextFormField(
                        controller: emailController,
                        label: AppConstants.email,
                        hintText: AppConstants.enterEmail,
                        keyboardType: TextInputType.emailAddress,
                        validator: Validators.email,
                      ),
                      SizedBox(height: spaceHeight),
                      CustomTextFormField(
                        controller: setupCodeController,
                        label: 'Setup code',
                        hintText: 'XXXX-XXXX-XXXX',
                        keyboardType: TextInputType
                            .visiblePassword, // letters+numbers, no emoji/suggestions bar
                        autocorrect: false,
                        inputFormatters: [SetupCodeFormatter()],
                        validator: Validators.setupCode,
                        style: const TextStyle(
                          fontFamily:
                              'monospace', // fixed-width like the mockup
                          fontFamilyFallback: ['Courier'], // iOS fallback
                          fontSize: 18,
                          letterSpacing: 2,
                        ),
                      ),
                      SizedBox(height: spaceHeight),
                      CustomTextFormField(
                        controller: passwordController,
                        label: AppConstants.password,
                        hintText: AppConstants.enterPassword,
                        isPassword: true,
                        validator: Validators.password,
                      ),
                      const SizedBox(height: 20),
                      CustomTextFormField(
                        controller: confirmPasswordController,
                        label: AppConstants.confirmPassword,
                        hintText: AppConstants.confirmPassword,
                        isPassword: true,
                        validator: Validators.confirmPassword(
                          () => passwordController.text,
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // Fixed bottom button
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: BlocConsumer<AuthBloc, AuthState>(
                  listener: _onAuthStateChanged,
                  builder: (context, state) => CustomButton(
                    label: AppConstants.createAccount,
                    isBackgroundColor: true,
                    isLoading: state is AuthLoading,
                    onPressed: _onCreateAccount,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
