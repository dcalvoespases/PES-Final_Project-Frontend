import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peskaos_front/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:peskaos_front/features/profile/presentation/bloc/profile_event.dart';
import 'package:peskaos_front/features/profile/presentation/bloc/profile_state.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> currentData;

  const EditProfileScreen({super.key, required this.currentData});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const Color backgroundColor = Color(0xFF38A83F);
  static const Color darkGreen = Color(0xFF1B5E20);

  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  late TextEditingController _nameController;
  late TextEditingController _surnameController;
  late TextEditingController _usernameController;
  late TextEditingController _addressController;
  late TextEditingController _phoneController;
  late TextEditingController _birthDateController;
  late TextEditingController _descriptionController;

  StreamSubscription<ProfileState>? _sub;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentData['name'] ?? '');
    _surnameController = TextEditingController(text: widget.currentData['surname'] ?? '');
    _usernameController = TextEditingController(text: widget.currentData['username'] ?? '');
    _addressController = TextEditingController(text: widget.currentData['address'] ?? '');
    _phoneController = TextEditingController(text: widget.currentData['phone']?.toString() ?? '');
    _birthDateController = TextEditingController(text: widget.currentData['birth_date'] ?? '');
    _descriptionController = TextEditingController(text: widget.currentData['description'] ?? '');

    _sub = context.read<ProfileBloc>().stream.listen((state) {
      // Show saving indicator while updating
      if (state is ProfileUpdating) {
        setState(() => _isSaving = true);
      } else {
        setState(() => _isSaving = false);
      }

      if (state is ProfileUpdated) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Perfil actualizado'), backgroundColor: Colors.green));
        Navigator.pop(context, true);
      }

      if (state is ProfileError) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.red));
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _nameController.dispose();
    _surnameController.dispose();
    _usernameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _birthDateController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) return;

    final Map<String, dynamic> updatedFields = {};
    if (_nameController.text.trim().isNotEmpty) updatedFields['name'] = _nameController.text.trim();
    if (_surnameController.text.trim().isNotEmpty) updatedFields['surname'] = _surnameController.text.trim();
    if (_usernameController.text.trim().isNotEmpty) updatedFields['username'] = _usernameController.text.trim();
    if (_addressController.text.trim().isNotEmpty) updatedFields['address'] = _addressController.text.trim();
    if (_phoneController.text.trim().isNotEmpty) updatedFields['phone'] = int.tryParse(_phoneController.text.trim());
    if (_birthDateController.text.trim().isNotEmpty) updatedFields['birth_date'] = _birthDateController.text.trim();
    if (_descriptionController.text.trim().isNotEmpty) updatedFields['description'] = _descriptionController.text.trim();

    if (updatedFields.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No hay cambios para guardar')));
      return;
    }

    // Dispatch update to ProfileBloc
    context.read<ProfileBloc>().add(UpdateProfileRequested(fields: updatedFields));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
        title: Text('Editar Perfil', style: GoogleFonts.montserrat(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _buildTextField(controller: _nameController, label: 'Nombre', icon: Icons.person_outline),
              const SizedBox(height: 12),
              _buildTextField(controller: _surnameController, label: 'Apellido', icon: Icons.person_outline),
              const SizedBox(height: 12),
              _buildTextField(controller: _usernameController, label: 'Usuario', icon: Icons.alternate_email),
              const SizedBox(height: 12),
              _buildTextField(controller: _addressController, label: 'Dirección', icon: Icons.home),
              const SizedBox(height: 12),
              _buildTextField(controller: _phoneController, label: 'Teléfono', icon: Icons.phone, keyboardType: TextInputType.phone),
              const SizedBox(height: 12),
              _buildDateField(),
              const SizedBox(height: 12),
              _buildTextField(controller: _descriptionController, label: 'Descripción', icon: Icons.note, maxLines: 3),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(backgroundColor: darkGreen),
                  child: _isSaving ? const CircularProgressIndicator(color: Colors.white) : Text(AppLocalizations.of(context)!.save),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({required TextEditingController controller, required String label, required IconData icon, TextInputType? keyboardType, int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        prefixIcon: Icon(icon, color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white30)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white30)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white, width: 2)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red)),
      ),
      validator: (value) {
        if (value != null && value.isNotEmpty && value.length < 2) return 'Valor demasiado corto';
        return null;
      },
    );
  }

  Widget _buildDateField() {
    return TextFormField(
      controller: _birthDateController,
      readOnly: true,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: 'Fecha de nacimiento',
        labelStyle: const TextStyle(color: Colors.white70),
        prefixIcon: const Icon(Icons.cake, color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white30)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white30)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white, width: 2)),
      ),
      onTap: () async {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: _birthDateController.text.isNotEmpty ? DateTime.tryParse(_birthDateController.text) ?? DateTime.now() : DateTime.now(),
          firstDate: DateTime(1900),
          lastDate: DateTime.now(),
        );
        if (picked != null) {
          setState(() {
            _birthDateController.text = picked.toIso8601String().split('T')[0];
          });
        }
      },
      validator: (value) {
        if (value != null && value.isNotEmpty) {
          if (DateTime.tryParse(value) == null) return 'Formato inválido (YYYY-MM-DD)';
        }
        return null;
      },
    );
  }
}
