import 'package:bibliotheca/database/DatabaseHelper.dart';
import 'package:bibliotheca/views/edition_auteur.dart';
import 'package:flutter/material.dart';

import '../models/auteur.dart';

class ListeAuteur extends StatefulWidget {
  const ListeAuteur({Key? key}) : super(key: key);

  @override
  State<ListeAuteur> createState() => _ListeAuteurState();
}

class _ListeAuteurState extends State<ListeAuteur> {
  Future<List<Auteur>> _getAuteurs() async {
    return await DatabaseHelper.getAuteurs();
  }

  @override
  void initState() {
    super.initState();
  }

  void _refreshAuteursList() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text("Liste des auteurs")),
    floatingActionButton: FloatingActionButton(
      child: const Icon(Icons.add),
      onPressed: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EditionAuteur()),
        );
        _refreshAuteursList();
      },
    ),
    body: FutureBuilder<List<Auteur>>(
      future: _getAuteurs(),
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
                  'Erreur lors du chargement des auteurs',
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
                const Icon(Icons.person, size: 80, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  'Aucun auteur disponible',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Ajoutez votre premier auteur avec le bouton +',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }
        final auteurs = snapshot.data!;

        return ListView.builder(
          itemCount: auteurs.length,
          itemBuilder: (context, index) {
            final auteur = auteurs[index];
            return ListTile(
              leading: const Icon(Icons.person),
              title: Text(('${auteur.prenom} ${auteur.nom}')),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EditionAuteur(auteur: auteur),
                  ),
                );
                _refreshAuteursList();
              },
            );
          },
        );
      },
    ),
  );
}
