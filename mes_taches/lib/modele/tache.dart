/// La tâche, sa lecture depuis JSON et son retard.
library;

import 'dart:convert';

import 'echeance.dart';
import 'priorite.dart';

/// Une tâche est une valeur immuable : tous ses champs sont `final`.
/// « Modifier » une tâche, c'est en obtenir une nouvelle avec [copieAvec].
final class Tache {
  /// Construit une tâche. Un identifiant vide ou un titre sans caractère
  /// visible est une erreur de programmation ([ArgumentError]).
  Tache({
    required this.id,
    required this.titre,
    this.priorite = Priorite.normale,
    this.echeance = const SansEcheance(),
    this.note,
    this.faite = false,
  }) {
    if (id.isEmpty) {
      throw ArgumentError.value(id, 'id', "l'identifiant est vide");
    }
    if (titre.trim().isEmpty) {
      throw ArgumentError.value(titre, 'titre', 'le titre est vide');
    }
  }

  /// Identifiant non vide, unique dans l'application, qui ne change jamais.
  final String id;
  final String titre;
  final Priorite priorite;
  final Echeance echeance;

  /// Note facultative : `null` signifie « pas de note ».
  final String? note;
  final bool faite;

  /// Une nouvelle tâche de même [id], où seuls les éléments donnés diffèrent.
  ///
  /// La note est passée par une fonction pour distinguer « ne pas changer la
  /// note » (argument absent) de « retirer la note » (`note: () => null`).
  Tache copieAvec({
    String? titre,
    Priorite? priorite,
    Echeance? echeance,
    String? Function()? note,
    bool? faite,
  }) => Tache(
    id: id,
    titre: titre ?? this.titre,
    priorite: priorite ?? this.priorite,
    echeance: echeance ?? this.echeance,
    note: note == null ? this.note : note(),
    faite: faite ?? this.faite,
  );

  @override
  bool operator ==(Object other) =>
      other is Tache &&
      other.id == id &&
      other.titre == titre &&
      other.priorite == priorite &&
      other.echeance == echeance &&
      other.note == note &&
      other.faite == faite;

  @override
  int get hashCode => Object.hash(id, titre, priorite, echeance, note, faite);

  @override
  String toString() =>
      'Tache($id, $titre, ${priorite.name}, $echeance, '
      '${note == null ? 'sans note' : 'note'}, ${faite ? 'faite' : 'à faire'})';
}

/// Construit une tâche depuis un document JSON déjà décodé.
///
/// Clés obligatoires : `id` et `title` (chaînes non vides), `priority` (code
/// reconnu par [prioriteDepuisCode]), `done` (booléen). Clés facultatives :
/// `due` (date `AAAA-MM-JJ`) et `note` (chaîne), absentes ou `null` pour
/// « aucune ». Les autres clés sont ignorées. Tout écart lève une
/// [FormatException].
Tache tacheDepuisJson(Map<String, Object?> json) {
  // Le motif de map vérifie à la fois la présence des clés et leur type.
  if (json case {
    'id': String id,
    'title': String titre,
    'priority': String code,
    'done': bool faite,
  }) {
    if (id.isEmpty) throw FormatException('"id" est vide', json);
    if (titre.trim().isEmpty) throw FormatException('"title" est vide', json);
    final priorite =
        prioriteDepuisCode(code) ??
        (throw FormatException('"priority" inconnue : $code', json));
    final echeance = switch (json['due']) {
      null => const SansEcheance(),
      String texte => EcheanceDatee(_dateDepuisTexte(texte)),
      final autre => throw FormatException(
        '"due" n\'est pas une chaîne',
        autre,
      ),
    };
    final note = switch (json['note']) {
      null => null,
      String texte => texte,
      final autre => throw FormatException(
        '"note" n\'est pas une chaîne',
        autre,
      ),
    };
    return Tache(
      id: id,
      titre: titre,
      priorite: priorite,
      echeance: echeance,
      note: note,
      faite: faite,
    );
  }
  throw FormatException(
    'tâche mal formée : "id", "title", "priority" (chaînes) '
    'et "done" (booléen) sont obligatoires',
    json,
  );
}

final _formatDate = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// Lit une date `AAAA-MM-JJ` qui existe au calendrier. `DateTime.parse`
/// accepte « 2026-02-30 » (et le ramène au 2 mars) : on le refuse ici.
DateTime _dateDepuisTexte(String texte) {
  final morceaux = _formatDate.firstMatch(texte);
  if (morceaux == null) {
    throw FormatException('"due" n\'est pas une date AAAA-MM-JJ', texte);
  }
  final [annee, mois, jour] = [
    for (var i = 1; i <= 3; i++) int.parse(morceaux.group(i)!),
  ];
  final date = DateTime(annee, mois, jour);
  if (date.year != annee || date.month != mois || date.day != jour) {
    throw FormatException('"due" n\'est pas une date du calendrier', texte);
  }
  return date;
}

/// Lit un texte JSON qui contient une liste de tâches (par exemple
/// `tachesExempleJson`). Lève une [FormatException] si le texte n'est pas une
/// liste de documents de tâche valides.
List<Tache> tachesDepuisTexteJson(String texte) {
  final document = jsonDecode(texte);
  if (document is! List<Object?>) {
    throw FormatException('une liste de tâches est attendue', texte);
  }
  return [
    for (final element in document)
      if (element is Map<String, Object?>)
        tacheDepuisJson(element)
      else
        throw FormatException('une tâche doit être un objet JSON', element),
  ];
}

/// Vrai si et seulement si [tache] n'est pas faite et que son échéance est une
/// date d'un jour strictement antérieur à celui d'[aujourdhui] (l'heure ne
/// compte pas). Sans échéance ou hebdomadaire : jamais en retard.
bool estEnRetard(Tache tache, {required DateTime aujourdhui}) {
  if (tache.faite) return false;
  return switch (tache.echeance) {
    EcheanceDatee(:final jour) => jour.isBefore(
      DateTime(aujourdhui.year, aujourdhui.month, aujourdhui.day),
    ),
    SansEcheance() || EcheanceHebdomadaire() => false,
  };
}
