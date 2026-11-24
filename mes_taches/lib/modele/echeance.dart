/// Échéance d'une tâche : aucune, une date, ou un jour de la semaine.
library;

/// Noms des jours, du lundi (`DateTime.monday`, 1) au dimanche (7).
const nomsDesJours = [
  'lundi',
  'mardi',
  'mercredi',
  'jeudi',
  'vendredi',
  'samedi',
  'dimanche',
];

/// Nom en minuscules du jour [jour] (1 pour lundi, 7 pour dimanche).
String nomDuJour(int jour) => nomsDesJours[jour - 1];

/// Vrai si le jour calendaire de [date] est strictement antérieur à celui de
/// [aujourdhui] ; l'heure ne compte pas.
bool estAvantLeJour(DateTime date, DateTime aujourdhui) => DateTime(
  date.year,
  date.month,
  date.day,
).isBefore(DateTime(aujourdhui.year, aujourdhui.month, aujourdhui.day));

/// Une hiérarchie scellée : le compilateur connaît ses trois sous-classes et
/// vérifie que chaque `switch` sur une échéance les traite toutes.
sealed class Echeance {
  const Echeance();
}

/// Pas d'échéance (valeur par défaut d'une tâche).
final class SansEcheance extends Echeance {
  const SansEcheance();

  @override
  bool operator ==(Object other) => other is SansEcheance;

  @override
  int get hashCode => (SansEcheance).hashCode;

  @override
  String toString() => 'SansEcheance()';
}

/// Une date dont seuls le jour, le mois et l'année comptent.
final class EcheanceDatee extends Echeance {
  /// L'heure de [date] est oubliée : [jour] vaut minuit (heure locale) du même
  /// jour calendaire.
  EcheanceDatee(DateTime date)
    : jour = DateTime(date.year, date.month, date.day);

  final DateTime jour;

  @override
  bool operator ==(Object other) =>
      other is EcheanceDatee && other.jour == jour;

  @override
  int get hashCode => jour.hashCode;

  @override
  String toString() => 'EcheanceDatee(${jour.year}-${jour.month}-${jour.day})';
}

/// Chaque semaine, le même jour.
final class EcheanceHebdomadaire extends Echeance {
  /// [jour] va de 1 (lundi, `DateTime.monday`) à 7 (dimanche). Toute autre
  /// valeur est une erreur de programmation : [RangeError] à la construction.
  EcheanceHebdomadaire(this.jour) {
    RangeError.checkValueInInterval(
      jour,
      DateTime.monday,
      DateTime.sunday,
      'jour',
    );
  }

  final int jour;

  @override
  bool operator ==(Object other) =>
      other is EcheanceHebdomadaire && other.jour == jour;

  @override
  int get hashCode => Object.hash(EcheanceHebdomadaire, jour);

  @override
  String toString() => 'EcheanceHebdomadaire(${nomDuJour(jour)})';
}

/// Texte d'une échéance : « sans échéance », « pour le 1/12 »,
/// « chaque samedi ».
///
/// Pas de cas par défaut : ajouter une sous-classe à [Echeance] sans compléter
/// ce `switch` est une erreur de compilation.
String libelleEcheance(Echeance echeance) => switch (echeance) {
  SansEcheance() => 'sans échéance',
  EcheanceDatee(:final jour) => 'pour le ${jour.day}/${jour.month}',
  EcheanceHebdomadaire(:final jour) => 'chaque ${nomDuJour(jour)}',
};
