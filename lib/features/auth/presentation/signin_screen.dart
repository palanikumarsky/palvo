import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_text_styles.dart';
import 'package:palvo/core/utils/validators.dart';
import 'package:palvo/core/widgets/custom_button.dart';
import 'package:palvo/core/widgets/custom_text_form_field.dart';
import 'package:palvo/features/auth/bloc/auth_bloc.dart';
import 'package:palvo/features/auth/presentation/signup_screen.dart';
import 'package:palvo/features/auth/widgets/auth_header.dart';
import 'package:palvo/features/shell/presentation/main_shell.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    emailController.text = "ravi@palvo.com";
    passwordController.text = "Password123";
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _onSignIn() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    context.read<AuthBloc>().add(
      AuthSignInRequested(
        email: emailController.text.trim(),
        password: passwordController.text,
      ),
    );
  }

  void _onAuthStateChanged(BuildContext context, AuthState state) {
    // AuthBloc is app-wide; only react while this screen is on top so a
    // sign-up on a pushed screen doesn't also trigger navigation here.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;

    if (state is AuthAuthenticated) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainShell()),
      );
    } else if (state is AuthFailure) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      backgroundColor: palette.authBackground,
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const AuthHeader(),
                  const SizedBox(height: 20),
                  CustomTextFormField(
                    controller: emailController,
                    label: AppConstants.email,
                    hintText: AppConstants.enterEmail,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 20),
                  CustomTextFormField(
                    controller: passwordController,
                    label: AppConstants.password,
                    hintText: AppConstants.enterPassword,
                    isPassword: true,
                    validator: Validators.password,
                  ),
                  const SizedBox(height: 20),
                  BlocConsumer<AuthBloc, AuthState>(
                    listener: _onAuthStateChanged,
                    builder: (context, state) => CustomButton(
                      label: AppConstants.signIn,
                      isBackgroundColor: true,
                      isLoading: state is AuthLoading,
                      onPressed: _onSignIn,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Divider(thickness: 1, color: palette.divider),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          AppConstants.newToPalvo,
                          style: TextStyles.greyRegular16.copyWith(
                            color: palette.textMuted,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(thickness: 1, color: palette.divider),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  CustomButton(
                    label: AppConstants.createAccount,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SignupScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
