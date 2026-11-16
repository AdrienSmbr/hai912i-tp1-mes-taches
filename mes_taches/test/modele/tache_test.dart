import 'package:flutter_test/flutter_test.dart';
import 'package:mes_taches/modele/taches.dart';

void main() {
  Tache originale() => Tache(
    id: 't2',
    titre: 'Payer le loyer',
    priorite: Priorite.basse,
    echeance: EcheanceDatee(DateTime(2026, 12, 1)),
    note: 'virement',
  );

  test('valeurs par défaut : normale, sans échéance, sans note, à faire', () {
    final tache = Tache(id: 'a', titre: 'Lire');

    expect(tache.priorite, Priorite.normale);
    expect(tache.echeance, const SansEcheance());
    expect(tache.note, isNull);
    expect(tache.faite, isFalse);
  });

  test('un identifiant vide ou un titre vide sont refusés', () {
    expect(() => Tache(id: '', titre: 'Lire'), throwsArgumentError);
    expect(() => Tache(id: 'a', titre: '  '), throwsArgumentError);
  });

  group('copieAvec', () {
    test('change l\'état et laisse l\'originale intacte', () {
      final avant = originale();

      final apres = avant.copieAvec(faite: true);

      expect(apres.faite, isTrue);
      expect(avant.faite, isFalse);
      expect(avant, originale());
      expect(apres.id, avant.id);
    });

    test('change titre, priorité, échéance et note, et rien d\'autre', () {
      final avant = originale();

      final apres = avant.copieAvec(
        titre: 'Payer le loyer de décembre',
        priorite: Priorite.haute,
        echeance: EcheanceHebdomadaire(DateTime.friday),
        note: () => 'par virement',
      );

      expect(apres.id, 't2');
      expect(apres.titre, 'Payer le loyer de décembre');
      expect(apres.priorite, Priorite.haute);
      expect(apres.echeance, EcheanceHebdomadaire(DateTime.friday));
      expect(apres.note, 'par virement');
      expect(apres.faite, avant.faite);
      expect(avant, originale());
    });

    test('peut retirer la note d\'une tâche qui en a une', () {
      final avant = originale();

      final apres = avant.copieAvec(note: () => null);

      expect(apres.note, isNull);
      expect(avant.note, 'virement');
    });

    test('sans argument, la note est conservée', () {
      expect(originale().copieAvec(titre: 'Autre').note, 'virement');
    });
  });

  test('deux tâches de même contenu sont égales', () {
    expect(originale(), originale());
    expect(originale().hashCode, originale().hashCode);
    expect(originale(), isNot(originale().copieAvec(faite: true)));
  });
}
