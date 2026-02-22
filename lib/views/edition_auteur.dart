import 'package:bibliotheca/database/DatabaseHelper.dart';
import 'package:flutter/material.dart';

import '../models/auteur.dart';

class EditionAuteur extends StatefulWidget {
  final Auteur? auteur;

  const EditionAuteur({Key? key, this.auteur}) : super(key: key);

  @override
  State<EditionAuteur> createState() => _EditionAuteurState();
}

class _EditionAuteurState extends State<EditionAuteur> {
  final _prenomController = TextEditingController();
  final _nomController = TextEditingController();
  final _mailController = TextEditingController();

  @override
  void initState() {
    super.initState();

    if (widget.auteur != null) {
      _prenomController.text = widget.auteur!.prenom!;
      _nomController.text = widget.auteur!.nom!;
      _mailController.text = widget.auteur!.mail ?? '';
    }
  }

  Future<void> _saveAuteur() async {
    //validation des champs requis
    if (_prenomController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le prénom est obligatoire')),
      );
      return;
    }
    if (_nomController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Le nom est obligatoire')));
      return;
    }

    final auteur = Auteur(
      id: widget.auteur?.id,
      nom: _nomController.text,
      prenom: _prenomController.text,
      mail: _mailController.text,
    );

    try {
      if (auteur.id != null) {
        await DatabaseHelper.updateAuteur(auteur);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Auteur modifié avec succès')),
        );
      } else {
        await DatabaseHelper.insertAuteur(auteur);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Auteur créé avec succès')),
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
    _prenomController.dispose();
    _nomController.dispose();
    _mailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.auteur == null ? "Nouvel auteur" : "Modifier l'auteur",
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
                child: const Icon(Icons.person),
              ),
            ),
            TextFormField(
              controller: _prenomController,
              decoration: const InputDecoration(
                labelText: "Prénom de l'auteur",
              ),
            ),
            TextFormField(
              controller: _nomController,
              decoration: const InputDecoration(labelText: "Nom de l'auteur"),
            ),
            TextFormField(
              controller: _mailController,
              decoration: const InputDecoration(
                labelText: "Adresse email de l'auteur",
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveAuteur,
              child: const Text("Enregistrer"),
            ),
          ],
        ),
      ),
    );
  }
}
