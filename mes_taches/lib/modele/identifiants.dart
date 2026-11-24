/// Identifiants des tâches créées dans l'application (E1).
library;

/// Distribue des identifiants `tache-1`, `tache-2`... qui ne sont jamais
/// redonnés : le compteur ne fait qu'augmenter, et un identifiant déjà connu
/// (lu dans les données de départ) est sauté.
///
/// Un même générateur doit vivre aussi longtemps que la liste qu'il sert : il
/// appartient à l'état de l'écran de liste.
class GenerateurIdentifiants {
  GenerateurIdentifiants({Iterable<String> dejaPris = const []})
    : _dejaPris = Set.of(dejaPris);

  final Set<String> _dejaPris;
  var _dernier = 0;

  String suivant() {
    String candidat;
    do {
      _dernier++;
      candidat = 'tache-$_dernier';
    } while (_dejaPris.contains(candidat));
    _dejaPris.add(candidat);
    return candidat;
  }
}
