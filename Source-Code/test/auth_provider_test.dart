import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tevora/providers/auth_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('signUp creates account, prevents duplicates, and supports signOut/signIn',
      () async {
    final auth = AuthProvider();

    final created = await auth.signUp(
      fullName: 'Maya Patel',
      email: 'maya@example.com',
      neighbourhood: 'Oakridge',
      password: 'Password1',
    );
    expect(created, isTrue);
    expect(auth.isSignedIn, isTrue);
    expect(auth.currentUser?.initials, 'MP');
    expect(auth.errorMessage, isNull);

    final duplicate = await auth.signUp(
      fullName: 'Maya Duplicate',
      email: 'MAYA@example.com',
      neighbourhood: 'Oakridge',
      password: 'Password1',
    );
    expect(duplicate, isFalse);
    expect(auth.errorMessage, contains('already exists'));

    final signedOut = await auth.signOut();
    expect(signedOut, isTrue);
    expect(auth.isSignedIn, isFalse);

    final badPassword = await auth.signIn(
      email: 'maya@example.com',
      password: 'WrongPassword1',
    );
    expect(badPassword, isFalse);
    expect(auth.errorMessage, contains('Incorrect password'));

    final unknownEmail = await auth.signIn(
      email: 'nobody@example.com',
      password: 'Password1',
    );
    expect(unknownEmail, isFalse);
    expect(auth.errorMessage, contains('No Tevora account'));

    final signedIn = await auth.signIn(
      email: 'maya@example.com',
      password: 'Password1',
    );
    expect(signedIn, isTrue);
    expect(auth.currentUser?.email, 'maya@example.com');
  });
}
