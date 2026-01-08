import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFFFF69B4)));
        }

        // Si pas de données Firestore -> profil inexistant
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return _buildEmptyProfile(context);
        }

        final data = snapshot.data!.data()!;
        final name = data['name'] ?? user.displayName ?? 'Utilisateur';
        final city = data['city'] ?? 'Non renseignée';
        final photoUrl = data['photoUrl'];
        final annoncesCount = data['annoncesCount'] ?? 0;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              CircleAvatar(
                radius: 70,
                backgroundColor: const Color(0xFFFF69B4),
                backgroundImage: photoUrl != null ? CachedNetworkImageProvider(photoUrl) : null,
                child: photoUrl == null
                    ? const Icon(Icons.person, size: 80, color: Colors.white)
                    : null,
              ),
              const SizedBox(height: 20),
              Text(name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              Text(city, style: const TextStyle(fontSize: 18, color: Colors.grey)),
              const SizedBox(height: 30),

              // annonces publiées
              Card(
                elevation: 5,
                child: ListTile(
                  leading: const Icon(Icons.shopping_bag, color: Color(0xFFFF69B4)),
                  title: const Text("Annonces publiées", style: TextStyle(fontWeight: FontWeight.bold)),
                  trailing: Text(
                    annoncesCount.toString(),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFFF69B4)),
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Déconnexion
              ElevatedButton.icon(
                onPressed: () => FirebaseAuth.instance.signOut(),
                icon: const Icon(Icons.logout),
                label: const Text("Se déconnecter"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  minimumSize: const Size(double.infinity, 55),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyProfile(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.person_off, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          const Text("Profil non configuré", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text("Crée un compte via 'Inscription' pour avoir un profil."),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout),
            label: const Text("Se déconnecter"),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          ),
        ],
      ),
    );
  }
}
