import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> saveUser({
    required String uid,
    required String name,
    required String email,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'uid': uid,
      'name': name,
      'email': email,
      'createdAt': Timestamp.now(),
    });
  }

  Future<void> createAppointment({
    required String userId,
    required String doctorName,
    required String specialist,
    required String hospital,
    required String date,
    required String time,
  }) async {
    await _firestore.collection('appointments').add({
      'userId': userId,
      'doctorName': doctorName,
      'specialist': specialist,
      'hospital': hospital,
      'date': date,
      'time': time,
      'status': 'Menunggu',
      'createdAt': Timestamp.now(),
    });
  }

  Stream<QuerySnapshot> getUserAppointments(String userId) {
    return _firestore
        .collection('appointments')
        .where('userId', isEqualTo: userId)
        .snapshots();
  }

  Stream<QuerySnapshot> getAllAppointments() {
    return _firestore.collection('appointments').snapshots();
  }

  Future<void> updateAppointmentStatus({
    required String appointmentId,
    required String status,
  }) async {
    await _firestore.collection('appointments').doc(appointmentId).update({
      'status': status,
    });
  }

  Future<void> cancelAppointment(String appointmentId) async {
    await _firestore.collection('appointments').doc(appointmentId).update({
      'status': 'Dibatalkan',
    });
  }

  Future<void> updateUserProfile({
    required String uid,
    required String name,
  }) async {
    await _firestore.collection('users').doc(uid).update({
      'name': name,
    });
  }

  Stream<DocumentSnapshot> getUserData(String uid) {
    return _firestore.collection('users').doc(uid).snapshots();
  }
}