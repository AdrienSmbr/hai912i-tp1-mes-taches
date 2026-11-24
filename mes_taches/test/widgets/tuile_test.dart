// La tuile seule (C2), avec une date fixe passée par le constructeur.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mes_taches/modele/taches.dart';
import 'package:mes_taches/widgets/tuile_tache.dart';

import '../aide.dart';

void main() {
  final echue = Tache(
    id: 'a',
    titre: 'Rendre la convention',
    priorite: Priorite.haute,
    echeance: EcheanceDatee(DateTime(2026, 11, 2)),
  );

  Widget tuileDe(
    Tache tache, {
    DateTime? aujourdhui,
    VoidCallback? onBasculer,
    VoidCallback? onOuvrir,
  }) => seul(
    TuileTache(
      tache: tache,
      aujourdhui: aujourdhui ?? aujourdhuiFixe,
      onBasculer: onBasculer ?? () {},
      onOuvrir: onOuvrir ?? () {},
    ),
  );

  testWidgets('affiche la case, la priorité, le titre et l\'échéance', (
    tester,
  ) async {
    await tester.pumpWidget(tuileDe(echue.copieAvec(faite: true)));

    expect(find.byType(Checkbox), findsOneWidget);
    expect(find.text('Haute'), findsOneWidget);
    expect(find.text('Rendre la convention'), findsOneWidget);
    expect(find.text('pour le 2/11'), findsOneWidget);
  });

  testWidgets('le titre d\'une tâche faite est barré, pas celui d\'une tâche '
      'à faire', (tester) async {
    await tester.pumpWidget(tuileDe(echue.copieAvec(faite: true)));
    expect(
      tester.widget<Text>(find.text('Rendre la convention')).style?.decoration,
      TextDecoration.lineThrough,
    );

    await tester.pumpWidget(tuileDe(echue.copieAvec(titre: 'Autre')));
    expect(
      tester.widget<Text>(find.text('Autre')).style?.decoration,
      isNot(TextDecoration.lineThrough),
    );
  });

  testWidgets('une tâche en retard est signalée dans la couleur d\'alerte', (
    tester,
  ) async {
    await tester.pumpWidget(tuileDe(echue));

    final sousTitre = find.text('En retard · pour le 2/11');
    expect(sousTitre, findsOneWidget);
    final contexte = tester.element(sousTitre);
    expect(
      tester.widget<Text>(sousTitre).style?.color,
      Theme.of(contexte).colorScheme.error,
    );
  });

  testWidgets('la même tâche, vue le 1er novembre, n\'est pas en retard', (
    tester,
  ) async {
    await tester.pumpWidget(tuileDe(echue, aujourdhui: DateTime(2026, 11, 1)));

    expect(find.text('pour le 2/11'), findsOneWidget);
    expect(find.textContaining('En retard'), findsNothing);
  });

  testWidgets('la case appelle onBasculer, le reste de la tuile onOuvrir', (
    tester,
  ) async {
    var basculee = 0;
    var ouverte = 0;
    await tester.pumpWidget(
      tuileDe(echue, onBasculer: () => basculee++, onOuvrir: () => ouverte++),
    );

    await tester.tap(find.byType(Checkbox));
    expect((basculee, ouverte), (1, 0));

    await tester.tap(find.text('Rendre la convention'));
    expect((basculee, ouverte), (1, 1));
  });

  testWidgets('la tuile ne possède aucun état', (tester) async {
    await tester.pumpWidget(tuileDe(echue));

    expect(tester.widget(find.byType(TuileTache)), isA<StatelessWidget>());
  });
}
