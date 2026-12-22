import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';

class EcranPrincipal extends StatefulWidget {
  const EcranPrincipal({super.key});

  @override
  State<EcranPrincipal> createState() => _EcranPrincipalState();
}

class _EcranPrincipalState extends State<EcranPrincipal> {
  String _resultat = 'Aucun résultat';

  Future<void> _calculerDouble() async {
    try {
      final fonction = FirebaseFunctions.instance.httpsCallable('doubler');

      final reponse = await fonction.call({'nombre': 1234567});

      if (!mounted) return;

      setState(() {
        _resultat = reponse.data['resultat'].toString();
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _resultat = 'Erreur : $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Cloud Functions'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: _calculerDouble,
              child: const Text('Calculer'),
            ),

            const SizedBox(height: 16),

            Text(
              _resultat,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24),
            ),
          ],
        ),
      ),
    );
  }
}
