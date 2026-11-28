import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/contact.dart';

String? requis(String? v, [String message = 'Obligatoire']) =>
    (v == null || v.trim().isEmpty) ? message : null;

String? telephone(
  String? v, {
  String emptyMsg = 'Obligatoire',
  String invalidMsg = 'Numéro invalide',
}) =>
    requis(v, emptyMsg) ??
    (RegExp(r'^\+?[0-9 ]{8,15}$').hasMatch(v!.trim()) ? null : invalidMsg);

class AddContactScreen extends StatefulWidget {
  final Contact? contactToEdit;

  const AddContactScreen({super.key, this.contactToEdit});

  @override
  State<AddContactScreen> createState() => _AddState();
}

class _AddState extends State<AddContactScreen> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _nom;
  late final TextEditingController _prenom;
  late final TextEditingController _tel;

  @override
  void initState() {
    super.initState();
    _nom = TextEditingController(text: widget.contactToEdit?.nom ?? '');
    _prenom = TextEditingController(text: widget.contactToEdit?.prenom ?? '');
    _tel = TextEditingController(text: widget.contactToEdit?.telephone ?? '');
  }

  void _valider() {
    if (!_key.currentState!.validate()) return;
    Navigator.pop(
      context,
      Contact(
        id: widget.contactToEdit?.id,
        nom: _nom.text.trim(),
        prenom: _prenom.text.trim(),
        telephone: _tel.text.trim(),
      ),
    );
  }

  @override
  void dispose() {
    _nom.dispose();
    _prenom.dispose();
    _tel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEditing = widget.contactToEdit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing
              ? (l10n?.modifierContact ?? 'Modifier le contact')
              : (l10n?.ajouter ?? 'Ajouter un contact'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.all(20),
          child: Form(
            key: _key,
            child: Column(
              children: [
                TextFormField(
                  controller: _prenom,
                  validator: (v) => requis(v, l10n?.obligatoire ?? 'Obligatoire'),
                  decoration: InputDecoration(
                    labelText: l10n?.prenom ?? 'Prénom',
                    prefixIcon: const Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nom,
                  validator: (v) => requis(v, l10n?.obligatoire ?? 'Obligatoire'),
                  decoration: InputDecoration(
                    labelText: l10n?.nom ?? 'Nom',
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _tel,
                  keyboardType: TextInputType.phone,
                  validator: (v) => telephone(
                    v,
                    emptyMsg: l10n?.obligatoire ?? 'Obligatoire',
                    invalidMsg: l10n?.numeroInvalide ?? 'Numéro invalide',
                  ),
                  decoration: InputDecoration(
                    labelText: l10n?.telephone ?? 'Téléphone',
                    prefixIcon: const Icon(Icons.phone),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _valider,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Text(l10n?.enregistrer ?? 'Enregistrer'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
