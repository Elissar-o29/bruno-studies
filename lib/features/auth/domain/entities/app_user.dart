import 'package:equatable/equatable.dart';

/// The signed-in user, independent of Firebase's `User` class.
class AppUser extends Equatable {
  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.emailVerified,
  });

  final String uid;
  final String email;
  final String displayName;
  final bool emailVerified;

  /// Sign-up has no name field, so the name starts as the part of the email
  /// before "@" (e.g. `bruno.bear@mail.com` → `bruno.bear`).
  static String defaultDisplayNameFor(String email) {
    final at = email.indexOf('@');
    return at > 0 ? email.substring(0, at) : email;
  }

  @override
  List<Object?> get props => [uid, email, displayName, emailVerified];
}
