import 'package:bibliotheca/database/DatabaseHelper.dart';
import 'package:bibliotheca/views/edition_categorie.dart';
import 'package:flutter/material.dart';

import '../models/categorie.dart';

class ListeCategorie extends StatefulWidget {
  const ListeCategorie({Key? key}) : super(key: key);

  @override
  State<ListeCategorie> createState() => _ListeCategorieState();
}

class _ListeCategorieState extends State<ListeCategorie> {
  Future<List<Categorie>> _getCategories() async {
    return await DatabaseHelper.getCategories();
  }

  @override
  void initState() {
    super.initState();
  }

  void _refreshCategorieList() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text("Liste des catégories")),
    floatingActionButton: FloatingActionButton(
      child: const Icon(Icons.add),
      onPressed: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EditionCategorie()),
        );
        _refreshCategorieList();
      },
    ),
    body: FutureBuilder(
      future: _getCategories(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 60),
                const SizedBox(height: 16),
                Text(
                  'Erreur lors du chargement des catégories',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  '${snapshot.error}',
                  style: const TextStyle(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.category, size: 80, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  'Aucune catégorie disponible',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Ajoutez votre première catégorie avec le bouton +',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        final categories = snapshot.data!;
        return ListView.builder(
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final categorie = categories[index];
            return ListTile(
              leading: const Icon(Icons.category),
              title: Text(categorie.libelle!),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EditionCategorie(categorie: categorie),
                  ),
                );
                _refreshCategorieList();
              },
            );
          },
        );
      },
    ),
  );
}
