/// Tri et regroupement de la liste (bonus G3).
library;

import 'echeance.dart';
import 'selections.dart';
import 'tache.dart';

/// Ordres d'affichage proposés par le menu de la barre d'application.
enum Tri {
  creation('Ordre de création'),
  priorite('Par priorité'),
  echeance('Par échéance'),
  titre('Par titre');

  const Tri(this.libelle);

  final String libelle;
}

/// Groupes du tri par échéance, dans leur ordre d'affichage.
enum GroupeEcheance {
  enRetard('En retard'),
  datees('Datées'),
  hebdomadaires('Hebdomadaires'),
  sansEcheance('Sans échéance');

  const GroupeEcheance(this.libelle);

  final String libelle;
}

/// Une section de la liste : un en-tête facultatif et ses tâches.
typedef Section = ({GroupeEcheance? groupe, List<Tache> taches});

/// Le groupe d'une tâche pour le tri par échéance.
GroupeEcheance groupeDe(Tache tache, {required DateTime aujourdhui}) {
  if (estEnRetard(tache, aujourdhui: aujourdhui)) {
    return GroupeEcheance.enRetard;
  }
  return switch (tache.echeance) {
    EcheanceDatee() => GroupeEcheance.datees,
    EcheanceHebdomadaire() => GroupeEcheance.hebdomadaires,
    SansEcheance() => GroupeEcheance.sansEcheance,
  };
}

/// Clé de tri à l'intérieur d'un groupe : la date, ou le jour de la semaine.
int _rangEcheance(Echeance echeance) => switch (echeance) {
  EcheanceDatee(:final jour) => jour.millisecondsSinceEpoch,
  EcheanceHebdomadaire(:final jour) => jour,
  SansEcheance() => 0,
};

int _parEcheance(Tache a, Tache b) {
  final rang = _rangEcheance(a.echeance).compareTo(_rangEcheance(b.echeance));
  return rang != 0 ? rang : comparerTitres(a.titre, b.titre);
}

/// Organise [taches] pour l'affichage selon [tri], sans les modifier.
///
/// Le tri par échéance produit une section par groupe non vide, dans l'ordre
/// de [GroupeEcheance] ; les autres tris produisent une seule section sans
/// en-tête.
List<Section> organiser(
  Iterable<Tache> taches,
  Tri tri, {
  required DateTime aujourdhui,
}) {
  final liste = List.of(taches);
  switch (tri) {
    case Tri.creation:
      break;
    case Tri.priorite:
      liste.sort((a, b) {
        final p = b.priorite.compareTo(a.priorite);
        return p != 0 ? p : comparerTitres(a.titre, b.titre);
      });
    case Tri.titre:
      liste.sort((a, b) => comparerTitres(a.titre, b.titre));
    case Tri.echeance:
      final sections = <Section>[];
      for (final groupe in GroupeEcheance.values) {
        final membres = [
          for (final tache in liste)
            if (groupeDe(tache, aujourdhui: aujourdhui) == groupe) tache,
        ]..sort(_parEcheance);
        if (membres.isNotEmpty) {
          sections.add((groupe: groupe, taches: membres));
        }
      }
      return sections;
  }
  return [(groupe: null, taches: liste)];
}
