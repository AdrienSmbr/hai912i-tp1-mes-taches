import 'package:flutter_test/flutter_test.dart';
import 'package:mes_taches/modele/taches.dart';

void main() {
  group('prioriteDepuisCode', () {
    test('low, normal et high désignent basse, normale et haute', () {
      expect(prioriteDepuisCode('low'), Priorite.basse);
      expect(prioriteDepuisCode('normal'), Priorite.normale);
      expect(prioriteDepuisCode('high'), Priorite.haute);
    });

    test('un code inconnu, de mauvaise casse ou vide donne null', () {
      expect(prioriteDepuisCode('urgent'), isNull);
      expect(prioriteDepuisCode('High'), isNull);
      expect(prioriteDepuisCode(''), isNull);
    });
  });

  test('les priorités sont ordonnées basse < normale < haute', () {
    expect(Priorite.basse.compareTo(Priorite.normale), isNegative);
    expect(Priorite.haute.compareTo(Priorite.normale), isPositive);
    expect(Priorite.normale.compareTo(Priorite.normale), 0);
    expect(Priorite.normale.auMoins(Priorite.normale), isTrue);
    expect(Priorite.basse.auMoins(Priorite.normale), isFalse);
  });

  test('chaque priorité a un libellé affichable', () {
    expect(
      [for (final p in Priorite.values) p.libelle],
      ['Basse', 'Normale', 'Haute'],
    );
  });
}
