// « Mes tâches », un gestionnaire de tâches personnel.
// Point d'entrée : runApp() attache la racine de l'arbre de widgets à l'écran.
// Tout le reste est une composition de widgets.
import 'package:material_ui/material_ui.dart';

import 'ecrans/ecran_liste.dart';
import 'modele/taches.dart';

void main() => runApp(const MesTachesApp());

class MesTachesApp extends StatelessWidget {
  const MesTachesApp({super.key, this.horloge = DateTime.now, this.taches});

  /// Source de la date du jour ; les tests la remplacent par une date fixe.
  final DateTime Function() horloge;

  /// Tâches de départ ; par défaut, les données d'exemple.
  final List<Tache>? taches;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mes tâches',
      debugShowCheckedModeBanner: false,
      // Material 3 est le défaut et tout le thème dérive d'une couleur.
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepOrange),
        inputDecorationTheme: const InputDecorationThemeData(
          border: OutlineInputBorder(),
        ),
      ),
      // Textes des composants (sélecteur de date...) en français.
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: EcranListe(tachesInitiales: taches, horloge: horloge),
    );
  }
}
