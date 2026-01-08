import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../data/rewards_publish_service.dart';
import '../../domain/entities/reward.dart';
import '../../../authentication/data/datasources/auth_local_data_source.dart';
import '../../../../l10n/app_localizations.dart';

class RewardEditPage extends StatefulWidget {
  final Reward? reward;

  const RewardEditPage({
    Key? key,
    this.reward,
  }) : super(key: key);

  @override
  State<RewardEditPage> createState() => _RewardEditPageState();
}

class _RewardEditPageState extends State<RewardEditPage> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _contentController;
  late TextEditingController _pointsController;
  
  File? _selectedImageFile;
  bool _isLoading = false;
  RewardsPublishService? _rewardsPublishService;

  bool get _isEditMode => widget.reward != null;

  @override
  void initState() {
    super.initState();
    
    debugPrint('');
    debugPrint('═══════════════════════════════════════════════════════════');
    debugPrint('📝 REWARD ${_isEditMode ? 'EDIT' : 'CREATE'} PAGE - INICIANDO');
    debugPrint('═══════════════════════════════════════════════════════════');
    
    if (_isEditMode) {
      debugPrint('🔍 Modo: EDITAR');
      debugPrint('   Reward ID: ${widget.reward!.id}');
      debugPrint('   Nombre: ${widget.reward!.name}');
      debugPrint('   EcoPoints: ${widget.reward!.ecoPoints}');
    } else {
      debugPrint('🔍 Modo: CREAR NUEVA RECOMPENSA');
    }
    
    _titleController = TextEditingController(
      text: _isEditMode ? widget.reward!.name : '',
    );
    _descriptionController = TextEditingController(
      text: _isEditMode ? widget.reward!.description : '',
    );
    _contentController = TextEditingController(
      text: _isEditMode ? (widget.reward!.content ?? '') : '',
    );
    _pointsController = TextEditingController(
      text: _isEditMode ? widget.reward!.ecoPoints.toString() : '',
    );
    
    _initializeService();
  }

  Future<void> _initializeService() async {
    debugPrint('');
    debugPrint('🔧 Inicializando RewardsPublishService...');
    
    try {
      const secureStorage = FlutterSecureStorage();
      final storedToken = await secureStorage.read(key: 'auth_token');
      debugPrint('   📋 Token en FlutterSecureStorage: ${storedToken != null ? 'SÍ (${storedToken.substring(0, 20)}...)' : 'NO'}');
      
      final authLocalDataSource = AuthLocalDataSourceImpl(
        secureStorage: secureStorage,
      );
      
      setState(() {
        _rewardsPublishService = RewardsPublishService(
          authLocalDataSource: authLocalDataSource,
        );
      });
      
      debugPrint('   ✅ RewardsPublishService inicializado correctamente');
      debugPrint('═══════════════════════════════════════════════════════════');
    } catch (e, stackTrace) {
      debugPrint('   ❌ Error al inicializar servicio: $e');
      debugPrint('   Stack trace: $stackTrace');
      debugPrint('═══════════════════════════════════════════════════════════');
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _contentController.dispose();
    _pointsController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    debugPrint('');
    debugPrint('📸 Seleccionando imagen...');
    
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (pickedFile != null) {
      setState(() {
        _selectedImageFile = File(pickedFile.path);
      });
      debugPrint('   ✅ Imagen seleccionada: ${_selectedImageFile!.path}');
      debugPrint('   📦 Tamaño: ${await _selectedImageFile!.length()} bytes');
    } else {
      debugPrint('   ⚠️ Selección de imagen cancelada');
    }
  }

  Future<void> _saveReward() async {
    final l10n = AppLocalizations.of(context)!;
    
    debugPrint('');
    debugPrint('═══════════════════════════════════════════════════════════');
    debugPrint('💾 GUARDANDO REWARD (${_isEditMode ? 'ACTUALIZAR' : 'CREAR'})');
    debugPrint('═══════════════════════════════════════════════════════════');
    
    if (_rewardsPublishService == null) {
      debugPrint('❌ Servicio no inicializado');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorServiceNotInitialized)),
      );
      return;
    }
    debugPrint('✅ Servicio disponible');

    debugPrint('');
    debugPrint('📋 Validando campos:');
    debugPrint('   Título: "${_titleController.text.trim()}" ${_titleController.text.trim().isEmpty ? '❌ VACÍO' : '✅'}');
    debugPrint('   Descripción: "${_descriptionController.text.trim()}" ${_descriptionController.text.trim().isEmpty ? '❌ VACÍO' : '✅'}');
    debugPrint('   Contenido: "${_contentController.text.trim()}" ${_contentController.text.trim().isEmpty ? '❌ VACÍO' : '✅'}');
    debugPrint('   Points: "${_pointsController.text.trim()}" ${_pointsController.text.trim().isEmpty ? '❌ VACÍO' : '✅'}');
    
    if (_titleController.text.trim().isEmpty ||
        _descriptionController.text.trim().isEmpty ||
        _contentController.text.trim().isEmpty ||
        _pointsController.text.trim().isEmpty) {
      debugPrint('❌ Campos vacíos detectados');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorCompletFields)),
      );
      return;
    }

    final points = int.tryParse(_pointsController.text);
    debugPrint('   Points parseados: $points');
    
    if (points == null || ![500, 1000, 2000, 5000].contains(points)) {
      debugPrint('❌ EcoPoints inválidos: $points');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorInvalidEcoPoints)),
      );
      return;
    }
    debugPrint('✅ Todos los campos válidos');

    if (!_isEditMode && _selectedImageFile == null) {
      debugPrint('❌ No hay imagen seleccionada (requerida para crear)');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorSelectImage)),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      debugPrint('');
      debugPrint('🚀 Ejecutando operación...');
      
      if (_isEditMode) {
        debugPrint('📝 MODO EDITAR');
        debugPrint('   Reward ID: ${widget.reward!.id}');
        debugPrint('   Título: ${_titleController.text.trim()}');
        debugPrint('   Descripción: ${_descriptionController.text.trim()}');
        debugPrint('   Contenido: ${_contentController.text.trim()}');
        debugPrint('   Points: $points');
        debugPrint('   Imagen nueva: ${_selectedImageFile != null ? 'SÍ (${_selectedImageFile!.path})' : 'NO'}');
        debugPrint('   Imagen existente: ${widget.reward!.imageUrls.isNotEmpty ? widget.reward!.imageUrls.first : 'NO'}');
        
        await _rewardsPublishService!.updateReward(
          rewardId: widget.reward!.id,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          content: _contentController.text.trim(),
          pointsPrice: points,
          existingImageUrl: widget.reward!.imageUrls.isNotEmpty 
              ? widget.reward!.imageUrls.first 
              : null,
          imageFile: _selectedImageFile,
        );
        
        debugPrint('✅ Reward actualizado correctamente');
      } else {
        debugPrint('📝 MODO CREAR');
        debugPrint('   Título: ${_titleController.text.trim()}');
        debugPrint('   Descripción: ${_descriptionController.text.trim()}');
        debugPrint('   Contenido: ${_contentController.text.trim()}');
        debugPrint('   Points: $points');
        debugPrint('   Imagen: ${_selectedImageFile!.path}');
        
        await _rewardsPublishService!.createReward(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          content: _contentController.text.trim(),
          pointsPrice: points,
          imageFile: _selectedImageFile!,
        );
        
        debugPrint('✅ Reward creado correctamente');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditMode 
                ? l10n.rewardUpdatedSuccess
                : l10n.rewardCreatedSuccess),
            backgroundColor: const Color(0xFF38A83F),
            duration: const Duration(seconds: 2),
          ),
        );
        debugPrint('🎉 Operación completada, cerrando pantalla...');
        debugPrint('═══════════════════════════════════════════════════════════');
        Navigator.pop(context, true);
      }
    } catch (e, stackTrace) {
      debugPrint('');
      debugPrint('❌ ERROR EN LA OPERACIÓN:');
      debugPrint('   Error: $e');
      debugPrint('   Stack trace:');
      debugPrint('$stackTrace');
      debugPrint('═══════════════════════════════════════════════════════════');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ ${e.toString().replaceAll('Exception: ', '')}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(
          _isEditMode ? l10n.editReward : l10n.createReward,
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 16),
            
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.rewardImage,
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),

                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      width: double.infinity,
                      height: 200,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.grey[300]!,
                          width: 2,
                        ),
                      ),
                      child: _selectedImageFile != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(
                                _selectedImageFile!,
                                fit: BoxFit.cover,
                              ),
                            )
                          : (_isEditMode && widget.reward!.imageUrls.isNotEmpty)
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(
                                    widget.reward!.imageUrls.first,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return _buildImagePlaceholder();
                                    },
                                  ),
                                )
                              : _buildImagePlaceholder(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    l10n.rewardInformation,
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: _titleController,
                    label: l10n.rewardTitle,
                    hint: l10n.rewardTitleHint,
                    icon: Icons.title,
                  ),
                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: _descriptionController,
                    label: l10n.rewardDescription,
                    hint: l10n.rewardDescriptionHint,
                    icon: Icons.description,
                  ),
                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: _contentController,
                    label: l10n.rewardDetails,
                    hint: l10n.rewardDetailsHint,
                    icon: Icons.info_outline,
                    maxLines: 4,
                  ),
                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: _pointsController,
                    label: l10n.rewardEcoPoints,
                    hint: l10n.rewardEcoPointsHint,
                    icon: Icons.eco,
                    keyboardType: TextInputType.number,
                    suffix: Text(
                      'pts',
                      style: GoogleFonts.montserrat(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : () {
                        debugPrint('🔙 Cancelando operación...');
                        Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: Colors.grey[400]!),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        l10n.cancel,
                        style: GoogleFonts.montserrat(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveReward,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF38A83F),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              _isEditMode ? l10n.save : l10n.create,
                              style: GoogleFonts.montserrat(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate_outlined,
          size: 48,
          color: Colors.grey[400],
        ),
        const SizedBox(height: 8),
        Text(
          AppLocalizations.of(context)!.selectImagePlaceholder,
          style: GoogleFonts.montserrat(
            color: Colors.grey[600],
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFF38A83F)),
        suffixIcon: suffix != null ? Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Center(
            widthFactor: 0.0,
            child: suffix,
          ),
        ) : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFF38A83F),
            width: 2,
          ),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }
}