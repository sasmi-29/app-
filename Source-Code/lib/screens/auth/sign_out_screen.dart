import 'package:material_ui/material_ui.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_spacing.dart';
import '../../utils/responsive.dart';
import '../../widgets/form_error_banner.dart';
import '../../widgets/surface_card.dart';

class SignOutScreen extends StatelessWidget {
  const SignOutScreen({
    super.key,
    required this.authProvider,
    required this.onSignedOut,
    required this.onCancel,
  });

  final AuthProvider authProvider;
  final VoidCallback onSignedOut;
  final VoidCallback onCancel;

  Future<void> _confirmSignOut(BuildContext context) async {
    final ok = await authProvider.signOut();
    if (ok && context.mounted) {
      onSignedOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Sign out')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: authProvider,
          builder: (context, _) {
            final user = authProvider.currentUser;
            return Center(
              child: SingleChildScrollView(
                padding: Responsive.pagePadding(context),
                child: ResponsiveContainer(
                  maxWidth: AppSpacing.maxFormWidth,
                  child: SurfaceCard(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              color: colors.errorContainer.withValues(alpha: 0.7),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.logout_rounded,
                              size: 32,
                              color: colors.error,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'Sign out of Tevora?',
                          textAlign: TextAlign.center,
                          style: textTheme.headlineSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          user == null
                              ? 'Your current session will be cleared on this device.'
                              : 'You are signed in as ${user.fullName} (${user.email}). Your account stays saved locally so you can sign back in anytime.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium,
                        ),
                        if (authProvider.errorMessage != null) ...[
                          const SizedBox(height: AppSpacing.md),
                          FormErrorBanner(
                            message: authProvider.errorMessage!,
                            onDismiss: authProvider.clearError,
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: colors.error,
                            foregroundColor: colors.onError,
                          ),
                          onPressed: authProvider.isBusy
                              ? null
                              : () => _confirmSignOut(context),
                          icon: authProvider.isBusy
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.logout_rounded),
                          label: const Text('Sign out'),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        OutlinedButton(
                          onPressed: authProvider.isBusy ? null : onCancel,
                          child: const Text('Keep me signed in'),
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
