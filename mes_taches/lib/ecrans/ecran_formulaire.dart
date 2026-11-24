import 'package:material_ui/material_ui.dart';

import '../modele/taches.dart';
import '../modele/validation.dart';

/// Formulaire de création (E1) ou de modification (G1) d'une tâche.
///
/// « Enregistrer » renvoie la nouvelle tâche par `Navigator.pop` ; un retour
/// sans enregistrer renvoie `null` et ne change rien.
class EcranFormulaire extends StatefulWidget {
  const EcranFormulaire({
    super.key,
    required this.identifiant,
    required this.horloge,
    this.initiale,
  });

  /// Identifiant de la tâche construite : un nouvel identifiant fourni par la
  /// liste à la création, celui de [initiale] à la modification.
  final String identifiant;
  final DateTime Function() horloge;

  /// La tâche à modifier, ou `null` pour une création.
  final Tache? initiale;

  @override
  State<EcranFormulaire> createState() => _EcranFormulaireState();
}

/// Les trois formes d'échéance proposées par le sélecteur.
enum _Forme { aucune, date, hebdomadaire }

class _EcranFormulaireState extends State<EcranFormulaire> {
  final _cle = GlobalKey<FormState>();
  final _cleEcheance = GlobalKey<FormFieldState<Echeance>>();
  late final TextEditingController _titre;
  late final TextEditingController _note;
  late Priorite _priorite;

  @override
  void initState() {
    super.initState();
    final initiale = widget.initiale;
    _titre = TextEditingController(text: initiale?.titre ?? '');
    _note = TextEditingController(text: initiale?.note ?? '');
    _priorite = initiale?.priorite ?? Priorite.normale;
  }

  @override
  void dispose() {
    _titre.dispose();
    _note.dispose();
    super.dispose();
  }

  DateTime get _aujourdhui {
    final maintenant = widget.horloge();
    return DateTime(maintenant.year, maintenant.month, maintenant.day);
  }

  /// Ouvre le sélecteur de date ; un choix met à jour le champ d'échéance.
  Future<void> _choisirDate(FormFieldState<Echeance> champ) async {
    final aujourdhui = _aujourdhui;
    final actuelle = switch (champ.value) {
      EcheanceDatee(:final jour) => jour,
      SansEcheance() || EcheanceHebdomadaire() || null => null,
    };
    // Une tâche modifiée peut avoir une échéance déjà passée : le calendrier
    // doit alors pouvoir l'afficher (la validation la refusera si elle change).
    final premiere = actuelle != null && estAvantLeJour(actuelle, aujourdhui)
        ? actuelle
        : aujourdhui;
    final borne = DateTime(aujourdhui.year + 5, 12, 31);
    final date = await showDatePicker(
      context: context,
      initialDate: actuelle ?? aujourdhui,
      firstDate: premiere,
      lastDate: actuelle != null && actuelle.isAfter(borne) ? actuelle : borne,
      currentDate: aujourdhui,
      helpText: "Choisir l'échéance",
    );
    if (!mounted || date == null) return;
    champ.didChange(EcheanceDatee(date));
  }

  void _changerForme(FormFieldState<Echeance> champ, _Forme forme) {
    switch (forme) {
      case _Forme.aucune:
        champ.didChange(const SansEcheance());
      case _Forme.date:
        _choisirDate(champ);
      case _Forme.hebdomadaire:
        champ.didChange(EcheanceHebdomadaire(_aujourdhui.weekday));
    }
  }

  void _enregistrer() {
    // validate() appelle chaque validateur et affiche les messages sous les
    // champs ; le formulaire reste ouvert tant qu'une règle n'est pas tenue.
    if (!_cle.currentState!.validate()) return;
    final tache = Tache(
      id: widget.identifiant,
      titre: _titre.text.trim(),
      priorite: _priorite,
      echeance: _cleEcheance.currentState!.value ?? const SansEcheance(),
      note: noteDepuisSaisie(_note.text),
      faite: widget.initiale?.faite ?? false,
    );
    Navigator.of(context).pop(tache);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initiale == null ? 'Nouvelle tâche' : 'Modifier la tâche',
        ),
      ),
      body: Form(
        key: _cle,
        // Pas de ListView : un champ hors écran serait démonté et ne serait
        // plus validé. Tous les champs restent montés.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titre,
                decoration: const InputDecoration(labelText: 'Titre'),
                validator: validerTitre,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Priorite>(
                initialValue: _priorite,
                decoration: const InputDecoration(labelText: 'Priorité'),
                items: [
                  for (final p in Priorite.values)
                    DropdownMenuItem(value: p, child: Text(p.libelle)),
                ],
                onChanged: (p) => setState(() => _priorite = p ?? _priorite),
              ),
              const SizedBox(height: 16),
              FormField<Echeance>(
                key: _cleEcheance,
                initialValue: widget.initiale?.echeance ?? const SansEcheance(),
                validator: (echeance) => validerEcheance(
                  echeance,
                  aujourdhui: widget.horloge(),
                  origine: widget.initiale?.echeance,
                ),
                builder: _champEcheance,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _note,
                decoration: const InputDecoration(
                  labelText: 'Note (facultative)',
                  alignLabelWithHint: true,
                ),
                validator: validerNote,
                minLines: 3,
                maxLines: 6,
                keyboardType: TextInputType.multiline,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _enregistrer,
                icon: const Icon(Icons.save),
                label: const Text('Enregistrer'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Le champ d'échéance : un sélecteur de forme, puis la date ou le jour.
  /// Son message d'erreur s'affiche dessous, comme pour les autres champs.
  Widget _champEcheance(FormFieldState<Echeance> champ) {
    final echeance = champ.value ?? const SansEcheance();
    final forme = switch (echeance) {
      SansEcheance() => _Forme.aucune,
      EcheanceDatee() => _Forme.date,
      EcheanceHebdomadaire() => _Forme.hebdomadaire,
    };
    return InputDecorator(
      decoration: InputDecoration(
        labelText: 'Échéance',
        errorText: champ.errorText,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<_Forme>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: _Forme.aucune, label: Text('Aucune')),
              ButtonSegment(value: _Forme.date, label: Text('Date')),
              ButtonSegment(value: _Forme.hebdomadaire, label: Text('Hebdo')),
            ],
            selected: {forme},
            onSelectionChanged: (choix) => _changerForme(champ, choix.single),
          ),
          switch (echeance) {
            SansEcheance() => const SizedBox.shrink(),
            EcheanceDatee() => Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Expanded(child: Text(libelleEcheance(echeance))),
                  TextButton(
                    onPressed: () => _choisirDate(champ),
                    child: const Text('Changer'),
                  ),
                ],
              ),
            ),
            EcheanceHebdomadaire(:final jour) => Padding(
              padding: const EdgeInsets.only(top: 8),
              child: DropdownButton<int>(
                value: jour,
                isExpanded: true,
                items: [
                  for (var j = DateTime.monday; j <= DateTime.sunday; j++)
                    DropdownMenuItem(
                      value: j,
                      child: Text('chaque ${nomDuJour(j)}'),
                    ),
                ],
                onChanged: (j) {
                  if (j != null) champ.didChange(EcheanceHebdomadaire(j));
                },
              ),
            ),
          },
        ],
      ),
    );
  }
}
