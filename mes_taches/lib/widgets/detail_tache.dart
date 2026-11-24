import 'package:material_ui/material_ui.dart';

import '../modele/taches.dart';
import 'indicateur_priorite.dart';

/// Tout le contenu d'une tâche et ses actions (D1, D2, G1, G2).
///
/// Sans état, il sert à deux endroits : dans l'écran de détail (écran étroit)
/// et dans le panneau de droite (écran large, G4). Ce sont ses appelants qui
/// décident de ce que fait chaque action.
class DetailTache extends StatelessWidget {
  const DetailTache({
    super.key,
    required this.tache,
    required this.aujourdhui,
    required this.onBasculer,
    required this.onModifier,
    required this.onSupprimer,
  });

  final Tache tache;
  final DateTime aujourdhui;
  final VoidCallback onBasculer;
  final VoidCallback onModifier;
  final VoidCallback onSupprimer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enRetard = estEnRetard(tache, aujourdhui: aujourdhui);
    final note = tache.note?.trim();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Le titre complet, sur autant de lignes qu'il faut (C3).
        Text(tache.titre, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 16),
        _Ligne(
          libelle: 'Priorité',
          child: Align(
            alignment: Alignment.centerLeft,
            child: IndicateurPriorite(priorite: tache.priorite),
          ),
        ),
        _Ligne(
          libelle: 'Échéance',
          child: Text(
            enRetard
                ? '${libelleEcheance(tache.echeance)} (en retard)'
                : libelleEcheance(tache.echeance),
            style: enRetard
                ? TextStyle(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.bold,
                  )
                : null,
          ),
        ),
        _Ligne(
          libelle: 'Note',
          child: note == null || note.isEmpty
              ? const Text(
                  'Aucune note',
                  style: TextStyle(fontStyle: FontStyle.italic),
                )
              : Text(note),
        ),
        _Ligne(libelle: 'État', child: Text(tache.faite ? 'Faite' : 'À faire')),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onBasculer,
          icon: Icon(tache.faite ? Icons.undo : Icons.check),
          label: Text(tache.faite ? 'Marquer à faire' : 'Marquer comme faite'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onModifier,
          icon: const Icon(Icons.edit),
          label: const Text('Modifier'),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: onSupprimer,
          style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Supprimer'),
        ),
      ],
    );
  }
}

/// Une ligne « libellé : valeur » du détail.
class _Ligne extends StatelessWidget {
  const _Ligne({required this.libelle, required this.child});

  final String libelle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(libelle, style: Theme.of(context).textTheme.labelLarge),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}
