// Écran de détail (D1) et action depuis le détail (D2).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../aide.dart';

void main() {
  testWidgets('toucher une tâche ouvre son détail complet (D1)', (
    tester,
  ) async {
    await tester.pumpWidget(appDeTest());

    await tester.tap(find.text('Relire le CM 01'));
    await tester.pumpAndSettle();

    expect(find.text('Détail de la tâche'), findsOneWidget);
    expect(find.text('Relire le CM 01'), findsOneWidget);
    expect(find.text('Normale'), findsOneWidget);
    expect(find.text('sans échéance'), findsOneWidget);
    expect(find.text('records, patterns, classes scellées'), findsOneWidget);
    expect(find.text('À faire'), findsOneWidget);
    expect(find.text('Marquer comme faite'), findsOneWidget);
  });

  testWidgets('le détail signale le retard et l\'absence de note', (
    tester,
  ) async {
    await tester.pumpWidget(appDeTest());

    await tester.tap(find.text('Rendre la convention de stage'));
    await tester.pumpAndSettle();

    expect(find.text('pour le 2/11 (en retard)'), findsOneWidget);
    expect(find.text('Aucune note'), findsOneWidget);
  });

  testWidgets('le bouton de retour ramène à la liste sans rien changer', (
    tester,
  ) async {
    await tester.pumpWidget(appDeTest());
    await tester.tap(find.text('Relire le CM 01'));
    await tester.pumpAndSettle();

    await retour(tester);

    expect(find.text('Détail de la tâche'), findsNothing);
    expect(compteur(5), findsOneWidget);
    expect(tester.widget<Checkbox>(caseDe('Relire le CM 01')).value, isFalse);
  });

  testWidgets('avec « À faire », marquer la deuxième tâche affichée comme '
      'faite depuis son détail modifie la bonne tâche (D2)', (tester) async {
    await tester.pumpWidget(appDeTest());
    await tester.tap(find.text('À faire'));
    await tester.pump();
    // La deuxième tâche affichée (la première, « Installer Flutter », est
    // faite et filtrée) : son indice affiché (1) n'est pas son indice dans la
    // liste complète (2).
    expect(
      ordonnee(tester, 'Relire le CM 01'),
      lessThan(ordonnee(tester, 'Faire les courses')),
    );
    expect(
      ordonnee(tester, 'Faire les courses'),
      lessThan(ordonnee(tester, 'Appeler le dentiste')),
    );

    await tester.tap(find.text('Faire les courses'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Marquer comme faite'));
    await tester.pumpAndSettle();

    expect(find.text('Détail de la tâche'), findsNothing);
    expect(find.text('Faire les courses'), findsNothing);
    expect(find.text('Relire le CM 01'), findsOneWidget);
    expect(compteur(4), findsOneWidget);

    await tester.tap(find.text('Faites'));
    await tester.pump();
    expect(find.text('Faire les courses'), findsOneWidget);
    expect(find.text('Installer Flutter'), findsOneWidget);
    expect(find.text('Relire le CM 01'), findsNothing);
  });

  testWidgets('« Marquer à faire » depuis le détail d\'une tâche faite', (
    tester,
  ) async {
    await tester.pumpWidget(appDeTest());

    await tester.tap(find.text('Installer Flutter'));
    await tester.pumpAndSettle();
    expect(find.text('Faite'), findsOneWidget);
    await tester.tap(find.text('Marquer à faire'));
    await tester.pumpAndSettle();

    expect(compteur(6), findsOneWidget);
    expect(tester.widget<Checkbox>(caseDe('Installer Flutter')).value, isFalse);
  });
}
