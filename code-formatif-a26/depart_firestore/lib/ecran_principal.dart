import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class EcranPrincipal extends StatefulWidget {
  const EcranPrincipal({super.key});

  @override
  State<EcranPrincipal> createState() => _EcranPrincipalState();
}

class _EcranPrincipalState extends State<EcranPrincipal> {
  final nombreController = TextEditingController();

  String _message = 'Aucun test effectué.';

  final ImagePicker _picker = ImagePicker();
  XFile? _selectedImage;
  String? _imageUrl; // URL de l'image stockée sur le serveur

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);

    if (image == null) return;

    final ref = FirebaseStorage.instance.ref('lawani-farhane');

    await ref.putFile(File(image.path));

    final url = await ref.getDownloadURL();

    if (!mounted) return;

    setState(() {
      _imageUrl = url;
    });
  }

  // Les deux méthodes suivantes servent seulement à vérifier que les
  // émulateurs répondent. À remplacer par ce qui est demandé dans l'énoncé.

  Future<void> _testerFirestore() async {
    await _tester('Firestore', () async {
      final doc = await FirebaseFirestore.instance.collection('trash').add({
        'heure': DateTime.now().toIso8601String(),
      });
      return 'document ${doc.path}';
    });
  }

  Future<void> _testerStorage() async {
    await _tester('Storage', () async {
      final nom = DateTime.now().millisecondsSinceEpoch;
      final ref = FirebaseStorage.instance.ref('trash/$nom.txt');
      await ref.putString('Bonjour Storage');
      return 'fichier ${ref.fullPath}';
    });
  }

  Future<void> _tester(String service, Future<String> Function() test) async {
    _afficher('$service : en cours...');
    try {
      // Sans émulateur, Firebase réessaie en silence : on limite l'attente.
      final resultat = await test().timeout(const Duration(seconds: 10));
      _afficher('$service OK : $resultat');
    } catch (e) {
      _afficher('$service ERREUR (les émulateurs sont-ils démarrés ?) : $e');
    }
  }

  void _afficher(String message) {
    if (!mounted) return;
    setState(() {
      _message = message;
    });
  }

  Future<void> _ajouter() async {
    final nombre = int.tryParse(nombreController.text);

    if (nombre == null) return;

    await FirebaseFirestore.instance.collection('nombres').add({
      'valeur': nombre,
    });

    nombreController.clear();
  }

  @override
  void dispose() {
    nombreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _imageUrl != null
                ? Image.network(_imageUrl!)
                : const Text('Aucune image'),
          ),
        ),
      ),
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Examen final'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Container(height: 200, color: Colors.red),
                  ),
                  Expanded(
                    flex: 2,
                    child: Container(height: 200, color: Colors.orange),
                  ),
                  Expanded(
                    flex: 1,
                    child: Container(height: 200, color: Colors.yellow),
                  ),
                  Expanded(
                    flex: 1,
                    child: Container(height: 200, color: Colors.pink),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: nombreController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Nombre entier',
                border: OutlineInputBorder(),
              ),
            ),

            Spacer(),

            ElevatedButton(onPressed: _ajouter, child: const Text('Ajouter')),

            const SizedBox(height: 16),

            Expanded(
              flex: 2,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: Container(color: Colors.blue)),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: ElevatedButton(
                              onPressed: () {},
                              child: const Text('Bouton'),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _pickImage,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}


//flutter pub add image_picker

