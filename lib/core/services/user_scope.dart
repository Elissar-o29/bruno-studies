import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../constants/app_constants.dart';
import '../error/exceptions.dart';

typedef JsonMap = Map<String, dynamic>;

/// Gives data sources the Firestore references of the signed-in user
/// (`users/{uid}/...`). Throws [AuthException] if nobody is signed in.
class UserScope {
  const UserScope(this._auth, this.firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore firestore;

  String get uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw const AuthException(
        code: AuthException.notSignedInCode,
        message: 'No signed-in user',
      );
    }
    return uid;
  }

  DocumentReference<JsonMap> get userDoc =>
      firestore.collection(AppConstants.usersCollection).doc(uid);

  CollectionReference<JsonMap> get subjects =>
      userDoc.collection(AppConstants.subjectsCollection);

  CollectionReference<JsonMap> get tasks =>
      userDoc.collection(AppConstants.tasksCollection);
}
