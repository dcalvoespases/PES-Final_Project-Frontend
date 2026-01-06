import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/posts_service.dart';
import '../../domain/entities/product.dart';

class ProductCreateScreen extends StatefulWidget {
  final bool isEditing;
  final Product? product;

  const ProductCreateScreen({super.key, this.isEditing = false, this.product});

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
  bool _isLoading = false;
  String _selectedItemState = 'New'; // Valores: New, Little_used, Widely_used, Bad_condition
  bool _removeExistingImage = false;

  @override
  void initState() {
    super.initState();
    print(
      '🛠️ [Log] Inicializando Formulario. Modo edición: ${widget.isEditing}',
    );

    // Inicializamos controladores con valores del producto si estamos editando
    if (widget.isEditing && widget.product != null) {
      _titleCtrl = TextEditingController(text: widget.product!.title);
      _descCtrl = TextEditingController(text: widget.product!.description);
      _pointsCtrl = TextEditingController(
        text: widget.product!.price?.toString() ?? '0',
      );
      // Convertir itemState de lowercase a formato backend (New, Little_used, etc.)
      _selectedItemState = _normalizeItemStateToBackend(widget.product!.itemState);
    } else {
      _titleCtrl = TextEditingController();
      _descCtrl = TextEditingController();
      _pointsCtrl = TextEditingController();
      _selectedItemState = 'New';
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _pointsCtrl.dispose();
    _imageCtrl.dispose();
    super.dispose();
  }

  /// Convierte itemState de formato frontend (lowercase) a formato backend
  String _normalizeItemStateToBackend(String state) {
    switch (state.toLowerCase()) {
      case 'new':
        return 'New';
      case 'little_used':
        return 'Little_used';
      case 'widely_used':
        return 'Widely_used';
      case 'bad_condition':
        return 'Bad_condition';
      default:
        return 'New';
    }
  }

  /// Obtiene el label traducido para cada itemState
  String _getItemStateLabel(String state) {
    switch (state) {
      case 'New':
        return 'New';
      case 'Little_used':
        return 'Little Used';
      case 'Widely_used':
        return 'Widely Used';
      case 'Bad_condition':
        return 'Bad Condition';
      default:
        return 'New';
    }
  }

  Future<void> _pickImage() async {
    final appLocalizations = AppLocalizations.of(context)!;

    // Mostrar diálogo para elegir entre cámara y galería
    final ImageSource? source = await showDialog<ImageSource>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(appLocalizations.selectImageSource),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFF4E8138)),
                title: Text(appLocalizations.camera),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library,
                  color: Color(0xFF4E8138),
                ),
                title: Text(appLocalizations.gallery),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );

    if (source == null) return; // Usuario canceló

    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _imageCtrl.text = image.name;
        });
        print(
          '📸 [Log] Imagen cargada desde ${source == ImageSource.camera ? "cámara" : "galería"}: ${image.path}',
        );
      }
    } catch (e) {
      print('❌ Error al seleccionar imagen: $e');
      _showErrorSnackBar('${appLocalizations.errorSelectingImage}: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      print('⚠️ [Log] Validación fallida en los campos');
      return;
    }

    setState(() => _isLoading = true);
    final postsService = PostsService();
    dynamic result;

    try {
      if (widget.isEditing && widget.product != null) {
        print('🚀 [Log] Editando producto ID: ${widget.product!.id}');
        print('📝 Datos a enviar:');
        print(
          '   - TradeID/PublicationID: ${widget.product!.tradeId ?? widget.product!.id}',
        );
        print('   - Title: ${_titleCtrl.text.trim()}');
        print('   - Description: ${_descCtrl.text.trim()}');
        print('   - PointsPrice: ${int.tryParse(_pointsCtrl.text)}');
        print(
          '   - Image: ${_selectedImage != null ? _selectedImage!.path : "sin cambios"}',
        );

        // Usamos tradeId si existe, si no el ID de publicación
        final targetId = widget.product!.tradeId ?? widget.product!.id;

        // Parsear el precio - solo enviar si hay un valor válido
        final newPrice = int.tryParse(_pointsCtrl.text);

        result = await postsService.updateTradeContent(
          tradeId: targetId,
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          pointsPrice: newPrice,
          imageFile: _selectedImage,
          removeImage: _selectedImage == null && _removeExistingImage,
        );

        print('📦 Resultado de updateTradeContent:');
        print('   - Tipo: ${result.runtimeType}');
        if (result is Product) {
          print('   - ID: ${result.id}');
          print('   - Title: ${result.title}');
          print('   - TraderID: ${result.traderId}');
          print('   - Price: ${result.price}');
          print('   - ImageURL: ${result.imageUrl}');
        } else if (result == null) {
          print('   ⚠️ El backend no devolvió el producto actualizado');
        }
      } else {
        print('🚀 [Log] Creando nuevo producto');
        print('📝 Datos a enviar:');
        print('   - Title: ${_titleCtrl.text.trim()}');
        print('   - Description: ${_descCtrl.text.trim()}');
        print('   - Price: ${int.tryParse(_pointsCtrl.text) ?? 0}');
        print(
          '   - Image: ${_selectedImage != null ? _selectedImage!.path : "sin imagen"}',
        );

        result = await postsService.createPost(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          price: int.tryParse(_pointsCtrl.text) ?? 0,
          imageFile: _selectedImage,
          itemState: _selectedItemState,
        );

        print('📦 Resultado de createPost:');
        print('   - Tipo: ${result.runtimeType}');
        if (result is Product) {
          print('   - ID: ${result.id}');
          print('   - Title: ${result.title}');
          print('   - TraderID: ${result.traderId}');
          print('   - Price: ${result.price}');
          print('   - ImageURL: ${result.imageUrl}');
        }
      }

      // El éxito se determina si el resultado no es nulo y no es un booleano falso
      final bool success = result != null && result != false;

      if (success) {
        print('✅ [Log] Operación finalizada con éxito');
        // Retornar el producto creado/editado para que ecotrader_screen pueda procesarlo
        if (mounted) Navigator.pop(context, result);
      } else {
        print('❌ [Log] El servidor rechazó la operación');
        final l10n = AppLocalizations.of(context)!;
        _showErrorSnackBar(
          l10n.serverProblemTryAgain,
        );
      }
    } catch (e) {
      print('🚨 [Log] Excepción en submit: $e');
      _showErrorSnackBar('Error crítico: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onCancel() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing
              ? appLocalizations.editProduct
              : appLocalizations.newProduct,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF4E8138),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF4E8138)),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- TÍTULO ---
                      Text(
                        appLocalizations.title,
                        style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _titleCtrl,
                        decoration: InputDecoration(
                          hintText: appLocalizations.title,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (v) =>
                            v!.isEmpty ? appLocalizations.enterTitle : null,
                      ),
                      const SizedBox(height: 20),
                      if (widget.isEditing && _selectedImage == null) ...[
                        Row(
                          children: [
                            Checkbox(
                              value: _removeExistingImage,
                              onChanged: (v) {
                                setState(() => _removeExistingImage = v ?? false);
                                if (_removeExistingImage) {
                                  print('🗑️ [Log] Solicitado eliminar imagen actual del trade');
                                }
                              },
                            ),
                            Text(
                              appLocalizations.deleteImage,
                              style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],

                      // --- DESCRIPCIÓN ---
                      Text(
                        appLocalizations.description,
                        style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _descCtrl,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: appLocalizations.description,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // --- PUNTOS ---
                      Text(
                        'EcoPoints',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [5, 10, 25, 50].map((value) {
                          final isSelected = _pointsCtrl.text == value.toString();
                          return ChoiceChip(
                            label: Text(
                              '$value EP',
                              style: GoogleFonts.poppins(
                                color: isSelected ? Colors.white : Colors.black87,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _pointsCtrl.text = value.toString();
                              });
                            },
                            selectedColor: const Color(0xFF4E8138),
                            backgroundColor: Colors.grey[200],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: BorderSide(
                                color: isSelected ? const Color(0xFF4E8138) : Colors.transparent,
                              ),
                            ),
                            showCheckmark: false,
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      // --- ESTADO DEL PRODUCTO ---
                      if (!widget.isEditing)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              appLocalizations.productCondition,
                              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _selectedItemState,
                                  isExpanded: true,
                                  items: [
                                    DropdownMenuItem(value: 'New', child: Text(appLocalizations.itemStateNew)),
                                    DropdownMenuItem(value: 'Little_used', child: Text(appLocalizations.itemStateLittleUsed)),
                                    DropdownMenuItem(value: 'Widely_used', child: Text(appLocalizations.itemStateWidelyUsed)),
                                    DropdownMenuItem(value: 'Bad_condition', child: Text(appLocalizations.itemStateBadCondition)),
                                  ],
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() {
                                        _selectedItemState = value;
                                      });
                                    }
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),

                      // --- IMAGEN ---
                      Text(
                        appLocalizations.imageOptional,
                        style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _imageCtrl,
                              readOnly: true,
                              decoration: InputDecoration(
                                hintText: appLocalizations.nofileSelected,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          IconButton(
                            onPressed: _pickImage,
                            icon: const Icon(
                              Icons.add_a_photo,
                              color: Color(0xFF4E8138),
                            ),
                          ),
                        ],
                      ),

                      if (_selectedImage != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 15),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  _selectedImage!,
                                  height: 180,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: IconButton(
                                    icon: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _selectedImage = null;
                                        _imageCtrl.clear();
                                      });
                                      print('🗑️ [Log] Imagen deseleccionada');
                                    },
                                    tooltip: appLocalizations.deleteImage,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 40),

                      // --- BOTONES ---
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _onCancel,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(appLocalizations.cancel),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4E8138),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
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
            ),
    );
  }
}
