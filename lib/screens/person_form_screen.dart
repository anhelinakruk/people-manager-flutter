import 'package:flutter/material.dart';

import '../data/person_database.dart';
import '../models/person.dart';

class PersonFormScreen extends StatefulWidget {
  const PersonFormScreen({super.key, this.database, this.person});

  final PersonDatabase? database;
  final Person? person;

  @override
  State<PersonFormScreen> createState() => _PersonFormScreenState();
}

class _PersonFormScreenState extends State<PersonFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _dateController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();

  DateTime? _dateOfBirth;
  bool _isSaving = false;
  String? _saveError;

  bool get _isEditing => widget.person != null;

  @override
  void initState() {
    super.initState();
    final person = widget.person;
    if (person != null) {
      _firstNameController.text = person.firstName;
      _lastNameController.text = person.lastName;
      _dateController.text = person.dateOfBirth;
      _dateOfBirth = DateTime.parse(person.dateOfBirth);
      _phoneController.text = person.phoneNumber;
      _emailController.text = person.email;
      _addressController.text = person.address;
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _dateController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please fill in this field.';
    }
    return null;
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final date = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? today,
      firstDate: DateTime(1900),
      lastDate: today,
      helpText: 'Select date of birth',
    );

    if (date == null || !mounted) {
      return;
    }

    setState(() {
      _dateOfBirth = date;
      _dateController.text =
          '${date.year.toString().padLeft(4, '0')}-'
          '${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')}';
    });
  }

  Future<void> _savePerson() async {
    if (_isSaving || !_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSaving = true;
      _saveError = null;
    });

    final person = Person(
      id: widget.person?.id,
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      dateOfBirth: _dateController.text,
      phoneNumber: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      address: _addressController.text.trim(),
    );

    try {
      final database = widget.database ?? PersonDatabase.instance;
      if (_isEditing) {
        final updated = await database.updatePerson(person);
        if (!mounted) return;
        if (updated == 0) {
          _saveError = 'This person no longer exists.';
          return;
        }
        Navigator.pop(context, true);
        return;
      }

      await database.insertPerson(person);
      if (!mounted) return;

      _formKey.currentState!.reset();
      _firstNameController.clear();
      _lastNameController.clear();
      _dateController.clear();
      _phoneController.clear();
      _emailController.clear();
      _addressController.clear();
      _dateOfBirth = null;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Person saved.')));
    } catch (_) {
      if (!mounted) return;
      _saveError = 'Could not save person. Please try again.';
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit person' : 'Add person')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Personal details'),
                const SizedBox(height: 8),
                const Text('All fields are required.'),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _firstNameController,
                  enabled: !_isSaving,
                  decoration: const InputDecoration(labelText: 'First name'),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: _validateRequired,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _lastNameController,
                  enabled: !_isSaving,
                  decoration: const InputDecoration(labelText: 'Last name'),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: _validateRequired,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _dateController,
                  enabled: !_isSaving,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Date of birth',
                    hintText: 'YYYY-MM-DD',
                    suffixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  onTap: _pickDate,
                  validator: (value) {
                    if (_dateOfBirth == null) {
                      return 'Choose a date of birth.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  enabled: !_isSaving,
                  decoration: const InputDecoration(labelText: 'Phone number'),
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final requiredError = _validateRequired(value);
                    if (requiredError != null) return requiredError;

                    final phone = value!.trim();
                    final digits = phone.replaceAll(RegExp(r'\D'), '');
                    if (!RegExp(r'^\+?[0-9 ()-]+$').hasMatch(phone) ||
                        digits.length < 7 ||
                        digits.length > 15) {
                      return 'Enter a valid phone number (7-15 digits).';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  enabled: !_isSaving,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  validator: (value) {
                    final requiredError = _validateRequired(value);
                    if (requiredError != null) return requiredError;
                    if (!RegExp(
                      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                    ).hasMatch(value!.trim())) {
                      return 'Enter a valid email address.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _addressController,
                  enabled: !_isSaving,
                  decoration: const InputDecoration(labelText: 'Address'),
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 2,
                  maxLines: 3,
                  validator: _validateRequired,
                ),
                const SizedBox(height: 24),
                if (_saveError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      _saveError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                FilledButton.icon(
                  onPressed: _isSaving ? null : _savePerson,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    _isSaving
                        ? 'Saving...'
                        : (_isEditing ? 'Save changes' : 'Save'),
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
