import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peskaos_front/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:peskaos_front/features/profile/presentation/bloc/profile_event.dart';
import 'package:peskaos_front/features/profile/presentation/bloc/profile_state.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';
import 'package:peskaos_front/Home/home_screen.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> currentData;
  final bool isFirstTimeSetup;

  const EditProfileScreen({
    required this.currentData,
    this.isFirstTimeSetup = false,
    super.key,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color darkGreen = Color(0xFF1B5E20);
  static const Color logoColor = Color(0xFF4E8138);
  static const Color boxColor = Color(0xFF639D4A);
  static const Color darkColor = Color(0xFF14240F);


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

  /// Convierte DateTime a formato DD-MM-YYYY
  String _formatDateDDMMYYYY(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';
  }

  /// Parsea string en formato DD-MM-YYYY a DateTime
  DateTime? _parseDateDDMMYYYY(String dateString) {
    try {
      final parts = dateString.split('-');
      if (parts.length != 3) return null;
      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final year = int.parse(parts[2]);
      return DateTime(year, month, day);
    } catch (e) {
      return null;
    }
  }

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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.updatedProfile, style: const TextStyle(fontWeight: FontWeight.w600)),
            backgroundColor: logoColor,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.only(
              bottom: 5,
              left: 10,
              right: 10,
            ),
          ),
        );
        
        if (widget.isFirstTimeSetup) {
          // Navigate to home and clear navigation stack
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
            (route) => false,
          );
        } else {
          // Just go back to profile screen
          Navigator.pop(context, true);
        }
      }

      if (state is ProfileError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.message, style: const TextStyle(fontWeight: FontWeight.w600)),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.only(
              bottom: 10,
              left: 10,
              right: 10,
            ),
          ),
        );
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

  /// Convierte de formato DD-MM-YYYY a YYYY-MM-DD para enviar al servidor
  String _convertDateToServerFormat(String dateString) {
    try {
      if (dateString.isEmpty) return '';
      final parts = dateString.split('-');
      if (parts.length != 3) return dateString;
      final day = parts[0];
      final month = parts[1];
      final year = parts[2];
      return '$year-$month-$day'; // Convertir a YYYY-MM-DD
    } catch (e) {
      return dateString;
    }
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) return;

    final Map<String, dynamic> updatedFields = {};
    if (_nameController.text.trim().isNotEmpty) updatedFields['name'] = _nameController.text.trim();
    if (_surnameController.text.trim().isNotEmpty) updatedFields['surname'] = _surnameController.text.trim();
    if (_usernameController.text.trim().isNotEmpty) updatedFields['username'] = _usernameController.text.trim();
    if (_addressController.text.trim().isNotEmpty) updatedFields['address'] = _addressController.text.trim();
    if (_phoneController.text.trim().isNotEmpty) updatedFields['phone'] = _phoneController.text.trim();
    if (_birthDateController.text.trim().isNotEmpty) updatedFields['birth_date'] = _convertDateToServerFormat(_birthDateController.text.trim());
    // Allow clearing the description: send an empty string if the user removed it.
    final currentDesc = (widget.currentData['description'] ?? '').toString().trim();
    final newDesc = _descriptionController.text.trim();
    if (newDesc != currentDesc) updatedFields['description'] = newDesc;

    if (updatedFields.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hay cambios para guardar', style: TextStyle(fontWeight: FontWeight.w600)),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.only(
            bottom: 10,
            left: 10,
            right: 10,
          ),
        ),
      );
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
        leading: widget.isFirstTimeSetup
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back, color: logoColor, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
        automaticallyImplyLeading: !widget.isFirstTimeSetup,
        title: Text(
          widget.isFirstTimeSetup
              ? AppLocalizations.of(context)!.completeProfile
              : AppLocalizations.of(context)!.editProfile,
          style: GoogleFonts.montserrat(
            color: logoColor,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _buildTextField(controller: _nameController, label: AppLocalizations.of(context)!.labelName, icon: Icons.person_outline),
              const SizedBox(height: 12),
              _buildTextField(controller: _surnameController, label: AppLocalizations.of(context)!.labelSurname, icon: Icons.person_outline),
              const SizedBox(height: 12),
              _buildTextField(controller: _usernameController, label: AppLocalizations.of(context)!.usernameHint, icon: Icons.alternate_email),
              const SizedBox(height: 12),
              _buildTextField(controller: _addressController, label: AppLocalizations.of(context)!.labelAddress, icon: Icons.home),
              const SizedBox(height: 12),
              _buildTextField(controller: _phoneController, label: AppLocalizations.of(context)!.labelPhone, icon: Icons.phone, keyboardType: TextInputType.phone),
              const SizedBox(height: 12),
              _buildDateField(),
              const SizedBox(height: 12),
              _buildTextField(controller: _descriptionController, label: AppLocalizations.of(context)!.labelDescription, icon: Icons.note, maxLines: 3),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkGreen, 
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSaving ? const CircularProgressIndicator() 
                  : Text(AppLocalizations.of(context)!.save,
                        style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.w600),),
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
      style: const TextStyle(color: darkColor, fontWeight: FontWeight.w600, fontSize: 17),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: darkColor, fontWeight: FontWeight.w600),
        prefixIcon: Icon(icon, color: darkColor),
        filled: true,
        fillColor: logoColor.withValues(alpha: 0.1),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: boxColor)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: boxColor)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: logoColor, width: 2)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red)),
      ),
      validator: (value) {
        if (value != null && value.isNotEmpty && value.length < 2) return AppLocalizations.of(context)!.tooShort;
        return null;
      },
    );
  }

  Widget _buildDateField() {
    return TextFormField(
      controller: _birthDateController,
      readOnly: true,
      style: const TextStyle(color: darkColor, fontWeight: FontWeight.w600, fontSize: 17),
      decoration: InputDecoration(
        labelText: AppLocalizations.of(context)!.labelBirthdate,
        labelStyle: const TextStyle(color: darkColor, fontWeight: FontWeight.w600),
        prefixIcon: const Icon(Icons.cake, color: darkColor),
        filled: true,
        fillColor: logoColor.withOpacity(0.1),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: boxColor)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: boxColor)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: logoColor, width: 2)),
      ),
      onTap: () async {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: _birthDateController.text.isNotEmpty ? _parseDateDDMMYYYY(_birthDateController.text) ?? DateTime.now() : DateTime.now(),
          firstDate: DateTime(1900),
          lastDate: DateTime.now(),
        );
        if (picked != null) {
          setState(() {
            _birthDateController.text = _formatDateDDMMYYYY(picked);
          });
        }
      },
      validator: (value) {
        if (value != null && value.isNotEmpty) {
          if (_parseDateDDMMYYYY(value) == null) return 'Formato inválido (DD-MM-YYYY)';
        }
        return null;
      },
    );
  }
}
