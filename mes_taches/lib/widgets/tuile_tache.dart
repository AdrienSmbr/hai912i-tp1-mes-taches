import 'package:material_ui/material_ui.dart';

import '../modele/taches.dart';
import 'indicateur_priorite.dart';

/// Affichage d'une tâche dans la liste (C2).
///
/// Sans état : l'information descend par le constructeur (la tâche, la date du
/// jour), les événements remontent par [onBasculer] et [onOuvrir]. La tuile
/// n'appelle jamais setState.
class TuileTache extends StatelessWidget {
  const TuileTache({
    super.key,
    required this.tache,
    required this.aujourdhui,
    required this.onBasculer,
    required this.onOuvrir,
    this.selectionnee = false,
  });

  final Tache tache;

  /// La date du jour, fournie par l'écran : la tuile ne lit pas l'horloge,
  /// ce qui permet de la tester avec une date fixe.
  final DateTime aujourdhui;
  final VoidCallback onBasculer;
  final VoidCallback onOuvrir;

  /// Vrai si la tâche est affichée dans le panneau de détail (G4).
  final bool selectionnee;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final enRetard = estEnRetard(tache, aujourdhui: aujourdhui);
    return ListTile(
      selected: selectionnee,
      leading: Checkbox(
        value: tache.faite,
        onChanged: (_) => onBasculer(),
        semanticLabel: tache.faite
            ? 'Marquer « ${tache.titre} » à faire'
            : 'Marquer « ${tache.titre} » comme faite',
      ),
      title: Text(
        tache.titre,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          decoration: tache.faite ? TextDecoration.lineThrough : null,
          color: tache.faite ? couleurs.onSurfaceVariant : null,
        ),
      ),
      subtitle: Row(
        children: [
          if (enRetard) ...[
            Icon(Icons.warning_amber_rounded, size: 16, color: couleurs.error),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              enRetard
                  ? 'En retard · ${libelleEcheance(tache.echeance)}'
                  : libelleEcheance(tache.echeance),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: enRetard
                  ? TextStyle(
                      color: couleurs.error,
                      fontWeight: FontWeight.bold,
                    )
                  : null,
            ),
          ),
        ],
      ),
      trailing: IndicateurPriorite(priorite: tache.priorite),
      onTap: onOuvrir,
    );
  }
}
