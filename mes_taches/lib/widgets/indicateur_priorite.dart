import 'package:material_ui/material_ui.dart';

import '../modele/taches.dart';

/// Pastille colorée qui porte le libellé d'une priorité.
class IndicateurPriorite extends StatelessWidget {
  const IndicateurPriorite({super.key, required this.priorite});

  final Priorite priorite;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final (fond, texte) = switch (priorite) {
      Priorite.haute => (couleurs.errorContainer, couleurs.onErrorContainer),
      Priorite.normale => (
        couleurs.secondaryContainer,
        couleurs.onSecondaryContainer,
      ),
      Priorite.basse => (
        couleurs.surfaceContainerHighest,
        couleurs.onSurfaceVariant,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: fond,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        priorite.libelle,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: texte),
      ),
    );
  }
}
