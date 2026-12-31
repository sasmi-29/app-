import 'package:material_ui/material_ui.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_spacing.dart';
import '../../utils/responsive.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/surface_card.dart';
import '../auth/sign_in_screen.dart';
import '../auth/sign_out_screen.dart';
import '../auth/sign_up_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.authProvider,
    required this.themeMode,
    required this.onThemeModeChanged,
    this.joinedTeamsCount = 0,
  });

  final AuthProvider authProvider;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final int joinedTeamsCount;

  void _openSignIn(BuildContext context) {
    authProvider.clearError();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => SignInScreen(
          authProvider: authProvider,
          onGoToSignUp: () {
            Navigator.of(routeContext).pop();
            _openSignUp(context);
          },
          onSignedIn: () {
            Navigator.of(routeContext).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Welcome back to Tevora!')),
            );
          },
        ),
      ),
    );
  }

  void _openSignUp(BuildContext context) {
    authProvider.clearError();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => SignUpScreen(
          authProvider: authProvider,
          onGoToSignIn: () {
            Navigator.of(routeContext).pop();
            _openSignIn(context);
          },
          onSignedUp: () {
            Navigator.of(routeContext).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Your Tevora account is ready.')),
            );
          },
        ),
      ),
    );
  }

  void _openSignOut(BuildContext context) {
    authProvider.clearError();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => SignOutScreen(
          authProvider: authProvider,
          onSignedOut: () {
            Navigator.of(routeContext).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('You have signed out safely.')),
            );
          },
          onCancel: () => Navigator.of(routeContext).pop(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: ListenableBuilder(
        listenable: authProvider,
        builder: (context, _) {
          final user = authProvider.currentUser;
          return ResponsiveContainer(
            maxWidth: 760,
            child: ListView(
              padding: Responsive.pagePadding(context),
              children: [
                const SectionHeader(
                  title: 'Profile',
                  subtitle: 'Manage your resident account and display preferences.',
                ),
                const SizedBox(height: AppSpacing.lg),
                if (user == null)
                  SurfaceCard(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: colors.primaryContainer,
                              child: Icon(
                                Icons.person_outline_rounded,
                                size: 30,
                                color: colors.primary,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Browsing as guest',
                                    style: textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Sign in or create a free account to save teams and connect locally.',
                                    style: textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            FilledButton.icon(
                              onPressed: () => _openSignIn(context),
                              icon: const Icon(Icons.login_rounded),
                              label: const Text('Sign in'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _openSignUp(context),
                              icon: const Icon(Icons.person_add_outlined),
                              label: const Text('Create account'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                else
                  SurfaceCard(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: colors.primary,
                              foregroundColor: colors.onPrimary,
                              child: Text(
                                user.initials,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(user.fullName, style: textTheme.titleLarge),
                                  const SizedBox(height: 2),
                                  Text(user.email, style: textTheme.bodyMedium),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      StatusBadge(
                                        icon: Icons.location_on_outlined,
                                        label: user.neighbourhood.isEmpty
                                            ? 'Local resident'
                                            : user.neighbourhood,
                                        tone: BadgeTone.primary,
                                      ),
                                      StatusBadge(
                                        icon: Icons.groups_outlined,
                                        label:
                                            '$joinedTeamsCount ${joinedTeamsCount == 1 ? 'team' : 'teams'} joined',
                                        tone: BadgeTone.success,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.error,
                            side: BorderSide(
                              color: colors.error.withValues(alpha: 0.45),
                            ),
                          ),
                          onPressed: () => _openSignOut(context),
                          icon: const Icon(Icons.logout_rounded),
                          label: const Text('Sign out'),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Appearance', style: textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Choose how Tevora looks on your phone or desktop.',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto_outlined),
                            label: Text('System'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_outlined),
                            label: Text('Light'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_outlined),
                            label: Text('Dark'),
                          ),
                        ],
                        selected: {themeMode},
                        onSelectionChanged: (selection) {
                          if (selection.isNotEmpty) {
                            onThemeModeChanged(selection.first);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SurfaceCard(
                  child: Row(
                    children: [
                      Icon(Icons.shield_outlined, color: colors.primary),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Your Tevora profile and preferences are stored locally on this device for privacy.',
                          style: textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
