import 'package:material_ui/material_ui.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_spacing.dart';
import '../../utils/responsive.dart';
import '../../utils/validators.dart';
import '../../widgets/form_error_banner.dart';
import '../../widgets/surface_card.dart';
import '../../widgets/tevora_logo.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({
    super.key,
    required this.authProvider,
    required this.onGoToSignUp,
    required this.onSignedIn,
  });

  final AuthProvider authProvider;
  final VoidCallback onGoToSignUp;
  final VoidCallback onSignedIn;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _submittedOnce = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    setState(() => _submittedOnce = true);
    widget.authProvider.clearError();
    if (!_formKey.currentState!.validate()) return;

    final ok = await widget.authProvider.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (ok) {
      widget.onSignedIn();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.authProvider,
          builder: (context, _) {
            final auth = widget.authProvider;
            return SingleChildScrollView(
              padding: Responsive.pagePadding(context),
              child: ResponsiveContainer(
                maxWidth: AppSpacing.maxFormWidth,
                child: SurfaceCard(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: _submittedOnce
                        ? AutovalidateMode.onUserInteraction
                        : AutovalidateMode.disabled,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: TevoraLogo(showTagline: true),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text('Welcome back', style: textTheme.headlineSmall),
                        const SizedBox(height: 4),
                        Text(
                          'Sign in to manage your neighbourhood teams and updates.',
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        if (auth.errorMessage != null) ...[
                          FormErrorBanner(
                            message: auth.errorMessage!,
                            onDismiss: auth.clearError,
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        TextFormField(
                          controller: _emailController,
                          enabled: !auth.isBusy,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(
                            labelText: 'Email address',
                            hintText: 'you@example.com',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: Validators.email,
                          onChanged: (_) => auth.clearError(),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _passwordController,
                          enabled: !auth.isBusy,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          onFieldSubmitted: (_) => _handleSubmit(),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            hintText: 'Enter your password',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              tooltip: _obscurePassword
                                  ? 'Show password'
                                  : 'Hide password',
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          validator: Validators.signInPassword,
                          onChanged: (_) => auth.clearError(),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        FilledButton(
                          onPressed: auth.isBusy ? null : _handleSubmit,
                          child: auth.isBusy
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                  ),
                                )
                              : const Text('Sign in'),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'New to Tevora?',
                              style: textTheme.bodyMedium,
                            ),
                            TextButton(
                              onPressed: auth.isBusy
                                  ? null
                                  : () {
                                      auth.clearError();
                                      widget.onGoToSignUp();
                                    },
                              child: Text(
                                'Create account',
                                style: TextStyle(color: colors.primary),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
