import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../session_manager.dart';
import '../../../authentication/presentation/pages/login_page.dart';
import '../../data/posts_service.dart';
import '../../domain/entities/product.dart';

/// Pantalla para crear o editar un producto
class ProductCreateScreen extends StatefulWidget {
  final Product? productToEdit;

  const ProductCreateScreen({
    super.key,
    this.productToEdit,
  });

  @override
  State<ProductCreateScreen> createState() => _ProductCreateScreenState();
}

class _ProductCreateScreenState extends State<ProductCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _pointsCtrl;
  final _imageCtrl = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;
  bool _isEditing = false;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.productToEdit != null;
    
    if (_isEditing) {
      final product = widget.productToEdit!;
      _titleCtrl = TextEditingController(text: product.title);
      _descCtrl = TextEditingController(text: product.description);
      _pointsCtrl = TextEditingController(text: product.ecoPoints.toString());
    } else {
      _titleCtrl = TextEditingController();
      _descCtrl = TextEditingController();
      _pointsCtrl = TextEditingController();
    }

    // Detectar cambios en los campos
    _titleCtrl.addListener(_onChanged);
    _descCtrl.addListener(_onChanged);
    _pointsCtrl.addListener(_onChanged);
  }

  void _onChanged() {
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
  }

  @override
  void dispose() {
    _titleCtrl.removeListener(_onChanged);
    _descCtrl.removeListener(_onChanged);
    _pointsCtrl.removeListener(_onChanged);
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _pointsCtrl.dispose();
    _imageCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _imageCtrl.text = image.path;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${AppLocalizations.of(context)!.errorSelectingImage}: $e',
            ),
          ),
        );
      }
    }
  }

  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.selectImageSource),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(AppLocalizations.of(context)!.camera),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(AppLocalizations.of(context)!.gallery),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
        ],
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    // Requerir que el usuario esté loggeado para crear posts
    if (!SessionManager.isLoggedIn) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(AppLocalizations.of(context)!.loginRequired),
          content: Text(AppLocalizations.of(context)!.loginToCreateProduct),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
              },
              child: Text(AppLocalizations.of(context)!.login),
            ),
          ],
        ),
      );
      return;
    }

    // Mostrar loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    final title = _titleCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    final points = int.tryParse(_pointsCtrl.text.trim()) ?? 0;

    print('📦 ProductCreateScreen - ${_isEditing ? 'Actualizando' : 'Creando'} producto:');
    print('   Título: $title');
    print('   Descripción: $desc');
    print('   Puntos: $points');
    print('   🖼️ _selectedImage: ${_selectedImage != null ? _selectedImage!.path : "null"}');

    if (_isEditing) {
      // Actualizar producto existente
      debugPrint('\n' + '='*80);
      debugPrint('✏️ ProductCreateScreen - ACTUALIZANDO PRODUCTO');
      debugPrint('='*80);
      final product = widget.productToEdit!;
      debugPrint('📋 Producto original:');
      debugPrint('   ID: ${product.id}');
      debugPrint('   Title: ${product.title}');
      debugPrint('   EcoPoints: ${product.ecoPoints}');
      debugPrint('📝 Nuevos valores:');
      debugPrint('   Title: $title');
      debugPrint('   Description: $desc');
      debugPrint('   Points: $points');
      
      PostsService()
          .updatePost(
            publicationId: product.id,
            title: title,
            description: desc,
            imageFile: _selectedImage,
            ecoPoints: points,
            tradeId: product.tradeId,
          )
          .then((updatedProduct) {
            debugPrint('\n✅ Producto actualizado recibido de PostsService:');
            debugPrint('   ID: ${updatedProduct.id}');
            debugPrint('   Title: ${updatedProduct.title}');
            debugPrint('   Description: ${updatedProduct.description}');
            debugPrint('   EcoPoints: ${updatedProduct.ecoPoints}');
            debugPrint('   ImageURL: ${updatedProduct.imageUrl}');
            debugPrint('🔙 Cerrando diálogo de progreso y retornando producto...');
            debugPrint('='*80 + '\n');
            
            Navigator.of(context).pop(); // close progress
            Navigator.of(context).pop(updatedProduct);
          })
          .catchError((e) {
            debugPrint('\n❌ Error al actualizar producto: $e');
            debugPrint('='*80 + '\n');
            Navigator.of(context).pop(); // close progress
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Error'),
                content: Text(
                  '${AppLocalizations.of(context)!.errorCreatingProduct}: $e',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
          });
    } else {
      // Crear nuevo producto
      PostsService()
          .createPost(
            title: title,
            description: desc,
            imageFile: _selectedImage,
            imageUrl: _selectedImage == null ? null : _imageCtrl.text.trim(),
            ecoPoints: points,
          )
          .then((product) {
            Navigator.of(context).pop(); // close progress
            Navigator.of(context).pop(product);
          })
          .catchError((e) {
            Navigator.of(context).pop(); // close progress
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Error'),
                content: Text(
                  '${AppLocalizations.of(context)!.errorCreatingProduct}: $e',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
          });
    }
  }

  void _onCancel() {
    if (!_hasChanges) {
      Navigator.of(context).pop();
      return;
    }

    // Mostrar diálogo de confirmación si hay cambios
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.cancel),
        content: Text(_isEditing
            ? AppLocalizations.of(context)!.discardChanges
            : AppLocalizations.of(context)!.discardProduct),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(AppLocalizations.of(context)!.discardBtn, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context)!;
    final isEditing = _isEditing;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? appLocalizations.editProduct : appLocalizations.newProduct,
          style: GoogleFonts.montserrat(),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: _onCancel,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: InputDecoration(
                  labelText: appLocalizations.title,
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? appLocalizations.enterTitle
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                decoration: InputDecoration(
                  labelText: appLocalizations.description,
                ),
                minLines: 2,
                maxLines: 4,
                validator: (v) => v == null || v.trim().isEmpty
                    ? appLocalizations.enterDescription
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _pointsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Ecopoints'),
              ),
              const SizedBox(height: 12),
              // Campo de imagen con botón para seleccionar
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _imageCtrl,
                      decoration: InputDecoration(
                        labelText: appLocalizations.imageOptional,
                        hintText: 'URL o ruta de imagen',
                      ),
                      readOnly: true,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.add_photo_alternate),
                    onPressed: _showImageSourceDialog,
                    tooltip: appLocalizations.selectImage,
                  ),
                  if (_selectedImage != null || _imageCtrl.text.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() {
                          _selectedImage = null;
                          _imageCtrl.clear();
                          _hasChanges = true;
                        });
                      },
                      tooltip: appLocalizations.clear,
                    ),
                ],
              ),
              if (_selectedImage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      _selectedImage!,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _onCancel,
                      child: Text(appLocalizations.cancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: Text(appLocalizations.save),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
