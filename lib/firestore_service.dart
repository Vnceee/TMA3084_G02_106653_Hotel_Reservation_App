import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _db = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  Stream<QuerySnapshot> streamHotels() {
    return _db.collection('hotels').snapshots();
  }

  Stream<QuerySnapshot> streamUserReservations() {
    final uid = _auth.currentUser?.uid ?? '';
    return _db
        .collection('reservations')
        .where('userId', isEqualTo: uid)
        .snapshots();
  }

  Future<void> createReservation({
    required String hotelId,
    required String hotelName,
    required int nights,
    required int guests,
    required double totalPrice,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Sign in required to create a reservation.');
    }

    await _db.collection('reservations').add({
      'userId': user.uid,
      'userEmail': user.email ?? '',
      'hotelId': hotelId,
      'hotelName': hotelName,
      'nights': nights,
      'guests': guests,
      'totalPrice': totalPrice,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
