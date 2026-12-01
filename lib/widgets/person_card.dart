import 'package:flutter/material.dart';

import '../models/person.dart';

class PersonCard extends StatelessWidget {
  const PersonCard({
    super.key,
    required this.person,
    this.onDelete,
    this.onEdit,
    this.deleteEnabled = true,
  });

  final Person person;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;
  final bool deleteEnabled;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${person.firstName} ${person.lastName}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (onEdit != null)
                  IconButton(
                    onPressed: onEdit,
                    tooltip: 'Edit person',
                    icon: const Icon(Icons.edit_outlined),
                  ),
                if (onDelete != null)
                  IconButton(
                    onPressed: deleteEnabled ? onDelete : null,
                    tooltip: 'Delete person',
                    icon: const Icon(Icons.delete_outline),
                    color: Theme.of(context).colorScheme.error,
                  ),
              ],
            ),
            Text('Record #${person.id}'),
            const SizedBox(height: 12),
            Text('Date of birth: ${person.dateOfBirth}'),
            const SizedBox(height: 4),
            Text('Phone: ${person.phoneNumber}'),
            const SizedBox(height: 4),
            Text('Email: ${person.email}'),
            const SizedBox(height: 4),
            Text('Address: ${person.address}'),
          ],
        ),
      ),
    );
  }
}
