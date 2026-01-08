import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wearagain/models/item.dart';
import 'package:wearagain/screens/item_detail_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String? selectedSize, selectedBrand, selectedCity;
  double maxPrice = 1000;

  final List<String> sizes = ["XS", "S", "M", "L", "XL", "XXL", "34", "36", "38", "40", "42", "Unique"];
  final List<String> brands = ["Zara", "H&M", "Pull&Bear", "Bershka", "Stradivarius", "Nike", "Adidas", "Shein", "LC Waikiki", "Defacto", "Mango", "Oysho"];
  final List<String> tunisianCities = [
    "Tunis", "Ariana", "Ben Arous", "Manouba", "Nabeul", "Hammamet", "Sousse", "Monastir", "Mahdia", "Sfax",
    "Gabès", "Medenine", "Djerba", "Zarzis", "Gafsa", "Tozeur", "Kebili", "Kairouan", "Kasserine", "Sidi Bouzid",
    "Bizerte", "Béja", "Jendouba", "Kef"
  ];

  @override void dispose() { _controller.dispose(); super.dispose(); }

  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Recherche", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFFFF69B4),
      ),
      body: Column(children: [
        // Barre de recherche
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: "Rechercher une annonce...",
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),

        // Prix max en DT
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            const Icon(Icons.monetization_on, color: Color(0xFFFF69B4)),
            const SizedBox(width: 8),
            Text("Prix max : ${maxPrice.toInt()} DT", style: const TextStyle(fontWeight: FontWeight.bold)),
            Expanded(
              child: Slider(
                value: maxPrice,
                min: 0,
                max: 2000,
                divisions: 100,
                activeColor: const Color(0xFFFF69B4),
                onChanged: (v) => setState(() => maxPrice = v),
              ),
            ),
          ]),
        ),

        // Filtres déroulants
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(children: [
            Expanded(child: _dropdown("Taille", sizes, selectedSize, (v) => setState(() => selectedSize = v))),
            const SizedBox(width: 8),
            Expanded(child: _dropdown("Marque", brands, selectedBrand, (v) => setState(() => selectedBrand = v))),
            const SizedBox(width: 8),
            Expanded(child: _dropdown("Ville", tunisianCities, selectedCity, (v) => setState(() => selectedCity = v))),
          ]),
        ),

        // Résultats
        Expanded(child: _results()),
      ]),
    );
  }

  Widget _dropdown(String hint, List<String> items, String? value, Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      hint: Text(hint),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
    );
  }

  Widget _results() {
    final query = _controller.text.toLowerCase();

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection("items").where("isSold", isEqualTo: false).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFFFF69B4)));
        }

        final items = snapshot.data!.docs
            .map((doc) => Item.fromMap(doc.id, doc.data() as Map<String, dynamic>))
            .where((item) =>
                (query.isEmpty || item.title.toLowerCase().contains(query) || item.brand.toLowerCase().contains(query)) &&
                (selectedSize == null || item.size == selectedSize) &&
                (selectedBrand == null || item.brand == selectedBrand) &&
                (selectedCity == null || item.city == selectedCity) &&
                item.price <= maxPrice)
            .toList();

        if (items.isEmpty) {
          return const Center(child: Text("Aucun résultat trouvé", style: TextStyle(fontSize: 18, color: Colors.grey)));
        }

        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.75,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: items.length,
          itemBuilder: (context, i) {
            final item = items[i];
            return GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item))),
              child: Card(
                elevation: 6,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                      child: CachedNetworkImage(imageUrl: item.images[0], fit: BoxFit.cover, width: double.infinity),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Text("${item.price.toInt()} DT • ${item.size} • ${item.city}", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ]),
                  ),
                ]),
              ),
            );
          },
        );
      },
    );
  }
}
