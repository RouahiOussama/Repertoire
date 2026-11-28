import 'package:flutter/material.dart';
import '../models/contact.dart';

class ContactCard extends StatelessWidget {
  final Contact contact;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ContactCard({
    super.key,
    required this.contact,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final initiale = contact.prenom.isNotEmpty
        ? contact.prenom[0].toUpperCase()
        : (contact.nom.isNotEmpty ? contact.nom[0].toUpperCase() : '?');

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          child: Text(initiale),
        ),
        title: Text(contact.nomComplet),
        subtitle: Text(contact.telephone),
        trailing: (onEdit != null || onDelete != null)
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onEdit != null)
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      tooltip: 'Modifier',
                      onPressed: onEdit,
                    ),
                  if (onDelete != null)
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      tooltip: 'Supprimer',
                      onPressed: onDelete,
                    ),
                ],
              )
            : const Icon(Icons.call),
      ),
    );
  }
}
