import 'package:flutter_test/flutter_test.dart';
import 'package:mes_taches/modele/taches.dart';

/// Le jour J du tableau du sujet.
final jourJ = DateTime(2026, 11, 16);

Tache tacheAvec(Echeance echeance, {bool faite = false}) =>
    Tache(id: 'x', titre: 'Tâche', echeance: echeance, faite: faite);

void main() {
  group('libelleEcheance', () {
    test('sans échéance', () {
      expect(libelleEcheance(const SansEcheance()), 'sans échéance');
    });

    test('une date : jour/mois sans zéro initial', () {
      expect(
        libelleEcheance(EcheanceDatee(DateTime(2026, 12, 1))),
        'pour le 1/12',
      );
      expect(
        libelleEcheance(EcheanceDatee(DateTime(2027, 1, 5))),
        'pour le 5/1',
      );
    });

    test('hebdomadaire : le jour en minuscules', () {
      expect(
        libelleEcheance(EcheanceHebdomadaire(DateTime.saturday)),
        'chaque samedi',
      );
      expect(
        libelleEcheance(EcheanceHebdomadaire(DateTime.monday)),
        'chaque lundi',
      );
    });
  });

  group('construction des échéances', () {
    test('une échéance datée oublie l\'heure', () {
      expect(
        EcheanceDatee(DateTime(2026, 12, 1, 23, 59)),
        EcheanceDatee(DateTime(2026, 12, 1)),
      );
    });

    test('un jour hors de 1..7 est refusé à la construction', () {
      // La RangeError doit venir du contrôle du paramètre « jour », pas d'un
      // accès hors limites ailleurs (nomsDesJours[-1], par exemple).
      final refusDuJour = throwsA(
        isA<RangeError>().having((e) => e.name, 'name', 'jour'),
      );
      expect(() => EcheanceHebdomadaire(0), refusDuJour);
      expect(() => EcheanceHebdomadaire(8), refusDuJour);
      expect(EcheanceHebdomadaire(7).jour, DateTime.sunday);
    });
  });

  group('estEnRetard', () {
    final aJ15h = DateTime(2026, 11, 16, 15);

    test('la veille, non faite : en retard', () {
      final tache = tacheAvec(EcheanceDatee(DateTime(2026, 11, 15)));

      expect(estEnRetard(tache, aujourdhui: aJ15h), isTrue);
    });

    test('la veille, faite : pas en retard', () {
      final tache = tacheAvec(
        EcheanceDatee(DateTime(2026, 11, 15)),
        faite: true,
      );

      expect(estEnRetard(tache, aujourdhui: aJ15h), isFalse);
    });

    test('le jour même à une autre heure : pas en retard', () {
      final tache = tacheAvec(EcheanceDatee(DateTime(2026, 11, 16, 8)));

      expect(
        estEnRetard(tache, aujourdhui: DateTime(2026, 11, 16, 18)),
        isFalse,
      );
    });

    test('sans échéance : jamais en retard', () {
      expect(
        estEnRetard(tacheAvec(const SansEcheance()), aujourdhui: jourJ),
        isFalse,
      );
    });

    test('hebdomadaire : jamais en retard, quel que soit le jour', () {
      final tache = tacheAvec(EcheanceHebdomadaire(DateTime.monday));

      for (var decalage = 0; decalage < 7; decalage++) {
        expect(
          estEnRetard(tache, aujourdhui: jourJ.add(Duration(days: decalage))),
          isFalse,
        );
      }
    });

    test('une échéance à venir : pas en retard', () {
      final tache = tacheAvec(EcheanceDatee(DateTime(2026, 11, 17)));

      expect(estEnRetard(tache, aujourdhui: aJ15h), isFalse);
    });
  });
}
