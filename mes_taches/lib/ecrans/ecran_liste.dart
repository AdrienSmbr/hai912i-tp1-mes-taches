import 'package:material_ui/material_ui.dart';

import '../donnees/exemples.dart';
import '../modele/taches.dart';

/// Écran principal : la liste des tâches et le compteur « n à faire ».
///
/// L'état (la liste des tâches) vit dans [_EcranListeState], qui survit aux
/// reconstructions et au rechargement à chaud.
class EcranListe extends StatefulWidget {
  const EcranListe({super.key});

  @override
  State<EcranListe> createState() => _EcranListeState();
}

class _EcranListeState extends State<EcranListe> {
  late List<Tache> _taches;
  var _ajoutees = 0;

  @override
  void initState() {
    super.initState();
    _taches = tachesDepuisTexteJson(tachesExempleJson);
  }

  void _ajouterExemple() {
    setState(() {
      _ajoutees++;
      _taches = [
        ..._taches,
        Tache(id: 'exemple-$_ajoutees', titre: 'Tâche d\'exemple $_ajoutees'),
      ];
    });
  }

  /// Remplace, dans l'état, la tâche de même identifiant que [nouvelle].
  void _remplacer(Tache nouvelle) {
    setState(() {
      _taches = [
        for (final tache in _taches) tache.id == nouvelle.id ? nouvelle : tache,
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final (:faites, :total) = bilan(_taches);
    return Scaffold(
      appBar: AppBar(title: const Text('Mes tâches')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('${total - faites} à faire'),
          ),
          Expanded(
            child: ListView(
              children: [
                for (final tache in _taches)
                  CheckboxListTile(
                    value: tache.faite,
                    onChanged: (_) =>
                        _remplacer(tache.copieAvec(faite: !tache.faite)),
                    title: Text(tache.titre),
                    subtitle: Text(tache.priorite.libelle),
                  ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _ajouterExemple,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
    );
  }
}
