/// Filtre de la liste des tâches (C1).
library;

import 'tache.dart';

/// Les trois choix du sélecteur. Filtrer ne modifie jamais de tâche : c'est
/// une simple condition évaluée à l'affichage.
enum Filtre {
  toutes('Toutes', 'Aucune tâche'),
  aFaire('À faire', 'Aucune tâche à faire'),
  faites('Faites', 'Aucune tâche faite');

  const Filtre(this.libelle, this.messageListeVide);

  final String libelle;

  /// Message affiché quand le filtre ne retient aucune tâche.
  final String messageListeVide;

  /// Vrai si [tache] est retenue par ce filtre.
  bool retient(Tache tache) => switch (this) {
    Filtre.toutes => true,
    Filtre.aFaire => !tache.faite,
    Filtre.faites => tache.faite,
  };
}
