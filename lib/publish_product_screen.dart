import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'l10n/app_localizations.dart';

class PublishProductScreen extends StatefulWidget {
  const PublishProductScreen({super.key});

  @override
  State<PublishProductScreen> createState() => _PublishProductScreenState();
}

class _PublishProductScreenState extends State<PublishProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  String _condition = 'new';

  Map<String, dynamic>? _selectedImage;
  final int _maxImageBytes = 2 * 1024 * 1024; // 2 MB

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  bool _isValidPrice(String value) {
    final v = value.replaceAll(',', '.');
    final num? parsed = num.tryParse(v);
    if (parsed == null) return false;
    if (parsed < 0) return false;
    final parts = v.split('.');
    if (parts.length == 2 && parts[1].length > 2) return false;
    return true;
  }

  String? _imageValidationError() {
    if (_selectedImage == null) return null;
    final name = _selectedImage!['name'] as String? ?? '';
    final size = _selectedImage!['size'] as int? ?? 0;
    final ext = name.split('.').last.toLowerCase();
    if (!(ext == 'png' || ext == 'jpg' || ext == 'jpeg')) return 'Only PNG/JPG images are allowed';
    if (size > _maxImageBytes) return 'Image must be smaller than 2 MB';
    return null;
  }

  bool _allRequiredFilled() {
    if (_nameController.text.trim().isEmpty) return false;
    if (_descriptionController.text.trim().isEmpty) return false;
    final priceText = _priceController.text.trim();
    if (priceText.isEmpty) return false;
    if (!_isValidPrice(priceText)) return false;
    final imgErr = _imageValidationError();
    if (imgErr != null) return false;
    return true;
  }

  Future<void> _openImageSelector() async {
    final sampleImages = [
      {'name': 'sample1.jpg', 'size': 120000},
      {'name': 'sample2.png', 'size': 2500000},
      {'name': 'sample3.jpeg', 'size': 800000},
    ];

    final choice = await showDialog<int?>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Select image'),
        children: [
          for (var i = 0; i < sampleImages.length; i++)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, i),
              child: Row(
                children: [
                  const Icon(Icons.image, size: 28),
                  const SizedBox(width: 12),
                  Expanded(child: Text("${sampleImages[i]['name']} (${(sampleImages[i]['size'] as int).toStringAsFixed(0)} KB)")),
                ],
              ),
            ),
          SimpleDialogOption(onPressed: () => Navigator.pop(ctx, null), child: const Text('Cancel')),
        ],
      ),
    );

    if (choice != null) setState(() => _selectedImage = sampleImages[choice]);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    const Color backgroundColor = Color(0xFF38A83F);
    const Color darkGreen = Color(0xFF1B5E20);
    const Color lightGreen = Color(0xFF66BB6A);

    Widget buildTextField({
      required TextEditingController controller,
      required String label,
      bool multiline = false,
      TextInputType keyboard = TextInputType.text,
      bool centerText = true,
      String? prefixText,
      String? Function(String?)? validator,
    }) {
      return TextFormField(
        controller: controller,
        maxLines: multiline ? 4 : 1,
        keyboardType: keyboard,
        textAlign: centerText ? TextAlign.center : TextAlign.start,
        style: const TextStyle(color: Colors.black87),
        decoration: InputDecoration(
          label: RichText(
            text: TextSpan(
              style: GoogleFonts.montserrat(color: Colors.black87, fontSize: 14),
              children: [TextSpan(text: label), TextSpan(text: ' *', style: const TextStyle(color: Colors.red))],
            ),
          ),
          hintText: label,
          hintStyle: const TextStyle(color: Colors.black45),
          filled: true,
          fillColor: Colors.white,
          counterText: '',
          prefixText: prefixText,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        ),
        validator: validator ?? (v) {
          if (v == null || v.trim().isEmpty) return '$label is required';
          return null;
        },
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(loc.publishProductTitle, style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: LayoutBuilder(builder: (context, constraints) {
        final maxWidth = constraints.maxWidth >= 700 ? 700.0 : constraints.maxWidth;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 6,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    onChanged: () => setState(() {}),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Text(loc.publishProductTitle, style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),

                      buildTextField(controller: _nameController, label: loc.productName),
                      const SizedBox(height: 12),

                      buildTextField(controller: _descriptionController, label: loc.productDescription, multiline: true, centerText: false),
                      const SizedBox(height: 12),

                      DropdownButtonFormField<String>(
                        value: _condition,
                        decoration: InputDecoration(
                          label: RichText(
                            text: TextSpan(
                              style: GoogleFonts.montserrat(color: Colors.black87, fontSize: 14),
                              children: [TextSpan(text: loc.productCondition), TextSpan(text: ' *', style: const TextStyle(color: Colors.red))],
                            ),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
                        ),
                        items: [
                          DropdownMenuItem(value: 'new', child: Text(loc.conditionNew, style: GoogleFonts.montserrat(color: Colors.black87))),
                          DropdownMenuItem(value: 'good', child: Text(loc.conditionGood, style: GoogleFonts.montserrat(color: Colors.black87))),
                          DropdownMenuItem(value: 'used', child: Text(loc.conditionUsed, style: GoogleFonts.montserrat(color: Colors.black87))),
                        ],
                        onChanged: (v) => setState(() => _condition = v ?? 'new'),
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: _priceController,
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.black87),
                        decoration: InputDecoration(
                          label: RichText(
                            text: TextSpan(
                              style: GoogleFonts.montserrat(color: Colors.black87, fontSize: 14),
                              children: [TextSpan(text: loc.price), TextSpan(text: ' *', style: const TextStyle(color: Colors.red))],
                            ),
                          ),
                          hintText: loc.price,
                          filled: true,
                          fillColor: Colors.white,
                          prefixText: '€ ',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return '${loc.price} is required';
                          if (!_isValidPrice(v.trim())) return 'Enter a valid positive number with up to 2 decimals';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Images', style: GoogleFonts.montserrat(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          Row(children: [
                            ElevatedButton.icon(
                              onPressed: _openImageSelector,
                              icon: const Icon(Icons.photo_library),
                              label: const Text('Select image'),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[200], foregroundColor: Colors.black87, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                            ),
                            const SizedBox(width: 12),
                            if (_selectedImage != null) Expanded(child: Text(_selectedImage!['name'], style: const TextStyle(color: Colors.black87))),
                            if (_selectedImage != null)
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                tooltip: 'Remove image',
                                onPressed: () => setState(() => _selectedImage = null),
                              ),
                          ]),
                          const SizedBox(height: 6),
                          if (_imageValidationError() != null) Text(_imageValidationError()!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                        ]),
                      ),
                      const SizedBox(height: 18),

                      SizedBox(
                        height: 50,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _allRequiredFilled()
                              ? () {
                                  // TODO: backend API call to publish product
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(loc.publishButton)));
                                }
                              : null,
                          style: ButtonStyle(
                            backgroundColor: MaterialStateProperty.resolveWith<Color>((states) {
                              if (states.contains(MaterialState.disabled)) return lightGreen;
                              return darkGreen;
                            }),
                            foregroundColor: MaterialStateProperty.all(Colors.white),
                            shape: MaterialStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                          ),
                          child: Text(loc.publishButton),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

