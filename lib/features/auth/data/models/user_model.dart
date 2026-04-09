import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/user_entity.dart';

/// Data-layer model that extends [UserEntity].
/// Knows how to construct itself from a Firebase [User] object.
class UserModel extends UserEntity {
  const UserModel({required super.id, super.email});

  factory UserModel.fromFirebaseUser(User user) {
    return UserModel(id: user.uid, email: user.email);
  }
}
