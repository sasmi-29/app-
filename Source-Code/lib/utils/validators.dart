abstract final class Validators {
  static final _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static String? fullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your full name.';
    }
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters long.';
    }
    return null;
  }

  static String? neighbourhood(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your neighbourhood or area.';
    }
    if (trimmed.length < 2) {
      return 'Neighbourhood name must be at least 2 characters.';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email address.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address (for example, name@example.com).';
    }
    return null;
  }

  static String? signInPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password.';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    return null;
  }

  static String? newPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Please create a password.';
    }
    if (password.length < 8) {
      return 'Use at least 8 characters for your password.';
    }
    if (!RegExp(r'[A-Za-z]').hasMatch(password)) {
      return 'Include at least one letter in your password.';
    }
    if (!RegExp(r'\d').hasMatch(password)) {
      return 'Include at least one number in your password.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password.';
    }
    if (value != password) {
      return 'Passwords do not match. Please try again.';
    }
    return null;
  }
}
