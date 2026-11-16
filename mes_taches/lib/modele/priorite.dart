/// Priorité d'une tâche.
library;

/// Les trois priorités, déclarées de la moins à la plus urgente : l'ordre de
/// déclaration (`index`) sert d'ordre de comparaison.
///
/// Un enum enrichi porte ici deux données par valeur : le libellé affiché à
/// l'utilisateur et le code employé dans les documents JSON.
enum Priorite implements Comparable<Priorite> {
  basse('Basse', 'low'),
  normale('Normale', 'normal'),
  haute('Haute', 'high');

  const Priorite(this.libelle, this.code);

  /// Texte affichable : « Basse », « Normale » ou « Haute ».
  final String libelle;

  /// Code du format JSON : `low`, `normal` ou `high`.
  final String code;

  /// Négatif si cette priorité est moins urgente que [autre], nul si égale.
  @override
  int compareTo(Priorite autre) => index - autre.index;

  /// Vrai si cette priorité vaut au moins [seuil].
  bool auMoins(Priorite seuil) => compareTo(seuil) >= 0;
}

/// La priorité désignée par [code] (`low`, `normal`, `high`), ou `null` pour
/// tout autre code. La casse compte : `High` n'est pas reconnu.
Priorite? prioriteDepuisCode(String code) {
  for (final priorite in Priorite.values) {
    if (priorite.code == code) return priorite;
  }
  return null;
}
