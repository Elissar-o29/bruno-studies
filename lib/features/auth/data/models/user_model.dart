import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/services/user_scope.dart';
import '../../domain/entities/app_user.dart';

/// Maps Firebase's [User] → [AppUser], and builds the `users/{uid}` document.
class UserModel {
  const UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.emailVerified,
  });

  factory UserModel.fromFirebaseUser(User user) {
    final email = user.email ?? '';
    final name = user.displayName;
    return UserModel(
      uid: user.uid,
      email: email,
      displayName: (name == null || name.isEmpty)
          ? AppUser.defaultDisplayNameFor(email)
          : name,
      emailVerified: user.emailVerified,
    );
  }

  final String uid;
  final String email;
  final String displayName;
  final bool emailVerified;

  /// Fields of the profile document written once at sign-up.
  JsonMap toFirestore() => {
        'email': email,
        'displayName': displayName,
        'createdAt': FieldValue.serverTimestamp(),
      };

  AppUser toEntity() => AppUser(
        uid: uid,
        email: email,
        displayName: displayName,
        emailVerified: emailVerified,
      );
}
