import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RequestService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// 📩 SEND REQUEST (FULL FIXED)
  Future<void> sendRequest({
    required String itemId,
    required String itemName,
    required String ownerId,
    required String ownerEmail,

    /// ✅ NEW FIELDS (IMPORTANT)
    required String requesterName,
    required String requesterEmail,
    required String requesterPhone,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception("User not logged in");
    }

    await _db.collection('requests').add({
      'itemId': itemId,
      'itemName': itemName,

      /// 👇 OWNER INFO
      'ownerId': ownerId,
      'ownerEmail': ownerEmail,

      /// 👇 REQUESTER INFO (FULL)
      'requesterId': user.uid,
      'requesterName': requesterName,
      'requesterEmail': requesterEmail,
      'requesterPhone': requesterPhone,

      /// 👇 STATUS
      'status': 'pending',

      /// 👇 TIME
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  /// 📥 OWNER: GET REQUESTS FOR MY ITEMS
  Stream<QuerySnapshot> getRequestsForOwner(String ownerId) {
    return _db
        .collection('requests')
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  /// 📤 USER: GET MY SENT REQUESTS
  Stream<QuerySnapshot> getRequestsForRequester(String requesterId) {
    return _db
        .collection('requests')
        .where('requesterId', isEqualTo: requesterId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  /// ✅ UPDATE STATUS
  Future<void> updateRequestStatus(String requestId, String status) async {
    await _db.collection('requests').doc(requestId).update({
      'status': status,
    });
  }
}