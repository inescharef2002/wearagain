import 'package:flutter/material.dart';
import 'package:wearagain/models/item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:wearagain/services/firestore_service.dart';

class ItemDetailScreen extends StatelessWidget {
  final Item item;
  const ItemDetailScreen({super.key, required this.item});

  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(backgroundColor: const Color(0xFFFF69B4)),
    body: Column(children: [
      SizedBox(height: 300, child: PageView.builder(itemCount: item.images.length, itemBuilder: (_, i) => CachedNetworkImage(imageUrl: item.images[i], fit: BoxFit.cover))),
      Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        Text(item.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        Text("${item.price} €", style: const TextStyle(fontSize: 28, color: Color(0xFFFF69B4))),
        Text("Taille: ${item.size} • Marque: ${item.brand} • Ville: ${item.city}"),
        const SizedBox(height: 20),
        ElevatedButton(onPressed: () async { await FirestoreService.addToCart(item.id); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Ajouté au panier !"))); }, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF69B4)), child: const Text("Ajouter au panier", style: TextStyle(color: Colors.white))),
      ])),
    ]),
  );
}
