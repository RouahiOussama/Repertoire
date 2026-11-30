// =============================================================================
// home_screen.dart : Écran principal (liste, recherche, ajout, édition, suppression)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/contact.dart';
import '../providers/contacts_model.dart';
import '../services/auth_service.dart';
import '../widgets/contact_card.dart';
import 'add_contact_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showErrorDialog(String message) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n?.erreur ?? 'Erreur'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Boîte de confirmation réutilisable (suppression ou déconnexion).
  // Exemple : clique sur le bouton rouge -> retourne true | clique "Annuler" -> retourne false.
  Future<bool?> _confirmAction(String message, String confirmLabel) {
    final l10n = AppLocalizations.of(context);
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n?.confirmation ?? 'Confirmation'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n?.annuler ?? 'Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }

  // Boîte de confirmation avant suppression.
  // Exemple : clique "Supprimer" -> retourne true | clique "Annuler" -> retourne false.
  Future<bool?> _confirmDelete(Contact c) {
    final l10n = AppLocalizations.of(context);
    return _confirmAction(
      '${l10n?.supprimerQuestion ?? 'Voulez-vous supprimer ce contact ?'}\n(${c.nomComplet})',
      l10n?.supprimer ?? 'Supprimer',
    );
  }

  // Exemple : supprime le contact c puis affiche un bandeau "Contact supprimé" en bas de l'écran.
  Future<void> _supprimer(Contact c) async {
    if (c.id == null) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<ContactsModel>().supprimer(c.id!);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n?.contactSupprime ?? 'Contact supprimé')),
      );
    } catch (e) {
      await _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  // Exemple : ouvre AddContactScreen(contactToEdit: c) pré-rempli, récupère "updated" via Navigator.pop(),
  //           puis appelle ContactsModel.modifier(updated) pour sauvegarder en base.
  Future<void> _editer(Contact c) async {
    final updated = await Navigator.push<Contact>(
      context,
      MaterialPageRoute(
        builder: (_) => AddContactScreen(contactToEdit: c),
      ),
    );
    if (updated != null && mounted) {
      try {
        await context.read<ContactsModel>().modifier(updated);
      } catch (e) {
        await _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  // Vide les contacts en mémoire (vider()), efface le JWT (logout()), puis revient à '/login'
  // en supprimant l'historique de navigation ((_) => false).
  Future<void> _deconnexion() async {
    context.read<ContactsModel>().vider();
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  // Demande confirmation quand l'utilisateur clique sur le bouton Déconnexion.
  Future<void> _demanderDeconnexion() async {
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final ok = await _confirmAction(
      isAr ? 'هل تريد تسجيل الخروج؟' : 'Voulez-vous vous déconnecter ?',
      l10n?.deconnexion ?? 'Déconnexion',
    );
    if (ok == true && mounted) {
      await _deconnexion();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // context.watch réactualise l'interface dès qu'un contact est ajouté/modifié/supprimé.
    final m = context.watch<ContactsModel>();
    final themeModel = context.watch<ThemeModel>();
    final visibles = m.visibles;

    // Si le backend a renvoyé 401 (JWT expiré), on déclenche la déconnexion après le rendu.
    if (m.sessionExpiree) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _deconnexion());
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n?.titre ?? 'Liste des Contacts'),
            // Exemple affiché : "3 contacts · FastAPI" (en ligne) ou "3 contacts · SQLite" (hors ligne).
            Text(
              '${l10n?.nb(visibles.length) ?? '${visibles.length} contacts'} · ${m.online ? 'FastAPI' : 'SQLite'}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          // Bouton 🌐 : bascule Français <-> Arabe
          IconButton(
            icon: const Icon(Icons.language),
            tooltip: l10n?.langue ?? 'AR / FR',
            onPressed: () => context.read<ThemeModel>().basculerLangue(),
          ),
          // Bouton 🌙 / ☀ : bascule Thème sombre <-> Thème clair
          IconButton(
            icon: Icon(
              themeModel.mode == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            tooltip: l10n?.themeSombre ?? 'Thème sombre',
            onPressed: () => context.read<ThemeModel>().basculerTheme(),
          ),
          // Bouton Déconnexion
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: l10n?.deconnexion ?? 'Déconnexion',
            onPressed: _demanderDeconnexion,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Barre de recherche : chaque lettre tapée appelle rechercher(v) pour filtrer instantanément.
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 8),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: l10n?.rechercher ?? 'Rechercher un contact...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: m.query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            context.read<ContactsModel>().rechercher('');
                          },
                        )
                      : null,
                ),
                onChanged: (v) => context.read<ContactsModel>().rechercher(v),
              ),
            ),
            if (m.error != null)
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
                child: MaterialBanner(
                  content: Text(m.error!),
                  actions: [
                    TextButton(
                      onPressed: () => context.read<ContactsModel>().charger(),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              ),
            // Affiche 3 états possibles :
            // 1. m.loading == true   -> roue de chargement
            // 2. visibles.isEmpty    -> "Aucun contact trouvé"
            // 3. sinon               -> ListView.builder avec la liste des cartes
            Expanded(
              child: m.loading
                  ? const Center(child: CircularProgressIndicator())
                  : visibles.isEmpty
                      ? Center(
                          child: Text(l10n?.aucunContact ?? 'Aucun contact trouvé'),
                        )
                      : ListView.builder(
                          itemCount: visibles.length,
                          itemBuilder: (ctx, i) {
                            final c = visibles[i];
                            // Dismissible : glisser la carte vers la gauche affiche un fond rouge + poubelle
                            // puis demande confirmation avant d'appeler _supprimer(c).
                            return Dismissible(
                              key: ValueKey(c.id ?? '${c.nomComplet}_${c.telephone}'),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                color: Colors.red,
                                alignment: AlignmentDirectional.centerEnd,
                                padding: const EdgeInsetsDirectional.only(end: 20),
                                child: const Icon(Icons.delete, color: Colors.white),
                              ),
                              confirmDismiss: (_) => _confirmDelete(c),
                              onDismissed: (_) => _supprimer(c),
                              child: ContactCard(
                                contact: c,
                                // Exemple : clic sur la carte de Sami -> ouvre DetailScreen avec arguments: sami.
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  '/detail',
                                  arguments: c,
                                ),
                                onEdit: () => _editer(c),
                                onDelete: () async {
                                  final ok = await _confirmDelete(c);
                                  if (ok == true && mounted) {
                                    await _supprimer(c);
                                  }
                                },
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
      // Bouton "+" : ouvre '/add' puis attend le nouveau Contact renvoyé par Navigator.pop().
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final c = await Navigator.pushNamed(context, '/add');
          if (c is Contact && context.mounted) {
            try {
              await context.read<ContactsModel>().ajouter(c);
            } catch (e) {
              await _showErrorDialog(
                e.toString().replaceFirst('Exception: ', ''),
              );
            }
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
