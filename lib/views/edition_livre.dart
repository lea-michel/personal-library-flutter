import 'package:bibliotheca/models/auteur.dart';
import 'package:bibliotheca/models/livre.dart';
import 'package:flutter/material.dart';

import '../database/DatabaseHelper.dart';
import '../models/categorie.dart';

class EditionLivre extends StatefulWidget {
  final Livre? livre;

  const EditionLivre({Key? key, this.livre}) : super(key: key);

  @override
  State<EditionLivre> createState() => _EditionLivreState();
}

class _EditionLivreState extends State<EditionLivre> {
  final _libelleController = TextEditingController();
  final _descriptionController = TextEditingController();

  Categorie? _selectedCategorie;
  Auteur? _selectedAuteur;

  List<Categorie> _categories = [];
  List<Auteur> _auteurs = [];

  bool _isloading = true;

  @override
  void initState() {
    super.initState();
    _loadData();

    if (widget.livre != null) {
      _libelleController.text = widget.livre!.libelle ?? '';
      _descriptionController.text = widget.livre!.description ?? '';
    }
  }

  Future<void> _loadData() async {
    final categories = await DatabaseHelper.getCategories();
    final auteurs = await DatabaseHelper.getAuteurs();

    Categorie? selectedCategorie;
    Auteur? selectedAuteur;

    if (widget.livre != null) {
      selectedCategorie = null;
      for (var categorie in categories) {
        if (categorie.id == widget.livre!.categorieId) {
          selectedCategorie = categorie;
          break;
        }
      }

      selectedAuteur = null;
      for (var auteur in auteurs) {
        if (auteur.id == widget.livre!.auteurId) {
          selectedAuteur = auteur;
          break;
        }
      }
    }

    setState(() {
      _categories = categories;
      _auteurs = auteurs;
      _selectedCategorie = selectedCategorie;
      _selectedAuteur = selectedAuteur;
      _isloading = false;
    });
  }

  Future<void> _saveLivre() async {
    //validation des champs requis
    if (_libelleController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Le titre est obligatoire')));
      return;
    }

    if (_selectedCategorie == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner une catégorie')),
      );
      return;
    }

    if (_selectedAuteur == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner un auteur')),
      );
      return;
    }

    //créer l'objet livre avec les données du formulaire
    final livre = Livre(
      id: widget.livre?.id,
      libelle: _libelleController.text,
      description: _descriptionController.text,
      categorieId: _selectedCategorie!.id,
      auteurId: _selectedAuteur!.id,
    );

    try {
      if (livre.id != null) {
        await DatabaseHelper.updateLivre(livre);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Livre modifié avec succès')),
        );
      } else {
        await DatabaseHelper.insertLivre(livre);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Livre créé avec succès')));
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
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isloading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.livre == null ? "Nouveau livre" : "Modifier le livre",
        ),
      ),
      body: Form(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            MaterialButton(
              onPressed: () {},
              child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  child: const Icon(Icons.book),
              ),
            ),
            TextFormField(
              controller: _libelleController,
              decoration: const InputDecoration(labelText: "Titre du livre"),
            ),
            DropdownButtonFormField<Categorie>(
              initialValue: _selectedCategorie,
              hint: const Text('Sélectionner une catégorie'),
              items: _categories.map((categorie) {
                return DropdownMenuItem(
                  value: categorie,
                  child: Text(categorie.libelle ?? 'Sans nom'),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategorie = value;
                });
              },
              decoration: const InputDecoration(labelText: "Catégorie"),
            ),
            DropdownButtonFormField<Auteur>(
              initialValue: _selectedAuteur,
              hint: const Text('Sélectionner un auteur'),
              items: _auteurs.map((auteur) {
                return DropdownMenuItem(
                  value: auteur,
                  child: Text('${auteur.nom} ${auteur.prenom}'),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedAuteur = value;
                });
              },
              decoration: const InputDecoration(labelText: "Auteur"),
            ),
            TextFormField(
              controller: _descriptionController,
              maxLines: 10,
              decoration: const InputDecoration(
                labelText: "Description du livre",
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveLivre,
              child: const Text("Enregistrer"),
            ),
          ],
        ),
      ),
    );
  }
}
