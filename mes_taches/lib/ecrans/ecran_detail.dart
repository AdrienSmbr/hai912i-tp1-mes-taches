import 'package:material_ui/material_ui.dart';

import '../modele/taches.dart';
import '../widgets/detail_tache.dart';
import 'ecran_formulaire.dart';

/// Ce que l'écran de détail demande à la liste en se fermant (D2).
///
/// Une classe scellée : la liste traite chaque cas dans un `switch` exhaustif.
/// Un simple retour, sans action, renvoie `null`.
sealed class ActionDetail {
  const ActionDetail(this.tache);

  final Tache tache;
}

/// Remplacer, dans la liste, la tâche de même identifiant (cocher, modifier).
final class Remplacement extends ActionDetail {
  const Remplacement(super.tache);
}

/// Supprimer la tâche de la liste (G2).
final class Suppression extends ActionDetail {
  const Suppression(super.tache);
}

/// L'écran de détail d'une tâche (D1), sur un écran étroit.
///
/// Il ne possède aucune tâche : il reçoit une copie par son constructeur et
/// renvoie sa demande par `Navigator.pop`.
class EcranDetail extends StatelessWidget {
  const EcranDetail({super.key, required this.tache, required this.horloge});

  final Tache tache;
  final DateTime Function() horloge;

  Future<void> _modifier(BuildContext context) async {
    final modifiee = await Navigator.of(context).push<Tache>(
      MaterialPageRoute(
        builder: (_) => EcranFormulaire(
          identifiant: tache.id,
          initiale: tache,
          horloge: horloge,
        ),
      ),
    );
    if (modifiee == null || !context.mounted) return;
    Navigator.of(context).pop<ActionDetail>(Remplacement(modifiee));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Détail de la tâche')),
      body: DetailTache(
        tache: tache,
        aujourdhui: horloge(),
        onBasculer: () => Navigator.of(
          context,
        ).pop<ActionDetail>(Remplacement(tache.copieAvec(faite: !tache.faite))),
        onModifier: () => _modifier(context),
        onSupprimer: () =>
            Navigator.of(context).pop<ActionDetail>(Suppression(tache)),
      ),
    );
  }
}
