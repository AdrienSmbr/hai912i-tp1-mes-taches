// Outils partagés par les tests de widgets (ce fichier n'est pas un test :
// son nom ne finit pas par _test.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mes_taches/main.dart';
import 'package:mes_taches/modele/taches.dart';
import 'package:mes_taches/widgets/tuile_tache.dart';

/// La date du jour de tous les tests : lundi 16 novembre 2026, 10 h. Avec les
/// données d'exemple, « Rendre la convention de stage » (2/11) est en retard.
final aujourdhuiFixe = DateTime(2026, 11, 16, 10);

/// L'application complète, avec une horloge fixe.
Widget appDeTest({List<Tache>? taches}) =>
    MesTachesApp(horloge: () => aujourdhuiFixe, taches: taches);

/// Un widget seul dans une MaterialApp (thème, textes en français).
Widget seul(Widget enfant) => MaterialApp(
  locale: const Locale('fr'),
  supportedLocales: const [Locale('fr')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  home: Scaffold(body: enfant),
);

/// La tuile qui affiche [titre].
Finder tuile(String titre) =>
    find.ancestor(of: find.text(titre), matching: find.byType(TuileTache));

/// La case à cocher de la tuile qui affiche [titre].
Finder caseDe(String titre) =>
    find.descendant(of: tuile(titre), matching: find.byType(Checkbox));

/// Le compteur « n à faire ».
Finder compteur(int n) => find.text('$n à faire');

/// Fixe la taille de la fenêtre de test (1 pixel logique = 1 pixel).
void fixerTaille(WidgetTester tester, double largeur, double hauteur) {
  tester.view.physicalSize = Size(largeur, hauteur);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Ordonnée de [titre] à l'écran, pour vérifier un ordre d'affichage.
double ordonnee(WidgetTester tester, String titre) =>
    tester.getTopLeft(find.text(titre)).dy;

/// Ouvre le formulaire de création depuis la liste.
Future<void> ouvrirFormulaire(WidgetTester tester) async {
  await tester.tap(find.text('Ajouter'));
  await tester.pumpAndSettle();
}

/// Le champ de texte du formulaire dont l'étiquette est [etiquette].
Finder champ(String etiquette) => find.widgetWithText(TextFormField, etiquette);

/// Touche le bouton de retour de la barre d'application.
///
/// `tester.pageBack()` cherche le BackButton de `package:flutter/material`,
/// qui n'est pas celui de `package:material_ui` employé par l'application.
Future<void> retour(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

/// Touche « Enregistrer » et attend la fin des animations.
Future<void> enregistrer(WidgetTester tester) async {
  await tester.tap(find.text('Enregistrer'));
  await tester.pumpAndSettle();
}
