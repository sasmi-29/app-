import 'package:material_ui/material_ui.dart';

import '../core/auth_exception.dart';
import '../models/user_account.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthService? authService})
      : _authService = authService ?? const AuthService();

  final AuthService _authService;

  UserAccount? _currentUser;
  bool _isBusy = false;
  bool _initialized = false;
  String? _errorMessage;

  UserAccount? get currentUser => _currentUser;
  bool get isSignedIn => _currentUser != null;
  bool get isBusy => _isBusy;
  bool get initialized => _initialized;
  String? get errorMessage => _errorMessage;

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> loadSession() async {
    try {
      _currentUser = await _authService.restoreSession();
    } catch (_) {
      _currentUser = null;
    } finally {
      _initialized = true;
      notifyListeners();
    }
  }

  Future<bool> signUp({
    required String fullName,
    required String email,
    required String neighbourhood,
    required String password,
  }) async {
    _setBusy(true);
    try {
      _currentUser = await _authService.signUp(
        fullName: fullName,
        email: email,
        neighbourhood: neighbourhood,
        password: password,
      );
      _errorMessage = null;
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage =
          'We could not create your account right now. Please try again.';
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setBusy(true);
    try {
      _currentUser = await _authService.signIn(
        email: email,
        password: password,
      );
      _errorMessage = null;
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage =
          'Something went wrong while signing in. Please try again.';
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<bool> updateProfile({
    required String fullName,
    required String neighbourhood,
    required String bio,
  }) async {
    final user = _currentUser;
    if (user == null) return false;
    _setBusy(true);
    try {
      _currentUser = await _authService.updateProfile(
        userId: user.id,
        fullName: fullName,
        neighbourhood: neighbourhood,
        bio: bio,
      );
      _errorMessage = null;
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage =
          'We could not update your profile right now. Please try again.';
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<bool> signOut() async {
    _setBusy(true);
    try {
      await _authService.signOut();
      _currentUser = null;
      _errorMessage = null;
      return true;
    } catch (_) {
      _errorMessage = 'Could not sign out right now. Please try again.';
      return false;
    } finally {
      _setBusy(false);
    }
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }
}
