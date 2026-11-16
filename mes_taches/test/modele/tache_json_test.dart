import 'package:flutter_test/flutter_test.dart';
import 'package:mes_taches/donnees/exemples.dart';
import 'package:mes_taches/modele/taches.dart';

/// Un document valide, sans échéance ni note, à dériver dans chaque test.
Map<String, Object?> documentValide() => {
  'id': 't1',
  'title': 'Installer Flutter',
  'priority': 'high',
  'done': true,
};

/// Le même document, où [cle] reçoit [valeur] (ou disparaît si [retirer]).
Map<String, Object?> avec(String cle, Object? valeur, {bool retirer = false}) {
  final document = documentValide();
  if (retirer) {
    document.remove(cle);
  } else {
    document[cle] = valeur;
  }
  return document;
}

final leveFormatException = throwsA(isA<FormatException>());

void main() {
  group('tacheDepuisJson, documents valides', () {
    test('un document sans échéance ni note', () {
      final tache = tacheDepuisJson(documentValide());

      expect(tache.id, 't1');
      expect(tache.titre, 'Installer Flutter');
      expect(tache.priorite, Priorite.haute);
      expect(tache.faite, isTrue);
      expect(tache.echeance, const SansEcheance());
      expect(tache.note, isNull);
    });

    test('un document avec échéance et note', () {
      final tache = tacheDepuisJson({
        'id': 't2',
        'title': 'Payer le loyer',
        'priority': 'low',
        'done': false,
        'due': '2026-12-01',
        'note': 'virement',
      });

      expect(tache.priorite, Priorite.basse);
      expect(tache.faite, isFalse);
      expect(tache.echeance, EcheanceDatee(DateTime(2026, 12, 1)));
      expect(tache.note, 'virement');
    });

    test('"due" et "note" à null valent « aucune »', () {
      final tache = tacheDepuisJson(avec('due', null)..addAll({'note': null}));

      expect(tache.echeance, const SansEcheance());
      expect(tache.note, isNull);
    });

    test('les clés inconnues sont ignorées', () {
      final tache = tacheDepuisJson(avec('couleur', 'rouge'));

      expect(tache.id, 't1');
    });

    test('les données d\'exemple fournies se lisent toutes', () {
      final taches = tachesDepuisTexteJson(tachesExempleJson);

      expect(taches, hasLength(6));
      expect(taches.map((t) => t.id).toSet(), hasLength(6));
    });
  });

  group('tacheDepuisJson, chaque cause de FormatException', () {
    for (final cle in ['id', 'title', 'priority', 'done']) {
      test('clé obligatoire "$cle" absente', () {
        expect(
          () => tacheDepuisJson(avec(cle, null, retirer: true)),
          leveFormatException,
        );
      });
    }

    test('"id" qui n\'est pas une chaîne', () {
      expect(() => tacheDepuisJson(avec('id', 1)), leveFormatException);
    });

    test('"title" qui n\'est pas une chaîne', () {
      expect(() => tacheDepuisJson(avec('title', null)), leveFormatException);
    });

    test('"done" qui n\'est pas un booléen', () {
      expect(() => tacheDepuisJson(avec('done', 'non')), leveFormatException);
    });

    test('"priority" qui n\'est pas une chaîne', () {
      expect(() => tacheDepuisJson(avec('priority', 2)), leveFormatException);
    });

    test('"id" vide', () {
      expect(() => tacheDepuisJson(avec('id', '')), leveFormatException);
    });

    test('"title" vide ou fait d\'espaces', () {
      expect(() => tacheDepuisJson(avec('title', '')), leveFormatException);
      expect(() => tacheDepuisJson(avec('title', '   ')), leveFormatException);
    });

    test('priorité inconnue', () {
      expect(
        () => tacheDepuisJson(avec('priority', 'urgent')),
        leveFormatException,
      );
    });

    test('"due" qui n\'est pas une chaîne', () {
      expect(() => tacheDepuisJson(avec('due', 20261201)), leveFormatException);
    });

    test('"due" qui n\'est pas une date AAAA-MM-JJ lisible', () {
      for (final texte in ['demain', '01/12/2026', '2026-12-1', '']) {
        expect(
          () => tacheDepuisJson(avec('due', texte)),
          leveFormatException,
          reason: texte,
        );
      }
    });

    test('"due" qui n\'existe pas au calendrier (30 février)', () {
      expect(
        () => tacheDepuisJson(avec('due', '2026-02-30')),
        leveFormatException,
      );
    });

    test('"note" qui n\'est pas une chaîne', () {
      expect(() => tacheDepuisJson(avec('note', 42)), leveFormatException);
    });
  });

  group('tachesDepuisTexteJson', () {
    test('un texte qui n\'est pas une liste est refusé', () {
      expect(() => tachesDepuisTexteJson('{"id": "t1"}'), leveFormatException);
    });

    test('un élément qui n\'est pas un objet est refusé', () {
      expect(() => tachesDepuisTexteJson('[1, 2]'), leveFormatException);
    });
  });
}
