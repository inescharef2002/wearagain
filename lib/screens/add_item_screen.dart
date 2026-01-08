import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});
  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  String title = "", brand = "", size = "", condition = "Bon état", city = "", price = "";
  final List<XFile> _images = [];

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage();
    if (picked.isNotEmpty && mounted) {
      setState(() => _images.addAll(picked.take(6 - _images.length)));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _images.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ajoute au moins 1 photo et remplis les champs")),
      );
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser!;
      final itemId = FirebaseFirestore.instance.collection('items').doc().id;

      // 1. Create Firestore item (Non-blocking / Optimistic)
      FirebaseFirestore.instance.collection('items').doc(itemId).set({
        'title': title,
        'brand': brand,
        'size': size,
        'price': double.tryParse(price.replaceAll(',', '.')) ?? 0.0,
        'city': city,
        'condition': condition,
        'images': [],
        'sellerId': user.uid,
        'sellerName': user.displayName ?? "Anonyme",
        'createdAt': FieldValue.serverTimestamp(),
        'isSold': false,
      }).catchError((e) => debugPrint("Error creating item: $e"));

      // 2. Prepare images (Read bytes BEFORE closing to avoid I/O issues)
      List<Uint8List> imageBytesList = [];
      for (var img in _images) {
         imageBytesList.add(await img.readAsBytes());
      }

      // 3. Feedback then close instantly
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Annonce publiée ! Les photos arrivent..."),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }

      // 4. Fire & Forget tasks
      FirebaseFirestore.instance.collection('users').doc(user.uid).set(
        {'annoncesCount': FieldValue.increment(1)},
        SetOptions(merge: true),
      );

      _uploadBackground(itemId, imageBytesList);

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur : $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _uploadBackground(String itemId, List<Uint8List> imageBytesList) async {
    for (int i = 0; i < imageBytesList.length; i++) {
      try {
        final bytes = imageBytesList[i];
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
        final ref = FirebaseStorage.instance.ref('items/$itemId/$fileName');

        await ref.putData(bytes);
        final url = await ref.getDownloadURL();

        await FirebaseFirestore.instance.collection('items').doc(itemId).update({
          'images': FieldValue.arrayUnion([url]),
        });
      } catch (e) {
        debugPrint("Erreur upload image $i: $e");
      }
    }
  }

  Widget _preview(XFile file) {
    return kIsWeb
        ? Image.network(file.path, fit: BoxFit.cover)
        : Image.file(File(file.path), fit: BoxFit.cover);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Poster une annonce"),
        backgroundColor: const Color(0xFFFF69B4),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GestureDetector(
              onTap: _pickImages,
              child: Container(
                height: 220,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: _images.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo, size: 60, color: Colors.grey),
                            SizedBox(height: 10),
                            Text("Jusqu'à 6 photos"),
                          ],
                        ),
                      )
                    : GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: _images.length,
                        itemBuilder: (_, i) => Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: _preview(_images[i]),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () => setState(() => _images.removeAt(i)),
                                child: const CircleAvatar(
                                  radius: 14,
                                  backgroundColor: Colors.red,
                                  child: Icon(Icons.close, size: 18, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            const Text("/6 photos", style: TextStyle(fontWeight: FontWeight.bold)),

            TextFormField(
              decoration: const InputDecoration(labelText: "Titre *"),
              onChanged: (v) => title = v,
              validator: (v) => v!.isEmpty ? "Obligatoire" : null,
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: "Marque"),
              onChanged: (v) => brand = v,
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: "Taille *"),
              onChanged: (v) => size = v,
              validator: (v) => v!.isEmpty ? "Obligatoire" : null,
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: "Prix (DT) *"),
              keyboardType: TextInputType.number,
              onChanged: (v) => price = v,
              validator: (v) => v!.isEmpty ? "Obligatoire" : null,
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: "Ville *"),
              onChanged: (v) => city = v,
              validator: (v) => v!.isEmpty ? "Obligatoire" : null,
            ),
            DropdownButtonFormField<String>(
              value: condition,
              decoration: const InputDecoration(labelText: "État"),
              items: [
                "Neuf avec étiquette",
                "Très bon état",
                "Bon état",
                "Satisfaisant"
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => condition = v!),
            ),
            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF69B4),
                padding: const EdgeInsets.all(18),
              ),
              child: const Text(
                "Publier l'annonce",
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
