import 'package:flutter_test/flutter_test.dart';
import 'package:mes_taches/modele/taches.dart';

Tache t(String titre, Priorite priorite, {bool faite = false}) =>
    Tache(id: titre, titre: titre, priorite: priorite, faite: faite);

/// L'exemple du sujet (A3).
List<Tache> exempleDuSujet() => [
  t('Courses', Priorite.basse),
  t('Dentiste', Priorite.normale),
  t('Passeport', Priorite.haute),
  t('Installer', Priorite.haute, faite: true),
  t('Banque', Priorite.normale),
];

List<String> titres(Iterable<Tache> taches) => [
  for (final tache in taches) tache.titre,
];

void main() {
  group('bilan', () {
    test('une collection vide donne (faites: 0, total: 0)', () {
      expect(bilan(const []), (faites: 0, total: 0));
    });

    test('compte les tâches faites et le total', () {
      expect(bilan(exempleDuSujet()), (faites: 1, total: 5));
    });

    test('accepte un Iterable quelconque', () {
      expect(bilan(exempleDuSujet().where((x) => x.faite)).faites, 1);
    });
  });

  group('aFaire', () {
    test('ordre de l\'exemple du sujet', () {
      expect(titres(aFaire(exempleDuSujet())), [
        'Passeport',
        'Banque',
        'Dentiste',
        'Courses',
      ]);
    });

    test('auMoins: normale retire les priorités basses', () {
      expect(titres(aFaire(exempleDuSujet(), auMoins: Priorite.normale)), [
        'Passeport',
        'Banque',
        'Dentiste',
      ]);
    });

    test('auMoins: haute ne garde que les priorités hautes non faites', () {
      expect(titres(aFaire(exempleDuSujet(), auMoins: Priorite.haute)), [
        'Passeport',
      ]);
    });

    test('les tâches faites sont toujours exclues', () {
      expect(aFaire(exempleDuSujet()).where((x) => x.faite), isEmpty);
    });

    test(
      'à priorité égale, l\'ordre est celui des titres (String.compareTo)',
      () {
        final taches = [
          t('Zèbre', Priorite.normale),
          t('Arrosoir', Priorite.normale),
          t('Moto', Priorite.normale),
          t('moto', Priorite.normale),
        ];

        expect(titres(aFaire(taches)), ['Arrosoir', 'Moto', 'Zèbre', 'moto']);
      },
    );

    test('la collection reçue n\'est pas modifiée', () {
      final recue = exempleDuSujet();
      final copie = List.of(recue);

      final resultat = aFaire(recue)..clear();

      expect(recue, copie);
      expect(resultat, isEmpty);
    });

    test('une collection non modifiable est acceptée', () {
      final recue = List<Tache>.unmodifiable(exempleDuSujet());

      expect(aFaire(recue), hasLength(4));
    });
  });
}
