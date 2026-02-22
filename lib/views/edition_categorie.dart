import 'package:bibliotheca/database/DatabaseHelper.dart';
import 'package:bibliotheca/models/categorie.dart';
import 'package:flutter/material.dart';

class EditionCategorie extends StatefulWidget {
  final Categorie? categorie;

  const EditionCategorie({Key? key, this.categorie}) : super(key: key);

  @override
  State<EditionCategorie> createState() => _EditionCategorieState();
}

class _EditionCategorieState extends State<EditionCategorie> {
  final _libelleController = TextEditingController();

  @override
  void initState() {
    super.initState();

    if (widget.categorie != null) {
      _libelleController.text = widget.categorie!.libelle!;
    }
  }

  Future<void> _saveCategorie() async {
    //validation
    if (_libelleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le nom de la catégorie est obligatoire')),
      );
      return;
    }
    final categorie = Categorie(
      id: widget.categorie?.id,
      libelle: _libelleController.text,
    );

    try {
      if (categorie.id != null) {
        await DatabaseHelper.updateCategorie(categorie);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Catégorie modifiée avec succès')),
        );
      } else {
        await DatabaseHelper.insertCategorie(categorie);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Catégorie créée avec succès')),
        );
      }
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de l\'enregistrement : $e')),
      );
    }
  }

  @override
  void dispose() {
    _libelleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.categorie == null
              ? "Nouvelle catégorie"
              : "Edition de catégorie",
        ),
      ),
      body: Form(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _libelleController,
              decoration: const InputDecoration(
                labelText: "Nom de la catégorie",
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveCategorie,
              child: const Text("Enregistrer"),
            ),
          ],
        ),
      ),
    );
  }
}
