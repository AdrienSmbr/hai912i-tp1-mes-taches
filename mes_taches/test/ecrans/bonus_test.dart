// Bonus : modifier (G1), supprimer avec annulation (G2), trier et regrouper
// (G3), mise en page adaptative (G4).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mes_taches/modele/taches.dart';
import 'package:mes_taches/modele/tri.dart';

import '../aide.dart';

void main() {
  group('G1 modifier une tâche', () {
    testWidgets('« Modifier » pré-remplit le même formulaire, et '
        'l\'enregistrement remplace la tâche (même identifiant)', (
      tester,
    ) async {
      await tester.pumpWidget(appDeTest());
      await tester.tap(find.text('Relire le CM 01'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Modifier'));
      await tester.pumpAndSettle();
      expect(find.text('Modifier la tâche'), findsOneWidget);
      expect(champ('Relire le CM 01'), findsOneWidget);
      expect(champ('records, patterns, classes scellées'), findsOneWidget);

      await tester.enterText(champ('Relire le CM 01'), 'Relire le CM 02');
      await enregistrer(tester);

      expect(find.text('Modifier la tâche'), findsNothing);
      expect(find.text('Détail de la tâche'), findsNothing);
      expect(find.text('Relire le CM 01'), findsNothing);
      // Même identifiant : la Dismissible de clé « t2 » porte le nouveau titre.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('t2')),
          matching: find.text('Relire le CM 02'),
        ),
        findsOneWidget,
      );
      expect(find.byType(Checkbox), findsNWidgets(6));
      expect(compteur(5), findsOneWidget);
    });

    testWidgets(
      'une tâche déjà en retard se modifie sans changer son échéance',
      (tester) async {
        await tester.pumpWidget(appDeTest());
        await tester.tap(find.text('Rendre la convention de stage'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Modifier'));
        await tester.pumpAndSettle();

        await tester.enterText(
          champ('Rendre la convention de stage'),
          'Rendre la convention signée',
        );
        await enregistrer(tester);

        expect(find.text('Rendre la convention signée'), findsOneWidget);
        expect(find.text('En retard · pour le 2/11'), findsOneWidget);
      },
    );

    testWidgets('le formulaire de création reste vide après une modification', (
      tester,
    ) async {
      await tester.pumpWidget(appDeTest());
      await tester.tap(find.text('Relire le CM 01'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Modifier'));
      await tester.pumpAndSettle();
      await enregistrer(tester);

      await ouvrirFormulaire(tester);
      expect(find.text('Nouvelle tâche'), findsOneWidget);
      expect(champ('Relire le CM 01'), findsNothing);
    });

    testWidgets('modifier une tâche faite la laisse faite', (tester) async {
      await tester.pumpWidget(appDeTest());
      await tester.tap(find.text('Installer Flutter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Modifier'));
      await tester.pumpAndSettle();

      await tester.enterText(
        champ('Installer Flutter'),
        'Installer Flutter 3.50',
      );
      await enregistrer(tester);

      expect(
        tester.widget<Checkbox>(caseDe('Installer Flutter 3.50')).value,
        isTrue,
      );
      expect(compteur(5), findsOneWidget);
    });
  });

  group('G2 supprimer, avec annulation', () {
    testWidgets('supprimer depuis le détail, puis « Annuler » remet la tâche '
        'à la même place', (tester) async {
      await tester.pumpWidget(appDeTest());
      await tester.tap(find.text('Faire les courses'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      expect(find.text('Faire les courses'), findsNothing);
      expect(compteur(4), findsOneWidget);
      expect(find.text('« Faire les courses » supprimée'), findsOneWidget);

      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(compteur(5), findsOneWidget);
      expect(
        ordonnee(tester, 'Relire le CM 01'),
        lessThan(ordonnee(tester, 'Faire les courses')),
      );
      expect(
        ordonnee(tester, 'Faire les courses'),
        lessThan(ordonnee(tester, 'Appeler le dentiste')),
      );
    });

    testWidgets('glisser une tâche vers la gauche la supprime', (tester) async {
      await tester.pumpWidget(appDeTest());

      await tester.drag(tuile('Appeler le dentiste'), const Offset(-600, 0));
      await tester.pumpAndSettle();

      expect(find.text('Appeler le dentiste'), findsNothing);
      expect(compteur(4), findsOneWidget);
      expect(find.text('Annuler'), findsOneWidget);
    });
  });

  group('G3 trier et regrouper', () {
    Future<void> trier(WidgetTester tester, String libelle) async {
      await tester.tap(find.byTooltip('Trier'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.ancestor(
          of: find.text(libelle),
          matching: find.byType(CheckedPopupMenuItem<Tri>),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('par échéance : en-têtes en retard, datées, hebdomadaires, '
        'sans échéance, dans cet ordre', (tester) async {
      fixerTaille(tester, 800, 1200);
      await tester.pumpWidget(
        appDeTest(
          taches: [
            Tache(id: 'a', titre: 'Sans date'),
            Tache(
              id: 'b',
              titre: 'Piscine',
              echeance: EcheanceHebdomadaire(DateTime.tuesday),
            ),
            Tache(
              id: 'c',
              titre: 'Plus tard',
              echeance: EcheanceDatee(DateTime(2026, 12, 24)),
            ),
            Tache(
              id: 'd',
              titre: 'Bientôt',
              echeance: EcheanceDatee(DateTime(2026, 11, 20)),
            ),
            Tache(
              id: 'e',
              titre: 'Oubliée',
              echeance: EcheanceDatee(DateTime(2026, 11, 2)),
            ),
          ],
        ),
      );

      await trier(tester, 'Par échéance');

      final ordre = [
        'En retard',
        'Oubliée',
        'Datées',
        'Bientôt',
        'Plus tard',
        'Hebdomadaires',
        'Piscine',
        'Sans échéance',
        'Sans date',
      ];
      for (var i = 0; i + 1 < ordre.length; i++) {
        expect(
          ordonnee(tester, ordre[i]),
          lessThan(ordonnee(tester, ordre[i + 1])),
          reason: '${ordre[i]} avant ${ordre[i + 1]}',
        );
      }
    });

    testWidgets('par titre, puis retour à l\'ordre de création', (
      tester,
    ) async {
      await tester.pumpWidget(appDeTest());

      await trier(tester, 'Par titre');
      expect(
        ordonnee(tester, 'Appeler le dentiste'),
        lessThan(ordonnee(tester, 'Installer Flutter')),
      );
      expect(find.text('Datées'), findsNothing); // pas d'en-tête

      await trier(tester, 'Ordre de création');
      expect(
        ordonnee(tester, 'Installer Flutter'),
        lessThan(ordonnee(tester, 'Appeler le dentiste')),
      );
    });

    testWidgets('par priorité : les hautes d\'abord', (tester) async {
      await tester.pumpWidget(appDeTest());

      await trier(tester, 'Par priorité');

      expect(
        ordonnee(tester, 'Renouveler le passeport'),
        lessThan(ordonnee(tester, 'Relire le CM 01')),
      );
      expect(
        ordonnee(tester, 'Relire le CM 01'),
        lessThan(ordonnee(tester, 'Faire les courses')),
      );
    });
  });

  group('G4 mise en page adaptative', () {
    testWidgets('au-delà de 840 px, la liste et le détail sont côte à côte', (
      tester,
    ) async {
      fixerTaille(tester, 1280, 800);
      await tester.pumpWidget(appDeTest());
      expect(find.text('Sélectionnez une tâche'), findsOneWidget);

      await tester.tap(find.text('Relire le CM 01'));
      await tester.pumpAndSettle();

      expect(
        find.text('Détail de la tâche'),
        findsNothing,
      ); // pas de navigation
      expect(find.text('records, patterns, classes scellées'), findsOneWidget);
      expect(compteur(5), findsOneWidget);
      final liste = tester.getCenter(tuile('Relire le CM 01'));
      final detail = tester.getCenter(find.text('Marquer comme faite'));
      expect(liste.dx, lessThan(detail.dx));

      await tester.tap(find.text('Marquer comme faite'));
      await tester.pump();
      expect(compteur(4), findsOneWidget);
      expect(find.text('Marquer à faire'), findsOneWidget);
    });

    testWidgets('le panneau suit le filtre : une tâche cochée sous « À faire » '
        'quitte la liste et le panneau', (tester) async {
      fixerTaille(tester, 1280, 800);
      await tester.pumpWidget(appDeTest());
      await tester.tap(find.text('À faire'));
      await tester.pump();
      await tester.tap(find.text('Relire le CM 01'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Marquer comme faite'));
      await tester.pump();

      expect(find.text('Relire le CM 01'), findsNothing);
      expect(find.text('Sélectionnez une tâche'), findsOneWidget);
    });

    testWidgets(
      'à 840 px ou moins, toucher une tâche ouvre l\'écran de détail',
      (tester) async {
        fixerTaille(tester, 840, 800);
        await tester.pumpWidget(appDeTest());

        await tester.tap(find.text('Relire le CM 01'));
        await tester.pumpAndSettle();

        expect(find.text('Détail de la tâche'), findsOneWidget);
      },
    );
  });
}
