import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/firebase_error_mapper.dart';
import '../../../../core/services/user_scope.dart';
import '../../domain/entities/app_user.dart';
import '../models/user_model.dart';

/// Wraps Firebase Auth (+ the `users/{uid}` profile document).
/// Throws [AuthException] / [ServerException]; never returns Either.
abstract interface class AuthRemoteDataSource {
  Stream<UserModel?> watchAuthState();

  UserModel? get currentUser;

  Future<UserModel> register({required String email, required String password});

  Future<UserModel> login({required String email, required String password});

  Future<void> logout();

  Future<void> sendEmailVerification();

  Future<bool> checkEmailVerified();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._auth, this._scope);

  final FirebaseAuth _auth;
  final UserScope _scope;

  /// `userChanges()` (not `authStateChanges()`) so a `reload()` that flips
  /// `emailVerified` also emits — the router needs that.
  @override
  Stream<UserModel?> watchAuthState() => firebaseStream(
        () => _auth.userChanges().map(
              (user) => user == null ? null : UserModel.fromFirebaseUser(user),
            ),
      );

  @override
  UserModel? get currentUser {
    final user = _auth.currentUser;
    return user == null ? null : UserModel.fromFirebaseUser(user);
  }

  @override
  Future<UserModel> register({
    required String email,
    required String password,
  }) =>
      firebaseCall(() async {
        final credential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        final user = _requireUser(credential.user);
        final model = UserModel(
          uid: user.uid,
          email: user.email ?? email,
          displayName: AppUser.defaultDisplayNameFor(email),
          emailVerified: false,
        );
        await user.updateDisplayName(model.displayName);
        await _scope.userDoc.set(model.toFirestore(), SetOptions(merge: true));
        await user.sendEmailVerification();
        return model;
      });

  @override
  Future<UserModel> login({required String email, required String password}) =>
      firebaseCall(() async {
        final credential = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        return UserModel.fromFirebaseUser(_requireUser(credential.user));
      });

  @override
  Future<void> logout() => firebaseCall(_auth.signOut);

  @override
  Future<void> sendEmailVerification() => firebaseCall(
        () => _requireUser(_auth.currentUser).sendEmailVerification(),
      );

  @override
  Future<bool> checkEmailVerified() => firebaseCall(() async {
        await _requireUser(_auth.currentUser).reload();
        return _auth.currentUser?.emailVerified ?? false;
      });

  static User _requireUser(User? user) =>
      user ??
      (throw const AuthException(
        code: AuthException.notSignedInCode,
        message: 'No signed-in user',
      ));
}
