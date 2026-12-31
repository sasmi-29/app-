abstract final class TeamValidators {
  static String? teamName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a team name.';
    }
    if (trimmed.length < 3) {
      return 'Team name must be at least 3 characters.';
    }
    return null;
  }

  static String? neighbourhood(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a neighbourhood.';
    }
    if (trimmed.length < 2) {
      return 'Neighbourhood must be at least 2 characters.';
    }
    return null;
  }

  static String? venue(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a venue or court location.';
    }
    return null;
  }

  static String? schedule(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter the usual practice schedule.';
    }
    return null;
  }

  static String? description(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please add a short team description.';
    }
    if (trimmed.length < 15) {
      return 'Description should be at least 15 characters.';
    }
    return null;
  }

  static String? maxMembers(String? value, {int minAllowed = 2}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter the maximum number of players.';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a whole number.';
    }
    if (parsed < minAllowed) {
      return 'Max players must be at least $minAllowed.';
    }
    if (parsed > 100) {
      return 'Max players cannot exceed 100.';
    }
    return null;
  }
}
