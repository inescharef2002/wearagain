import 'package:flutter/material.dart';
import 'package:wearagain/services/firestore_service.dart';

class CartProvider with ChangeNotifier {
  Future<void> toggleCart(String itemId) async {
    // On simplifie pour la vitesse
    notifyListeners();
  }
}
