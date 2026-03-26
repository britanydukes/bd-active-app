import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createUserProfile({
    required String uid,
    required String email,
    required String fullName,
    required String firstName,
    required String lastName,
    required String goal,
    required String dob,
    required String currentWeight,
    required String goalWeight,
    required String height,
    required String avatar,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'uid': uid,
      'email': email,
      'fullName': fullName,
      'firstName': firstName,
      'lastName': lastName,
      'goal': goal,
      'dob': dob,
      'currentWeight': currentWeight,
      'goalWeight': goalWeight,
      'height': height,
      'avatar': avatar,
      'createdAt': Timestamp.now(),
    });
  }

  Future<void> updateUserProfile({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    await _firestore.collection('users').doc(uid).update(data);
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> getUserProfile(String uid) {
    return _firestore.collection('users').doc(uid).snapshots();
  }
}