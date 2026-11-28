import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/contact.dart';

class DetailScreen extends StatelessWidget {
  final Contact? contact;

  const DetailScreen({super.key, this.contact});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final arg = ModalRoute.of(context)?.settings.arguments;
    final c = contact ?? (arg is Contact ? arg : const Contact.anonyme());

    final initiale = c.prenom.isNotEmpty
        ? c.prenom[0].toUpperCase()
        : (c.nom.isNotEmpty ? c.nom[0].toUpperCase() : '?');

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.detail ?? 'Détail'),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 48,
                  child: Text(
                    initiale,
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  c.nomComplet,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  c.telephone,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: 220,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${l10n?.appeler ?? 'Appeler'} : ${c.telephone}')),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.call),
                    label: Text(l10n?.appeler ?? 'Appeler'),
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
