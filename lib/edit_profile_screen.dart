import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'features/authentication/presentation/bloc/auth_bloc.dart';
import 'features/authentication/presentation/bloc/auth_event.dart';
import 'features/authentication/presentation/bloc/auth_state.dart';
import 'features/authentication/data/datasources/auth_local_data_source.dart';
import 'core/di/injection_container.dart' as di;

final String? apiIP = dotenv.env['apiIP'];
final String apiURI = 'http://$apiIP:3001/api/users';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> currentData;

  const EditProfileScreen({
    super.key,
    required this.currentData,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const Color backgroundColor = Color(0xFF38A83F);
  static const Color darkGreen = Color(0xFF1B5E20);

  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  String _errorMessage = '';

  // Controllers
  late TextEditingController _nameController;
  late TextEditingController _surnameController;
  late TextEditingController _usernameController;
  late TextEditingController _addressController;
  late TextEditingController _phoneController;
  late TextEditingController _birthDateController;
  late TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    
    // Inicializar controllers con datos actuales
    _nameController = TextEditingController(
      text: widget.currentData['name'] ?? '',
    );
    _surnameController = TextEditingController(
      text: widget.currentData['surname'] ?? '',
    );
    _usernameController = TextEditingController(
      text: widget.currentData['username'] ?? '',
    );
    _addressController = TextEditingController(
      text: widget.currentData['address'] ?? '',
    );
    _phoneController = TextEditingController(
      text: widget.currentData['phone']?.toString() ?? '',
    );
    _birthDateController = TextEditingController(
      text: widget.currentData['birth_date'] ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.currentData['description'] ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _surnameController.dispose();
    _usernameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _birthDateController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorMessage = '';
    });

    try {
      // ✅ Obtener JWT del AuthLocalDataSource
      final authLocalDataSource = di.sl<AuthLocalDataSource>();
      final tokenModel = await authLocalDataSource.getCachedToken();
      
      if (tokenModel == null) {
        throw Exception('No hay sesión activa. Por favor, inicia sesión.');
      }

      // Preparar datos para enviar
      final Map<String, dynamic> updatedFields = {};
      
      if (_nameController.text.trim().isNotEmpty) {
        updatedFields['name'] = _nameController.text.trim();
      }
      if (_surnameController.text.trim().isNotEmpty) {
        updatedFields['surname'] = _surnameController.text.trim();
      }
      if (_usernameController.text.trim().isNotEmpty) {
        updatedFields['username'] = _usernameController.text.trim();
      }
      if (_addressController.text.trim().isNotEmpty) {
        updatedFields['address'] = _addressController.text.trim();
      }
      if (_phoneController.text.trim().isNotEmpty) {
        updatedFields['phone'] = int.tryParse(_phoneController.text.trim());
      }
      if (_birthDateController.text.trim().isNotEmpty) {
        updatedFields['birth_date'] = _birthDateController.text.trim();
      }
      if (_descriptionController.text.trim().isNotEmpty) {
        updatedFields['description'] = _descriptionController.text.trim();
      }

      print('DEBUG: Enviando datos: $updatedFields');

      // ✅ Hacer petición PUT con JWT del backend
      final response = await http.put(
        Uri.parse('$apiURI/me'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${tokenModel.token}', // JWT del backend
        },
        body: jsonEncode(updatedFields),
      );

      print('DEBUG: Response status: ${response.statusCode}');
      print('DEBUG: Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (mounted) {
          // ✅ Refrescar el estado del AuthBloc para cargar perfil actualizado
          context.read<AuthBloc>().add(const CheckAuthStatusRequested());
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Perfil actualitzat correctament'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        }
      } else {
        final responseData = jsonDecode(response.body);
        throw Exception(responseData['message'] ?? 'Error al actualizar');
      }
    } catch (e) {
      print('DEBUG: Error: $e');
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Editar Perfil',
          style: GoogleFonts.montserrat(
            color: Colors.white,
            fontSize: 20,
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
              // Nombre
              _buildTextField(
                controller: _nameController,
                label: 'Nom',
                icon: Icons.person,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El nom és obligatori';
                  }
                  if (value.length < 2) {
                    return 'Mínim 2 caràcters';
                  }
                  if (value.length > 80) {
                    return 'Màxim 80 caràcters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Apellido
              _buildTextField(
                controller: _surnameController,
                label: 'Cognoms',
                icon: Icons.person_outline,
                validator: (value) {
                  if (value != null && value.length > 80) {
                    return 'Màxim 80 caràcters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Username
              _buildTextField(
                controller: _usernameController,
                label: 'Nom d\'usuari',
                icon: Icons.alternate_email,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El nom d\'usuari és obligatori';
                  }
                  if (value.length < 3 || value.length > 30) {
                    return 'Entre 3 i 30 caràcters';
                  }
                  if (!RegExp(r'^[a-zA-Z0-9_.]+$').hasMatch(value)) {
                    return 'Només lletres, números, _ i .';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Dirección
              _buildTextField(
                controller: _addressController,
                label: 'Adreça',
                icon: Icons.location_on_outlined,
                maxLines: 2,
                validator: (value) {
                  if (value != null && value.length > 200) {
                    return 'Màxim 200 caràcters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Teléfono
              _buildTextField(
                controller: _phoneController,
                label: 'Telèfon',
                icon: Icons.phone,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    if (int.tryParse(value) == null) {
                      return 'Només números';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Fecha de nacimiento
              _buildDateField(),
              const SizedBox(height: 16),

              // Descripción
              _buildTextField(
                controller: _descriptionController,
                label: 'Descripció',
                icon: Icons.text_fields,
                maxLines: 4,
                validator: (value) {
                  if (value != null && value.length > 1000) {
                    return 'Màxim 1000 caràcters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Error message
              if (_errorMessage.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red),
                  ),
                  child: Text(
                    _errorMessage,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),

              // Botón guardar
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkGreen,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Guardar Canvis',
                          style: GoogleFonts.montserrat(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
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
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white30),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white30),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildDateField() {
    return TextFormField(
      controller: _birthDateController,
      readOnly: true,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: 'Data de naixement',
        labelStyle: const TextStyle(color: Colors.white70),
        prefixIcon: const Icon(Icons.cake, color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white30),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white30),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white, width: 2),
        ),
      ),
      onTap: () async {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: _birthDateController.text.isNotEmpty
              ? DateTime.tryParse(_birthDateController.text) ?? DateTime.now()
              : DateTime.now(),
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
          if (DateTime.tryParse(value) == null) {
            return 'Format invàlid (YYYY-MM-DD)';
          }
        }
        return null;
      },
    );
  }
}
