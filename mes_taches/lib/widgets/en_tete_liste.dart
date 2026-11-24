import 'package:material_ui/material_ui.dart';

import '../modele/filtre.dart';

/// En-tête fixe de la liste : le compteur « n à faire » et le sélecteur de
/// filtre (C1). Sans état : il affiche ce qu'on lui donne et signale le choix
/// d'un filtre par [onFiltre].
class EnTeteListe extends StatelessWidget {
  const EnTeteListe({
    super.key,
    required this.nombreAFaire,
    required this.filtre,
    required this.onFiltre,
  });

  final int nombreAFaire;
  final Filtre filtre;
  final ValueChanged<Filtre> onFiltre;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '$nombreAFaire à faire',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          SegmentedButton<Filtre>(
            showSelectedIcon: false,
            segments: [
              for (final f in Filtre.values)
                ButtonSegment(value: f, label: Text(f.libelle)),
            ],
            selected: {filtre},
            onSelectionChanged: (choix) => onFiltre(choix.single),
          ),
        ],
      ),
    );
  }
}
