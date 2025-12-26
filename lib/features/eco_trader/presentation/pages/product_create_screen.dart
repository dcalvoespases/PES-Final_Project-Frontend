import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../session_manager.dart';
import '../../../authentication/presentation/pages/login_page.dart';
import '../../data/posts_service.dart';

/// Pantalla para crear un nuevo producto (placeholder local)
class ProductCreateScreen extends StatefulWidget {
  const ProductCreateScreen({super.key});

  @override
  State<ProductCreateScreen> createState() => _ProductCreateScreenState();
}

class _ProductCreateScreenState extends State<ProductCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _pointsCtrl = TextEditingController();
  final _imageCtrl = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;

  @override
  void dispose() {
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

    // Enviar al backend si es posible
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    final title = _titleCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    final points = int.tryParse(_pointsCtrl.text.trim()) ?? 0;

    print('📦 ProductCreateScreen - Creando producto:');
    print('   Título: $title');
    print('   Descripción: $desc');
    print('   Puntos: $points');
    print(
      '   🖼️ _selectedImage: ${_selectedImage != null ? _selectedImage!.path : "null"}',
    );
    print('   🖼️ _imageCtrl.text: ${_imageCtrl.text}');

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.newProduct,
          style: GoogleFonts.montserrat(),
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
                  labelText: AppLocalizations.of(context)!.title,
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? AppLocalizations.of(context)!.enterTitle
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.description,
                ),
                minLines: 2,
                maxLines: 4,
                validator: (v) => v == null || v.trim().isEmpty
                    ? AppLocalizations.of(context)!.enterDescription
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
                        labelText: AppLocalizations.of(context)!.imageOptional,
                        hintText: 'URL o ruta de imagen',
                      ),
                      readOnly: true,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.add_photo_alternate),
                    onPressed: _showImageSourceDialog,
                    tooltip: AppLocalizations.of(context)!.selectImage,
                  ),
                  if (_selectedImage != null || _imageCtrl.text.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() {
                          _selectedImage = null;
                          _imageCtrl.clear();
                        });
                      },
                      tooltip: AppLocalizations.of(context)!.clear,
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
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(AppLocalizations.of(context)!.createProd),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
