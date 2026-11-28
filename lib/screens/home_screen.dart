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

  Future<bool?> _confirmDelete(Contact c) {
    final l10n = AppLocalizations.of(context);
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n?.confirmation ?? 'Confirmation'),
        content: Text('${l10n?.supprimerQuestion ?? 'Voulez-vous supprimer ce contact ?'}\n(${c.nomComplet})'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n?.annuler ?? 'Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n?.supprimer ?? 'Supprimer'),
          ),
        ],
      ),
    );
  }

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

  Future<void> _deconnexion() async {
    context.read<ContactsModel>().vider();
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final m = context.watch<ContactsModel>();
    final themeModel = context.watch<ThemeModel>();
    final visibles = m.visibles;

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
            Text(
              '${l10n?.nb(visibles.length) ?? '${visibles.length} contacts'} · ${m.online ? 'FastAPI' : 'SQLite'}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            tooltip: l10n?.langue ?? 'AR / FR',
            onPressed: () => context.read<ThemeModel>().basculerLangue(),
          ),
          IconButton(
            icon: Icon(
              themeModel.mode == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            tooltip: l10n?.themeSombre ?? 'Thème sombre',
            onPressed: () => context.read<ThemeModel>().basculerTheme(),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: l10n?.deconnexion ?? 'Déconnexion',
            onPressed: _deconnexion,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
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
