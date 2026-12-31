import 'package:material_ui/material_ui.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_spacing.dart';
import '../../utils/responsive.dart';
import '../../utils/validators.dart';
import '../../widgets/form_error_banner.dart';
import '../../widgets/surface_card.dart';
import '../../widgets/tevora_logo.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({
    super.key,
    required this.authProvider,
    required this.onGoToSignIn,
    required this.onSignedUp,
  });

  final AuthProvider authProvider;
  final VoidCallback onGoToSignIn;
  final VoidCallback onSignedUp;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _neighbourhoodController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _submittedOnce = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _neighbourhoodController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    setState(() => _submittedOnce = true);
    widget.authProvider.clearError();
    if (!_formKey.currentState!.validate()) return;

    final ok = await widget.authProvider.signUp(
      fullName: _nameController.text,
      email: _emailController.text,
      neighbourhood: _neighbourhoodController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (ok) {
      widget.onSignedUp();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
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
                        Text('Join your neighbourhood',
                            style: textTheme.headlineSmall),
                        const SizedBox(height: 4),
                        Text(
                          'Create a free local account to save teams and connect with neighbours.',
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
                          controller: _nameController,
                          enabled: !auth.isBusy,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Full name',
                            hintText: 'e.g. Maya Patel',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                          validator: Validators.fullName,
                          onChanged: (_) => auth.clearError(),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _emailController,
                          enabled: !auth.isBusy,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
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
                          controller: _neighbourhoodController,
                          enabled: !auth.isBusy,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Neighbourhood',
                            hintText: 'e.g. Oakridge',
                            prefixIcon: Icon(Icons.location_on_outlined),
                          ),
                          validator: Validators.neighbourhood,
                          onChanged: (_) => auth.clearError(),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _passwordController,
                          enabled: !auth.isBusy,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            hintText: 'At least 8 characters',
                            helperText: 'Use 8+ characters with a letter and a number.',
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
                          validator: Validators.newPassword,
                          onChanged: (_) => auth.clearError(),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _confirmController,
                          enabled: !auth.isBusy,
                          obscureText: _obscureConfirm,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _handleSubmit(),
                          decoration: InputDecoration(
                            labelText: 'Confirm password',
                            hintText: 'Re-enter your password',
                            prefixIcon: const Icon(Icons.verified_user_outlined),
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                () => _obscureConfirm = !_obscureConfirm,
                              ),
                              tooltip: _obscureConfirm
                                  ? 'Show password'
                                  : 'Hide password',
                              icon: Icon(
                                _obscureConfirm
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          validator: (val) => Validators.confirmPassword(
                            val,
                            _passwordController.text,
                          ),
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
                              : const Text('Create account'),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already have an account?',
                              style: textTheme.bodyMedium,
                            ),
                            TextButton(
                              onPressed: auth.isBusy
                                  ? null
                                  : () {
                                      auth.clearError();
                                      widget.onGoToSignIn();
                                    },
                              child: Text(
                                'Sign in',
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
