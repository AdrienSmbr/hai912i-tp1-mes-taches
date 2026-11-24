import 'package:material_ui/material_ui.dart';

import '../donnees/exemples.dart';
import '../modele/filtre.dart';
import '../modele/identifiants.dart';
import '../modele/taches.dart';
import '../modele/tri.dart';
import '../widgets/detail_tache.dart';
import '../widgets/en_tete_liste.dart';
import '../widgets/tuile_tache.dart';
import 'ecran_detail.dart';
import 'ecran_formulaire.dart';

/// Largeur à partir de laquelle la liste et le détail s'affichent côte à côte
/// (bonus G4).
const largeurDeuxPanneaux = 840.0;

/// Écran principal, et seul propriétaire de l'état de l'application.
///
/// Les autres widgets reçoivent des tâches par leur constructeur et rendent
/// la main par des fonctions de rappel (tuile, en-tête, panneau de détail) ou
/// par une valeur de retour (écrans de détail et de formulaire).
class EcranListe extends StatefulWidget {
  const EcranListe({super.key, this.tachesInitiales, required this.horloge});

  /// Tâches de départ ; par défaut, celles de `tachesExempleJson`.
  final List<Tache>? tachesInitiales;

  /// Source de la date du jour, lue à chaque construction.
  final DateTime Function() horloge;

  @override
  State<EcranListe> createState() => _EcranListeState();
}

class _EcranListeState extends State<EcranListe> {
  // L'état modifiable : la liste complète, le filtre, le tri, la sélection.
  // Tout le reste (liste affichée, compteur, retards) s'en déduit dans build.
  late List<Tache> _taches;
  var _filtre = Filtre.toutes;
  var _tri = Tri.creation;
  String? _idSelectionne;
  late final GenerateurIdentifiants _identifiants;

  @override
  void initState() {
    super.initState();
    _taches = List.of(
      widget.tachesInitiales ?? tachesDepuisTexteJson(tachesExempleJson),
    );
    _identifiants = GenerateurIdentifiants(
      dejaPris: [for (final tache in _taches) tache.id],
    );
  }

  /// Remplace la tâche de même identifiant que [nouvelle] (B2, D2, G1).
  /// On cherche par identifiant, jamais par position dans la liste affichée.
  void _remplacer(Tache nouvelle) {
    setState(() {
      _taches = [
        for (final tache in _taches) tache.id == nouvelle.id ? nouvelle : tache,
      ];
    });
  }

  void _basculer(Tache tache) =>
      _remplacer(tache.copieAvec(faite: !tache.faite));

  /// Supprime [tache] et propose de l'annuler (G2) : l'annulation la remet à
  /// la même position dans la liste complète.
  void _supprimer(Tache tache) {
    final position = _taches.indexWhere((t) => t.id == tache.id);
    if (position < 0) return;
    setState(() {
      _taches = [..._taches]..removeAt(position);
      if (_idSelectionne == tache.id) _idSelectionne = null;
    });
    final messagerie = ScaffoldMessenger.of(context);
    messagerie.hideCurrentSnackBar();
    messagerie.showSnackBar(
      SnackBar(
        content: Text('« ${tache.titre} » supprimée'),
        // Avec une action, une SnackBar persiste par défaut : on la laisse
        // disparaître seule.
        persist: false,
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Annuler',
          onPressed: () {
            if (!mounted) return;
            setState(() {
              _taches = [..._taches]
                ..insert(position.clamp(0, _taches.length), tache);
            });
          },
        ),
      ),
    );
  }

  /// Ouvre le formulaire, en création ([initiale] nulle) ou en modification.
  Future<void> _ouvrirFormulaire({Tache? initiale}) async {
    // Un identifiant par ouverture, tiré hors du builder (qui peut être
    // rappelé à chaque reconstruction de la route).
    final identifiant = initiale?.id ?? _identifiants.suivant();
    final tache = await Navigator.of(context).push<Tache>(
      MaterialPageRoute(
        builder: (_) => EcranFormulaire(
          identifiant: identifiant,
          initiale: initiale,
          horloge: widget.horloge,
        ),
      ),
    );
    // Après un await, l'écran a pu disparaître : vérifier mounted.
    if (!mounted || tache == null) return;
    if (initiale == null) {
      setState(() => _taches = [..._taches, tache]);
    } else {
      _remplacer(tache);
    }
  }

  /// Écran étroit : pousse l'écran de détail et applique sa demande (D2).
  Future<void> _ouvrirDetail(Tache tache) async {
    final action = await Navigator.of(context).push<ActionDetail>(
      MaterialPageRoute(
        builder: (_) => EcranDetail(tache: tache, horloge: widget.horloge),
      ),
    );
    if (!mounted || action == null) return; // simple retour : rien ne change
    switch (action) {
      case Remplacement(:final tache):
        _remplacer(tache);
      case Suppression(:final tache):
        _supprimer(tache);
    }
  }

  @override
  Widget build(BuildContext context) {
    final aujourdhui = widget.horloge();
    final (:faites, :total) = bilan(_taches);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes tâches'),
        actions: [
          PopupMenuButton<Tri>(
            tooltip: 'Trier',
            icon: const Icon(Icons.sort),
            initialValue: _tri,
            onSelected: (tri) => setState(() => _tri = tri),
            itemBuilder: (_) => [
              for (final tri in Tri.values)
                CheckedPopupMenuItem(
                  value: tri,
                  checked: tri == _tri,
                  child: Text(tri.libelle),
                ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _ouvrirFormulaire,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: LayoutBuilder(
        builder: (context, contraintes) {
          final large = contraintes.maxWidth > largeurDeuxPanneaux;
          final liste = Column(
            children: [
              // En-tête fixe ; seule la zone Expanded défile (C3).
              EnTeteListe(
                nombreAFaire: total - faites,
                filtre: _filtre,
                onFiltre: (filtre) => setState(() => _filtre = filtre),
              ),
              const Divider(height: 1),
              Expanded(child: _corpsDeListe(aujourdhui, large: large)),
            ],
          );
          if (!large) return liste;
          return Row(
            children: [
              Expanded(flex: 2, child: liste),
              const VerticalDivider(width: 1),
              Expanded(flex: 3, child: _panneauDetail(aujourdhui)),
            ],
          );
        },
      ),
    );
  }

  Widget _corpsDeListe(DateTime aujourdhui, {required bool large}) {
    final sections = organiser(
      _taches.where(_filtre.retient),
      _tri,
      aujourdhui: aujourdhui,
    );
    final lignes = <_Ligne>[
      for (final (:groupe, :taches) in sections) ...[
        if (groupe != null) _EnTete(groupe.libelle),
        for (final tache in taches) _LigneTache(tache),
      ],
    ];
    if (lignes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _filtre.messageListeVide,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      );
    }
    return ListView.builder(
      // Laisser passer le bouton flottant sous la dernière tâche.
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: lignes.length,
      itemBuilder: (context, i) => switch (lignes[i]) {
        _EnTete(:final texte) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            texte,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(color: Theme.of(context).colorScheme.primary),
          ),
        ),
        _LigneTache(:final tache) => Dismissible(
          key: ValueKey(tache.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Theme.of(context).colorScheme.errorContainer,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: const Icon(Icons.delete_outline),
          ),
          onDismissed: (_) => _supprimer(tache),
          child: TuileTache(
            tache: tache,
            aujourdhui: aujourdhui,
            selectionnee: large && tache.id == _idSelectionne,
            onBasculer: () => _basculer(tache),
            onOuvrir: large
                ? () => setState(() => _idSelectionne = tache.id)
                : () => _ouvrirDetail(tache),
          ),
        ),
      },
    );
  }

  /// Écran large : le détail de la tâche sélectionnée, à droite (G4). Les
  /// actions s'appliquent directement à l'état, sans navigation.
  Widget _panneauDetail(DateTime aujourdhui) {
    // Seule une tâche retenue par le filtre s'affiche : le panneau reste
    // cohérent avec la liste de gauche.
    final tache = _taches
        .where((t) => t.id == _idSelectionne && _filtre.retient(t))
        .firstOrNull;
    if (tache == null) {
      return const Center(child: Text('Sélectionnez une tâche'));
    }
    return DetailTache(
      key: ValueKey(tache.id),
      tache: tache,
      aujourdhui: aujourdhui,
      onBasculer: () => _basculer(tache),
      onModifier: () => _ouvrirFormulaire(initiale: tache),
      onSupprimer: () => _supprimer(tache),
    );
  }
}

/// Une ligne de la liste affichée : un en-tête de groupe ou une tâche.
sealed class _Ligne {
  const _Ligne();
}

final class _EnTete extends _Ligne {
  const _EnTete(this.texte);

  final String texte;
}

final class _LigneTache extends _Ligne {
  const _LigneTache(this.tache);

  final Tache tache;
}
