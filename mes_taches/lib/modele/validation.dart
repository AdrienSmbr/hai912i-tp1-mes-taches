/// Règles de saisie du formulaire (E2), en fonctions ordinaires : elles se
/// testent sans interface et le formulaire les branche sur ses champs.
library;

import 'echeance.dart';

const longueurMaxTitre = 60;
const longueurMaxNote = 200;

/// Nombre de caractères (points de code Unicode), pour qu'un « é » ou un
/// emoji compte pour un.
int _longueur(String texte) => texte.runes.length;

/// Message d'erreur pour le titre saisi, ou `null` s'il est valide. Les
/// espaces de début et de fin ne comptent pas (ils seront retirés).
String? validerTitre(String? saisie) {
  final titre = saisie?.trim() ?? '';
  if (titre.isEmpty) return 'Le titre est obligatoire';
  if (_longueur(titre) > longueurMaxTitre) {
    return '$longueurMaxTitre caractères au plus';
  }
  return null;
}

/// Message d'erreur pour la note saisie, ou `null` si elle est valide.
String? validerNote(String? saisie) {
  final note = saisie?.trim() ?? '';
  if (_longueur(note) > longueurMaxNote) {
    return '$longueurMaxNote caractères au plus';
  }
  return null;
}

/// Message d'erreur si [echeance] est une date antérieure à [aujourdhui].
///
/// [origine] est l'échéance de la tâche avant modification (bonus G1) : une
/// tâche déjà en retard peut être modifiée sans changer son échéance.
String? validerEcheance(
  Echeance? echeance, {
  required DateTime aujourdhui,
  Echeance? origine,
}) {
  if (echeance case EcheanceDatee(:final jour)
      when echeance != origine && estAvantLeJour(jour, aujourdhui)) {
    return "L'échéance ne peut pas être antérieure à aujourd'hui";
  }
  return null;
}

/// Le texte saisi sans espaces de début et de fin ; un texte vide donne
/// `null` (« pas de note »).
String? noteDepuisSaisie(String saisie) {
  final note = saisie.trim();
  return note.isEmpty ? null : note;
}
