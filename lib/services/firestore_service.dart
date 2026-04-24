import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// 🔥 ITEMS COLLECTION
  CollectionReference get items => _db.collection('items');

  /// ➕ ADD ITEM
  Future<void> addItemFull({
    required String name,
    required String price,
    required String email,
    required String phone,
    required String address,
    required String description,
    required String category,
    String imageUrl = "",
  }) async {

    final user = _auth.currentUser;

    if (user == null) {
      throw Exception("User not logged in");
    }

    await items.add({
      'name': name,
      'price': price,
      'email': email,
      'phone': phone,
      'address': address,
      'description': description,
      'category': category,
      'imageUrl': imageUrl,

      /// 👇 IMPORTANT USER DATA
      'userId': user.uid,
      'userEmail': user.email ?? "",

      /// 👇 TIMESTAMP
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  /// 📡 GET ALL ITEMS
  Stream<QuerySnapshot> getAllItems() {
    return items
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  /// 👤 GET MY ITEMS
  Stream<QuerySnapshot> getMyItems() {
    final user = _auth.currentUser;

    if (user == null) return const Stream.empty();

    return items
        .where('userId', isEqualTo: user.uid)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  /// ❌ DELETE ITEM
  Future<void> deleteItem(String id) async {
    final user = _auth.currentUser;

    if (user == null) throw Exception("User not logged in");

    final doc = await items.doc(id).get();

    if (!doc.exists) throw Exception("Item not found");

    final data = doc.data() as Map<String, dynamic>;

    if (data['userId'] == user.uid ||
        user.email == "admin@gmail.com") {

      await items.doc(id).delete();

    } else {
      throw Exception("Not allowed to delete this item");
    }
  }

  /// 🔍 SEARCH
  Stream<QuerySnapshot> searchItems(String query) {
    return items
        .where('name', isGreaterThanOrEqualTo: query)
        .where('name', isLessThanOrEqualTo: query + '\uf8ff')
        .snapshots();
  }
}