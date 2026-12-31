import 'package:material_ui/material_ui.dart';

import '../models/membership_request.dart';
import '../models/sport_team.dart';

/// Centralizes visibility rules so private details are only shown to authorized users.
abstract final class PrivacyGuard {
  /// Organizer email is visible only to the organizer themselves or approved members.
  static bool canViewOrganizerEmail({
    required SportTeam team,
    required String? viewerUserId,
    MembershipRequest? viewerRequest,
  }) {
    if (team.isOrganizedBy(viewerUserId)) return true;
    return viewerRequest?.isApproved ?? false;
  }

  /// Applicant contact emails are restricted strictly to the team's organizer.
  static bool canViewApplicantEmail({
    required SportTeam team,
    required String? viewerUserId,
  }) {
    return team.isOrganizedBy(viewerUserId);
  }

  /// Asks explicitly before filtering by the resident's neighbourhood (on-demand only).
  static Future<bool> confirmUseNeighbourhood(
    BuildContext context, {
    required String neighbourhood,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Use your neighbourhood?'),
        content: Text(
          'Tevora never tracks GPS location automatically or in the background. '
          'Would you like to filter teams by your saved neighbourhood ($neighbourhood)?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            icon: const Icon(Icons.my_location_rounded, size: 18),
            label: const Text('Filter to my area'),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
