import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wearagain/models/item.dart';

class FirestoreService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static Future<void> addItem(Item item) async {
    await _db.collection('items').add({
      'title': item.title,
      'price': item.price,
      'size': item.size,
      'brand': item.brand,
      'condition': item.condition,
      'city': item.city,
      'images': item.images,
      'sellerId': item.sellerId,
      'sellerName': item.sellerName,
      'createdAt': FieldValue.serverTimestamp(),
      'isSold': item.isSold,
    });
  }

  static Future<void> addToCart(String itemId) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await _db.collection('users').doc(uid).collection('cart').doc(itemId).set({
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> removeFromCart(String itemId) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await _db.collection('users').doc(uid).collection('cart').doc(itemId).delete();
  }
}
