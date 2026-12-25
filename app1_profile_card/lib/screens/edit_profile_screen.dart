import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/student.dart';
import '../utils/validators.dart';
import '../widgets/student_photo.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.student});

  final Student student;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.student.fullName);
  late final _matric = TextEditingController(text: widget.student.matricNumber);
  late final _department = TextEditingController(
    text: widget.student.department,
  );
  late final _level = TextEditingController(text: widget.student.level);
  late final _bio = TextEditingController(text: widget.student.bio);
  late final _email = TextEditingController(text: widget.student.email);
  late final _phone = TextEditingController(text: widget.student.phone);
  late final _github = TextEditingController(text: widget.student.github);
  late Uint8List? _photo = widget.student.photo;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _matric,
      _department,
      _level,
      _bio,
      _email,
      _phone,
      _github,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (mounted) setState(() => _photo = bytes);
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('That photo could not be opened')),
      );
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Student(
        fullName: _name.text.trim(),
        matricNumber: _matric.text.trim().toUpperCase(),
        department: _department.text.trim(),
        level: _level.text.trim(),
        bio: _bio.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        github: Validators.githubName(_github.text),
        photo: _photo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit profile'),
        actions: [
          TextButton(onPressed: _save, child: const Text('Save')),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildPhotoRow(),
                    const SizedBox(height: 28),
                    _ProfileField('Full name', _name, maxLength: 50),
                    _ProfileField(
                      'Matric number',
                      _matric,
                      maxLength: 20,
                      validator: Validators.matricNumber,
                    ),
                    _ProfileField('Department', _department),
                    _ProfileField('Level', _level, maxLength: 20),
                    _ProfileField('Bio', _bio, maxLines: 4, maxLength: 300),
                    _ProfileField(
                      'Email',
                      _email,
                      validator: Validators.email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    _ProfileField(
                      'Phone',
                      _phone,
                      validator: Validators.phone,
                      keyboardType: TextInputType.phone,
                    ),
                    _ProfileField(
                      'GitHub',
                      _github,
                      validator: Validators.github,
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: _save,
                      child: const Text('Save profile'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoRow() {
    return Row(
      children: [
        StudentPhoto(
          photo: _photo,
          initials: widget.student.initials,
          radius: 44,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Wrap(
            spacing: 8,
            children: [
              OutlinedButton(
                onPressed: _pickPhoto,
                child: Text(_photo == null ? 'Add photo' : 'Change photo'),
              ),
              if (_photo != null)
                TextButton(
                  onPressed: () => setState(() => _photo = null),
                  child: const Text('Remove'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileField extends StatelessWidget {
  const _ProfileField(
    this.label,
    this.controller, {
    this.validator = Validators.required,
    this.keyboardType,
    this.maxLines = 1,
    this.maxLength = 80,
  });

  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final TextInputType? keyboardType;
  final int maxLines;
  final int maxLength;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        key: Key(label),
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        minLines: 1,
        maxLines: maxLines,
        inputFormatters: [LengthLimitingTextInputFormatter(maxLength)],
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
