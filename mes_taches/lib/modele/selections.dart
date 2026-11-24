/// Calculs sur des collections de tâches.
library;

import 'priorite.dart';
import 'tache.dart';

/// Nombre de tâches faites et nombre total. Une collection vide donne
/// `(faites: 0, total: 0)`.
({int faites, int total}) bilan(Iterable<Tache> taches) {
  var faites = 0;
  var total = 0;
  for (final tache in taches) {
    total++;
    if (tache.faite) faites++;
  }
  return (faites: faites, total: total);
}

/// Compare deux titres sans tenir compte de la casse, puis avec, pour un ordre
/// total. Sert aux tris d'affichage (G3) ; `aFaire` garde l'ordre naturel des
/// chaînes (`String.compareTo`), le plus littéral pour « par titre ».
int comparerTitres(String a, String b) {
  final sansCasse = a.toLowerCase().compareTo(b.toLowerCase());
  return sansCasse != 0 ? sansCasse : a.compareTo(b);
}

/// Une nouvelle liste : les tâches non faites de priorité au moins [auMoins],
/// de la plus urgente à la moins urgente, puis par titre. La collection reçue
/// n'est jamais modifiée.
List<Tache> aFaire(
  Iterable<Tache> taches, {
  Priorite auMoins = Priorite.basse,
}) {
  final resultat = [
    for (final tache in taches)
      if (!tache.faite && tache.priorite.auMoins(auMoins)) tache,
  ];
  resultat.sort((a, b) {
    final parPriorite = b.priorite.compareTo(a.priorite);
    return parPriorite != 0 ? parPriorite : a.titre.compareTo(b.titre);
  });
  return resultat;
}
