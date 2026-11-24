// Formulaire de création (E1) et validation des saisies (E2).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mes_taches/modele/taches.dart';

import '../aide.dart';

void main() {
  testWidgets('le formulaire propose titre, priorité (Normale), échéance '
      '(aucune) et note', (tester) async {
    await tester.pumpWidget(appDeTest());
    await ouvrirFormulaire(tester);

    expect(find.text('Nouvelle tâche'), findsOneWidget);
    expect(champ('Titre'), findsOneWidget);
    expect(find.text('Normale'), findsOneWidget);
    expect(find.text('Échéance'), findsOneWidget);
    expect(champ('Note (facultative)'), findsOneWidget);
    final note = tester.widget<TextField>(
      find.descendant(
        of: champ('Note (facultative)'),
        matching: find.byType(TextField),
      ),
    );
    expect(note.maxLines, greaterThan(1));
  });

  testWidgets('« Enregistrer » sur un formulaire vide affiche un message et '
      'ne ferme rien', (tester) async {
    await tester.pumpWidget(appDeTest());
    await ouvrirFormulaire(tester);

    await enregistrer(tester);

    expect(find.text('Le titre est obligatoire'), findsOneWidget);
    expect(find.text('Nouvelle tâche'), findsOneWidget);
  });

  testWidgets('un titre fait d\'espaces est refusé', (tester) async {
    await tester.pumpWidget(appDeTest());
    await ouvrirFormulaire(tester);

    await tester.enterText(champ('Titre'), '     ');
    await enregistrer(tester);

    expect(find.text('Le titre est obligatoire'), findsOneWidget);
    expect(find.text('Nouvelle tâche'), findsOneWidget);
  });

  testWidgets('un titre de 61 caractères est refusé, 60 est accepté', (
    tester,
  ) async {
    await tester.pumpWidget(appDeTest());
    await ouvrirFormulaire(tester);

    await tester.enterText(champ('Titre'), 'a' * 61);
    await enregistrer(tester);
    expect(find.text('60 caractères au plus'), findsOneWidget);
    expect(find.text('Nouvelle tâche'), findsOneWidget);

    await tester.enterText(champ('Titre'), 'a' * 60);
    await enregistrer(tester);
    expect(find.text('Nouvelle tâche'), findsNothing);
    expect(find.text('a' * 60), findsOneWidget);
  });

  testWidgets('une note de 201 caractères est refusée', (tester) async {
    await tester.pumpWidget(appDeTest());
    await ouvrirFormulaire(tester);

    await tester.enterText(champ('Titre'), 'Lire');
    await tester.enterText(champ('Note (facultative)'), 'n' * 201);
    await enregistrer(tester);

    expect(find.text('200 caractères au plus'), findsOneWidget);
    expect(find.text('Nouvelle tâche'), findsOneWidget);
  });

  testWidgets('une tâche valide avec une échéance apparaît dans la liste avec '
      'le bon libellé et compte dans le compteur (E1)', (tester) async {
    await tester.pumpWidget(appDeTest());
    await ouvrirFormulaire(tester);

    await tester.enterText(champ('Titre'), 'Réserver le train');
    await tester.tap(find.text('Date'));
    await tester.pumpAndSettle(); // le sélecteur de date s'ouvre
    await tester.tap(find.text('27'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('pour le 27/11'), findsOneWidget);
    await enregistrer(tester);

    expect(find.text('Nouvelle tâche'), findsNothing);
    expect(
      find.descendant(
        of: tuile('Réserver le train'),
        matching: find.text('pour le 27/11'),
      ),
      findsOneWidget,
    );
    expect(compteur(6), findsOneWidget);
  });

  testWidgets(
    'les espaces sont retirés et une note vide vaut « pas de note »',
    (tester) async {
      await tester.pumpWidget(
        appDeTest(
          taches: [Tache(id: 'a', titre: 'Lire')],
        ),
      );
      await ouvrirFormulaire(tester);

      await tester.enterText(champ('Titre'), '   Acheter du pain   ');
      await tester.enterText(champ('Note (facultative)'), '    ');
      await enregistrer(tester);

      expect(find.text('Acheter du pain'), findsOneWidget);
      await tester.tap(find.text('Acheter du pain'));
      await tester.pumpAndSettle();
      expect(find.text('Aucune note'), findsOneWidget);
    },
  );

  testWidgets('revenir en arrière sans enregistrer n\'ajoute rien', (
    tester,
  ) async {
    await tester.pumpWidget(appDeTest());
    await ouvrirFormulaire(tester);

    await tester.enterText(champ('Titre'), 'Abandonnée');
    await retour(tester);

    expect(find.text('Abandonnée'), findsNothing);
    expect(find.byType(Checkbox), findsNWidgets(6));
    expect(compteur(5), findsOneWidget);
  });

  testWidgets('deux créations de même titre donnent deux tâches distinctes', (
    tester,
  ) async {
    await tester.pumpWidget(
      appDeTest(
        taches: [Tache(id: 'a', titre: 'Lire')],
      ),
    );
    for (var i = 0; i < 2; i++) {
      await ouvrirFormulaire(tester);
      await tester.enterText(champ('Titre'), 'Doublon');
      await enregistrer(tester);
    }

    expect(find.text('Doublon'), findsNWidgets(2));
    await tester.tap(caseDe('Doublon').first);
    await tester.pump();
    // Seule la première est cochée : elles ont des identifiants différents.
    final cases = tester.widgetList<Checkbox>(caseDe('Doublon')).toList();
    expect([for (final c in cases) c.value], [true, false]);
  });

  testWidgets('la priorité choisie dans le menu est celle de la tâche créée', (
    tester,
  ) async {
    await tester.pumpWidget(
      appDeTest(
        taches: [Tache(id: 'a', titre: 'Lire')],
      ),
    );
    await ouvrirFormulaire(tester);

    await tester.enterText(champ('Titre'), 'Urgent');
    await tester.tap(find.text('Normale'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Haute').last);
    await tester.pumpAndSettle();
    await enregistrer(tester);

    expect(
      find.descendant(of: tuile('Urgent'), matching: find.text('Haute')),
      findsOneWidget,
    );
  });

  testWidgets('une échéance changée pour un jour passé est refusée et le '
      'formulaire reste ouvert (E2)', (tester) async {
    await tester.pumpWidget(appDeTest());
    await tester.tap(find.text('Rendre la convention de stage'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modifier'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Changer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('pour le 10/11'), findsOneWidget);
    await enregistrer(tester);

    expect(
      find.text("L'échéance ne peut pas être antérieure à aujourd'hui"),
      findsOneWidget,
    );
    expect(find.text('Modifier la tâche'), findsOneWidget);
  });
}
