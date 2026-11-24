// Fonctions du modèle propres à l'interface : filtre, tri, validation,
// identifiants. Elles se testent sans widget.
import 'package:flutter_test/flutter_test.dart';
import 'package:mes_taches/modele/filtre.dart';
import 'package:mes_taches/modele/identifiants.dart';
import 'package:mes_taches/modele/taches.dart';
import 'package:mes_taches/modele/tri.dart';
import 'package:mes_taches/modele/validation.dart';

void main() {
  final aujourdhui = DateTime(2026, 11, 16, 10);
  final faite = Tache(id: 'f', titre: 'Faite', faite: true);
  final aFaireT = Tache(id: 'a', titre: 'À faire');

  group('Filtre', () {
    test('chaque filtre retient les bonnes tâches', () {
      expect(Filtre.toutes.retient(faite), isTrue);
      expect(Filtre.toutes.retient(aFaireT), isTrue);
      expect(Filtre.aFaire.retient(faite), isFalse);
      expect(Filtre.aFaire.retient(aFaireT), isTrue);
      expect(Filtre.faites.retient(faite), isTrue);
      expect(Filtre.faites.retient(aFaireT), isFalse);
    });
  });

  group('organiser', () {
    final taches = [
      Tache(id: '1', titre: 'banane', priorite: Priorite.basse),
      Tache(id: '2', titre: 'Abricot', priorite: Priorite.haute),
      Tache(id: '3', titre: 'cerise', priorite: Priorite.haute),
    ];

    List<String> titres(List<Section> sections) => [
      for (final s in sections) ...[for (final t in s.taches) t.titre],
    ];

    test('ordre de création : une section, ordre inchangé', () {
      final sections = organiser(taches, Tri.creation, aujourdhui: aujourdhui);
      expect(sections, hasLength(1));
      expect(sections.single.groupe, isNull);
      expect(titres(sections), ['banane', 'Abricot', 'cerise']);
    });

    test('par priorité, puis par titre', () {
      expect(titres(organiser(taches, Tri.priorite, aujourdhui: aujourdhui)), [
        'Abricot',
        'cerise',
        'banane',
      ]);
    });

    test('par titre, sans tenir compte de la casse', () {
      expect(titres(organiser(taches, Tri.titre, aujourdhui: aujourdhui)), [
        'Abricot',
        'banane',
        'cerise',
      ]);
    });

    test('par échéance : groupes non vides, dans l\'ordre, triés par date', () {
      final sections = organiser(
        [
          Tache(id: 'a', titre: 'Sans'),
          Tache(
            id: 'b',
            titre: 'Tard',
            echeance: EcheanceDatee(DateTime(2027, 1, 1)),
          ),
          Tache(
            id: 'c',
            titre: 'Tôt',
            echeance: EcheanceDatee(DateTime(2026, 11, 20)),
          ),
          Tache(
            id: 'd',
            titre: 'Échue',
            echeance: EcheanceDatee(DateTime(2026, 11, 1)),
          ),
          Tache(
            id: 'e',
            titre: 'Échue mais faite',
            echeance: EcheanceDatee(DateTime(2026, 11, 1)),
            faite: true,
          ),
        ],
        Tri.echeance,
        aujourdhui: aujourdhui,
      );

      expect(
        [for (final s in sections) s.groupe],
        [
          GroupeEcheance.enRetard,
          GroupeEcheance.datees,
          GroupeEcheance.sansEcheance,
        ],
      );
      expect(
        [for (final t in sections[1].taches) t.titre],
        ['Échue mais faite', 'Tôt', 'Tard'],
      );
    });

    test('la collection reçue n\'est pas modifiée', () {
      final recue = List.of(taches);
      organiser(recue, Tri.titre, aujourdhui: aujourdhui);
      expect(recue, taches);
    });
  });

  group('validation', () {
    test('titre obligatoire, espaces seuls refusés', () {
      expect(validerTitre(null), 'Le titre est obligatoire');
      expect(validerTitre(''), 'Le titre est obligatoire');
      expect(validerTitre('   '), 'Le titre est obligatoire');
      expect(validerTitre('Lire'), isNull);
    });

    test('titre de 60 caractères au plus, espaces extérieurs non comptés', () {
      expect(validerTitre('a' * 60), isNull);
      expect(validerTitre('a' * 61), '60 caractères au plus');
      expect(validerTitre('  ${'a' * 60}  '), isNull);
      expect(validerTitre('é' * 60), isNull);
    });

    test('note facultative de 200 caractères au plus', () {
      expect(validerNote(null), isNull);
      expect(validerNote(''), isNull);
      expect(validerNote('n' * 200), isNull);
      expect(validerNote('n' * 201), '200 caractères au plus');
    });

    test('une échéance datée antérieure à aujourd\'hui est refusée', () {
      final hier = EcheanceDatee(DateTime(2026, 11, 15));
      final ce = EcheanceDatee(DateTime(2026, 11, 16));

      expect(validerEcheance(hier, aujourdhui: aujourdhui), isNotNull);
      expect(validerEcheance(ce, aujourdhui: aujourdhui), isNull);
      expect(
        validerEcheance(const SansEcheance(), aujourdhui: aujourdhui),
        isNull,
      );
      expect(
        validerEcheance(EcheanceHebdomadaire(1), aujourdhui: aujourdhui),
        isNull,
      );
    });

    test(
      'une échéance passée inchangée lors d\'une modification est acceptée',
      () {
        final hier = EcheanceDatee(DateTime(2026, 11, 15));

        expect(
          validerEcheance(hier, aujourdhui: aujourdhui, origine: hier),
          isNull,
        );
        expect(
          validerEcheance(
            EcheanceDatee(DateTime(2026, 11, 14)),
            aujourdhui: aujourdhui,
            origine: hier,
          ),
          isNotNull,
        );
      },
    );

    test('une note vide ou faite d\'espaces vaut « pas de note »', () {
      expect(noteDepuisSaisie(''), isNull);
      expect(noteDepuisSaisie('   '), isNull);
      expect(noteDepuisSaisie('  pain  '), 'pain');
    });
  });

  group('GenerateurIdentifiants', () {
    test('ne donne jamais deux fois le même identifiant', () {
      final generateur = GenerateurIdentifiants();
      final donnes = [for (var i = 0; i < 100; i++) generateur.suivant()];
      expect(donnes.toSet(), hasLength(100));
    });

    test('saute les identifiants déjà pris', () {
      final generateur = GenerateurIdentifiants(
        dejaPris: ['tache-1', 'tache-2', 't3'],
      );
      expect(generateur.suivant(), 'tache-3');
      expect(generateur.suivant(), 'tache-4');
    });
  });
}
