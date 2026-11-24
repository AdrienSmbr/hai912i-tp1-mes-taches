// Écran de liste : cocher (B2), filtrer (C1), mise en page (C3).
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mes_taches/modele/taches.dart';

import '../aide.dart';

void main() {
  testWidgets(
    'les tâches du JSON s\'affichent avec titre, priorité et compteur',
    (tester) async {
      await tester.pumpWidget(appDeTest());

      expect(compteur(5), findsOneWidget);
      expect(find.text('Installer Flutter'), findsOneWidget);
      expect(find.text('Rendre la convention de stage'), findsOneWidget);
      expect(
        find.descendant(
          of: tuile('Faire les courses'),
          matching: find.text('Basse'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('cocher puis décocher une tâche met à jour le compteur (B2)', (
    tester,
  ) async {
    await tester.pumpWidget(appDeTest());

    await tester.tap(caseDe('Relire le CM 01'));
    await tester.pump();
    expect(compteur(4), findsOneWidget);
    expect(tester.widget<Checkbox>(caseDe('Relire le CM 01')).value, isTrue);

    await tester.tap(caseDe('Relire le CM 01'));
    await tester.pump();
    expect(compteur(5), findsOneWidget);
    expect(tester.widget<Checkbox>(caseDe('Relire le CM 01')).value, isFalse);
  });

  group('filtre (C1)', () {
    testWidgets('« Toutes » est le filtre par défaut', (tester) async {
      await tester.pumpWidget(appDeTest());

      expect(find.byType(Checkbox), findsNWidgets(6));
    });

    testWidgets('« À faire » et « Faites » retiennent les bonnes tâches et le '
        'compteur reste global', (tester) async {
      await tester.pumpWidget(appDeTest());

      await tester.tap(find.text('À faire'));
      await tester.pump();
      expect(find.text('Installer Flutter'), findsNothing);
      expect(find.byType(Checkbox), findsNWidgets(5));
      expect(compteur(5), findsOneWidget);

      await tester.tap(find.text('Faites'));
      await tester.pump();
      expect(find.text('Installer Flutter'), findsOneWidget);
      expect(find.byType(Checkbox), findsOneWidget);
      expect(compteur(5), findsOneWidget);
    });

    testWidgets('avec « À faire », cocher fait disparaître la tâche ; la '
        'décocher depuis « Faites » la fait réapparaître', (tester) async {
      await tester.pumpWidget(appDeTest());
      await tester.tap(find.text('À faire'));
      await tester.pump();

      await tester.tap(caseDe('Faire les courses'));
      await tester.pump();
      expect(find.text('Faire les courses'), findsNothing);
      expect(compteur(4), findsOneWidget);

      await tester.tap(find.text('Faites'));
      await tester.pump();
      await tester.tap(caseDe('Faire les courses'));
      await tester.pump();
      expect(find.text('Faire les courses'), findsNothing);

      await tester.tap(find.text('À faire'));
      await tester.pump();
      expect(find.text('Faire les courses'), findsOneWidget);
      expect(compteur(5), findsOneWidget);
    });
  });

  group('mise en page (C3)', () {
    final titreLong =
        'Préparer la soutenance du projet de fin d\'études avec toutes les '
        'diapositives, la démonstration et les réponses aux questions';

    testWidgets(
      'quand le filtre ne retient rien, un message remplace la liste',
      (tester) async {
        await tester.pumpWidget(
          appDeTest(
            taches: [Tache(id: 'a', titre: 'Lire')],
          ),
        );

        await tester.tap(find.text('Faites'));
        await tester.pump();

        expect(find.text('Aucune tâche faite'), findsOneWidget);
        expect(find.byType(ListView), findsNothing);
      },
    );

    testWidgets('un titre long tient sur une ligne avec « … » dans la liste '
        'et s\'affiche en entier dans le détail', (tester) async {
      await tester.pumpWidget(
        appDeTest(
          taches: [Tache(id: 'a', titre: titreLong)],
        ),
      );

      final dansLaListe = tester.widget<Text>(find.text(titreLong));
      expect(dansLaListe.maxLines, 1);
      expect(dansLaListe.overflow, TextOverflow.ellipsis);
      expect(
        tester
            .renderObject<RenderParagraph>(find.text(titreLong))
            .didExceedMaxLines,
        isTrue,
      );

      await tester.tap(find.text(titreLong));
      await tester.pumpAndSettle();
      final dansLeDetail = tester.widget<Text>(find.text(titreLong));
      expect(dansLeDetail.maxLines, isNull);
      expect(
        tester
            .renderObject<RenderParagraph>(find.text(titreLong))
            .didExceedMaxLines,
        isFalse,
      );
    });

    for (final largeur in [360.0, 600.0, 840.0, 841.0, 1280.0]) {
      testWidgets(
        'aucun débordement à $largeur px (liste, détail, formulaire)',
        (tester) async {
          fixerTaille(tester, largeur, 700);
          await tester.pumpWidget(
            appDeTest(
              taches: [
                Tache(
                  id: 'a',
                  titre: titreLong,
                  priorite: Priorite.normale,
                  echeance: EcheanceDatee(DateTime(2026, 11, 2)),
                  note: titreLong,
                ),
                Tache(id: 'b', titre: 'Lire'),
              ],
            ),
          );
          // Un débordement lève une exception que le test récupère ici.
          expect(tester.takeException(), isNull);

          await tester.tap(find.text(titreLong).first);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          if (largeur <= 840) {
            await retour(tester); // écran étroit : revenir à la liste
          }

          await ouvrirFormulaire(tester);
          await tester.tap(find.text('Hebdo'));
          await tester.pump();
          await enregistrer(tester);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets(
      'le compteur et le filtre restent en haut quand la liste défile',
      (tester) async {
        await tester.pumpWidget(
          appDeTest(
            taches: [
              for (var i = 1; i <= 40; i++) Tache(id: 't$i', titre: 'Tâche $i'),
            ],
          ),
        );
        final compteurAvant = tester.getTopLeft(compteur(40));
        final filtreAvant = tester.getTopLeft(find.text('Toutes'));

        await tester.drag(find.text('Tâche 3'), const Offset(0, -500));
        await tester.pumpAndSettle();

        expect(find.text('Tâche 1'), findsNothing); // la liste a défilé
        expect(tester.getTopLeft(compteur(40)), compteurAvant);
        expect(tester.getTopLeft(find.text('Toutes')), filtreAvant);
      },
    );
  });
}
