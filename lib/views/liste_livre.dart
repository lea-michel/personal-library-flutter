import 'package:bibliotheca/views/edition_livre.dart';
import 'package:flutter/material.dart';

import '../database/DatabaseHelper.dart';
import '../models/livre.dart';

class ListLivrePage extends StatefulWidget {
  const ListLivrePage({Key? key}) : super(key: key);

  @override
  State<ListLivrePage> createState() => _ListLivrePageState();
}

class _ListLivrePageState extends State<ListLivrePage> {
  Future<List<Livre>> _getLivres() async {
    return await DatabaseHelper.getLivres();
  }

  @override
  void initState() {
    super.initState();
  }

  void _refreshLivreList() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text("Liste des livres")),
    floatingActionButton: FloatingActionButton(
      child: const Icon(Icons.add),
      onPressed: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EditionLivre()),
        );
        _refreshLivreList();
      },
    ),
    body: FutureBuilder<List<Livre>>(
      future: _getLivres(),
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
                  'Erreur lors du chargement des livres',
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
                const Icon(Icons.book_outlined, size: 80, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  'Aucun livre disponible',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Ajoutez votre premier livre avec le bouton +',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }
        final livres = snapshot.data!;

        return ListView.builder(
          itemCount: livres.length,
          itemBuilder: (context, index) {
            final livre = livres[index];
            return ListTile(
              leading: const Icon(Icons.book),
              title: Text(livre.libelle!),
              subtitle: Text(
                (livre.description ?? '').isEmpty
                    ? 'Aucune description disponible'
                    : livre.description ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => EditionLivre(livre: livre)),
                );
                _refreshLivreList();
              },
            );
          },
        );
      },
    ),
  );
}
