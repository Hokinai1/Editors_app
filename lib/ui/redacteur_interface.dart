import 'package:flutter/material.dart';
import 'package:redacteurs_app/database/database_manager.dart';
import 'package:redacteurs_app/modele/redacteur.dart';

class RedacteurInterface extends StatefulWidget {
  const RedacteurInterface({super.key});

  @override
  State<RedacteurInterface> createState() => _RedacteurInterfaceState();
}

class _RedacteurInterfaceState extends State<RedacteurInterface> {
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  List<Redacteur> _redacteurs = [];

    @override
  void initState() {
    super.initState();
    _loadRedacteurs();
   
  }

   void _loadRedacteurs() async {
    final data = await DatabaseManager.instance.getAllRedacteurs();
    setState(() {
      _redacteurs = data;
    });
  }





    void _ajouterRedacteur() async {
    if (_nomController.text.isEmpty || _prenomController.text.isEmpty || _emailController.text.isEmpty) return;

    final newRedacteur = Redacteur(
      nom: _nomController.text,
      prenom: _prenomController.text,
      email: _emailController.text,
    );

    await DatabaseManager.instance.insertRedacteur(newRedacteur);
    _clearForm();
    _loadRedacteurs();
  }


  // Modifier un redacteur

  void _modifierRedacteur(Redacteur redacteur) {
    _nomController.text = redacteur.nom;
    _prenomController.text = redacteur.prenom;
    _emailController.text = redacteur.email;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Modifier un rédacteur"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _nomController, decoration: InputDecoration(labelText: 'Nom')),
            TextField(controller: _prenomController, decoration: InputDecoration(labelText: 'Prénom')),
            TextField(controller: _emailController, decoration: InputDecoration(labelText: 'Email')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final updated = Redacteur(
                id: redacteur.id,
                nom: _nomController.text,
                prenom: _prenomController.text,
                email: _emailController.text,
              );
              await DatabaseManager.instance.updateRedacteur(updated);
              // ignore: use_build_context_synchronously
              Navigator.of(context).pop();
              _clearForm();
              _loadRedacteurs();
            },
            child: Text("Enregistrer"),
          ),
        ],
      ),
    );
  }

  void _supprimerRedacteur(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Confirmer la suppression"),
        content: Text("Voulez-vous vraiment supprimer ce rédacteur ?"),
        actions: [
          TextButton(
            onPressed: () async {
              await DatabaseManager.instance.deleteRedacteur(id);
              // ignore: use_build_context_synchronously
              Navigator.of(context).pop();
              _loadRedacteurs();
            },
            child: Text("Oui"),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text("Non"),
          ),
        ],
      ),
    );
  }

  void _clearForm() {
    _nomController.clear();
    _prenomController.clear();
    _emailController.clear();
  }






  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {},
          color: Colors.white,
        ),
        title: Text('Gestion des Rédacteurs', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: const Color.fromRGBO(234, 30, 99, 1),

        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
            color: Colors.white,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(controller: _nomController, decoration: InputDecoration(labelText: 'Nom')),
            TextField(controller: _prenomController, decoration: InputDecoration(labelText: 'Prénom')),
            TextField(controller: _emailController, decoration: InputDecoration(labelText: 'Email')),
            SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _ajouterRedacteur,
              style:ElevatedButton.styleFrom(
                backgroundColor:const Color.fromRGBO(234, 30, 99, 1),
                foregroundColor:Colors.white,
              ),
              icon: Icon(Icons.add),
              label: Text("Ajouter un Rédacteur"),
            ),
            SizedBox(height: 20),
       
            Expanded(
              child: ListView.builder(
                itemCount: _redacteurs.length,
                itemBuilder: (context, index) {
                  final redacteur = _redacteurs[index];
                  return Card(
                    child: ListTile(
                      title: Text('${redacteur.nom} ${redacteur.prenom}'),
                      subtitle: Text(redacteur.email),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(icon: Icon(Icons.edit), color: const Color.fromARGB(255, 4, 136, 54), onPressed: () => _modifierRedacteur(redacteur)),
                          IconButton(icon: Icon(Icons.delete),color: const Color.fromRGBO(234, 30, 99, 1), onPressed: () => _supprimerRedacteur(redacteur.id!)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

