import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/features/auth/widgets/auth_layout.dart';
import 'package:palvo/core/config/api_config.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/errors/auth_exception.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/utils/validators.dart';
import 'package:palvo/core/widgets/custom_banner.dart';
import 'package:palvo/core/widgets/custom_button.dart';
import 'package:palvo/core/widgets/custom_text_form_field.dart';
import 'package:palvo/core/widgets/page_header.dart';
import 'package:palvo/features/auth/bloc/auth_bloc.dart';
import 'package:palvo/features/auth/presentation/signup_screen.dart';
import 'package:palvo/features/auth/widgets/auth_header.dart';
import 'package:palvo/mock/fixtures/users.dart';
import 'package:palvo/mock/mock_config.dart';

/// Screen 01. Navigation away from here (to the shell once signed in) is
/// handled at the app root.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  /// The failure shown in the red box. Set from [SignInFailure] and cleared
  /// when the user edits a field or tries again.
  AuthException? _error;

  /// Shows the "waking up" hint once sign-in has been running for a while,
  /// since a sleeping server can take up to a minute to answer.
  Timer? _slowRequestTimer;
  bool _isSlow = false;

  /// Seconds left before the API accepts another attempt after a 429. The
  /// button stays disabled until it reaches 0.
  Timer? _retryTimer;
  int _retrySeconds = 0;

  @override
  void initState() {
    super.initState();
    // Prefill a fixture account when running against mocks.
    if (MockConfig.enabled) {
      emailController.text = mockUsers().first.email;
      passwordController.text = mockPassword;
    }
  }

  @override
  void dispose() {
    _slowRequestTimer?.cancel();
    _retryTimer?.cancel();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _onSignIn() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    context.read<AuthBloc>().add(
      SignInSubmitted(
        email: emailController.text.trim(),
        password: passwordController.text,
      ),
    );
  }

  void _onFieldChanged(String _) {
    // Keep the rate-limit message while the button is disabled, so it's
    // clear why.
    if (_error != null && _retrySeconds == 0) setState(() => _error = null);
  }

  void _trackSlowRequest(AuthState state) {
    _slowRequestTimer?.cancel();
    if (state is SignInInProgress) {
      _slowRequestTimer = Timer(ApiConfig.slowRequestHint, () {
        if (mounted) setState(() => _isSlow = true);
      });
    } else if (_isSlow) {
      setState(() => _isSlow = false);
    }
  }

  void _startRetryCountdown(Duration retryAfter) {
    _retryTimer?.cancel();
    setState(() => _retrySeconds = retryAfter.inSeconds);
    _retryTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      setState(() {
        _retrySeconds--;
        if (_retrySeconds <= 0) {
          timer.cancel();
          _error = null;
        }
      });
    });
  }

  String get _errorMessage => _error!.code == AuthException.rateLimited
      ? AuthException.rateLimitedMessage(
          _retrySeconds > 0 ? Duration(seconds: _retrySeconds) : null,
        )
      : _error!.message;

  void _onAuthStateChanged(BuildContext context, AuthState state) {
    _trackSlowRequest(state);

    // Sign-up shares these states; only react to this screen's own attempts.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;

    switch (state) {
      case SignInInProgress():
        if (_error != null) setState(() => _error = null);
      case SignInFailure(:final error):
        setState(() => _error = error);
        final retryAfter = error.retryAfter;
        if (error.code == AuthException.rateLimited && retryAfter != null) {
          _startRetryCountdown(retryAfter);
        }
      case Authenticated():
        // Lets password managers offer to save the credentials.
        TextInput.finishAutofillContext();
      default:
    }
  }

  /// Errors that belong to one field are drawn under it; anything else
  /// (rate limits, network, removed access) goes in a box above the button.
  String? get _emailError =>
      _error?.code == AuthException.accountNotFound ? _errorMessage : null;

  String? get _passwordError =>
      _error?.code == AuthException.invalidCredentials ? _errorMessage : null;

  bool get _showErrorBox =>
      _error != null && _emailError == null && _passwordError == null;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AuthLayout(
      child: Scaffold(
        backgroundColor: palette.authBackground,
        body: Stack(
          children: [
            const AuthBackdrop(showDot: true),
            SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
                    sliver: SliverToBoxAdapter(
                      child: AutofillGroup(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const AuthLogo(),
                              const SizedBox(height: 40),
                              const Headline(
                                AppConstants.welcomeBack,
                                subtitle: AppConstants.signInPrompt,
                              ),
                              const SizedBox(height: 28),
                              CustomTextFormField(
                                controller: emailController,
                                label: AppConstants.email,
                                hintText: AppConstants.enterEmail,
                                prefixIcon: LucideIcons.mail,
                                keyboardType: TextInputType.emailAddress,
                                autocorrect: false,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                                validator: Validators.email,
                                onChanged: _onFieldChanged,
                                errorText: _emailError,
                              ),
                              const SizedBox(height: 18),
                              CustomTextFormField(
                                controller: passwordController,
                                label: AppConstants.password,
                                hintText: AppConstants.enterPassword,
                                prefixIcon: LucideIcons.lock,
                                isPassword: true,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.password],
                                // Not empty only: length rules apply at sign-up.
                                validator: Validators.loginPassword,
                                onChanged: _onFieldChanged,
                                errorText: _passwordError,
                                onFieldSubmitted: (_) {
                                  if (_retrySeconds == 0) _onSignIn();
                                },
                              ),
                              const SizedBox(height: 24),
                              BlocConsumer<AuthBloc, AuthState>(
                                listener: _onAuthStateChanged,
                                builder: (context, state) => Column(
                                  children: [
                                    if (_showErrorBox) ...[
                                      CustomBanner.error(
                                        message: _errorMessage,
                                      ),
                                      const SizedBox(height: 16),
                                    ],
                                    CustomButton.primary(
                                      label: AppConstants.signIn,
                                      trailingIcon: LucideIcons.arrowRight,
                                      isLoading: state is SignInInProgress,
                                      onPressed: _retrySeconds > 0
                                          ? null
                                          : _onSignIn,
                                    ),
                                    if (_isSlow &&
                                        state is SignInInProgress) ...[
                                      const SizedBox(height: 12),
                                      Text(
                                        AppConstants.wakingUpServer,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: palette.textMuted,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              const CustomBanner.muted(
                                message: AppConstants.forgotPasswordHelp,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Keeps the sign-up link at the bottom on tall screens.
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                        child: AuthFooterLink(
                          prompt: AppConstants.newToPalvo,
                          action: AppConstants.createAccount,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SignupScreen(),
                            ),
                          ),
                        ),
                      ),
                    ),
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
