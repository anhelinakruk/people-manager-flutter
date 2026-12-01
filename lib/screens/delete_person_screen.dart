import 'package:flutter/material.dart';

import '../data/person_database.dart';
import '../models/person.dart';
import '../widgets/person_card.dart';

class DeletePersonScreen extends StatefulWidget {
  const DeletePersonScreen({super.key, this.database});

  final PersonDatabase? database;

  @override
  State<DeletePersonScreen> createState() => _DeletePersonScreenState();
}

class _DeletePersonScreenState extends State<DeletePersonScreen> {
  List<Person> _people = [];
  bool _isLoading = true;
  bool _isDeleting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPeople();
  }

  Future<void> _loadPeople() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final people = await (widget.database ?? PersonDatabase.instance)
          .getPeople();
      if (!mounted) return;
      setState(() => _people = people);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not load people. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deletePerson(Person person) async {
    if (_isDeleting) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Delete person?'),
        content: Text(
          'Delete ${person.firstName} ${person.lastName} '
          '(record #${person.id})?\n\nThis cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _isDeleting = true);

    try {
      final deleted = await (widget.database ?? PersonDatabase.instance)
          .deletePerson(person.id!);
      if (!mounted) return;

      setState(() => _people.removeWhere((item) => item.id == person.id));
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            deleted > 0 ? 'Person deleted.' : 'Person no longer exists.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not delete person. Please try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: _loadPeople, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    if (_people.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('No people available to delete.'),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _people.length,
      itemBuilder: (context, index) {
        final person = _people[index];
        return PersonCard(
          key: ValueKey(person.id),
          person: person,
          onDelete: () => _deletePerson(person),
          deleteEnabled: !_isDeleting,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delete person'),
        actions: [
          IconButton(
            onPressed: _isLoading || _isDeleting ? null : _loadPeople,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_isDeleting) const LinearProgressIndicator(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }
}
