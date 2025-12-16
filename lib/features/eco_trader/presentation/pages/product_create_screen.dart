import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _pointsCtrl.dispose();
    _imageCtrl.dispose();
    super.dispose();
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
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(AppLocalizations.of(context)!.cancel)),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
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
    final image = _imageCtrl.text.trim().isNotEmpty ? _imageCtrl.text.trim() : 'assets/images/ecomap_logo.png';
    final points = int.tryParse(_pointsCtrl.text.trim()) ?? 0;

    PostsService().createPost(
      title: title,
      description: desc,
      imageUrl: image,
      ecoPoints: points,
    ).then((product) {
      Navigator.of(context).pop(); // close progress
      Navigator.of(context).pop(product);
    }).catchError((e) {
      Navigator.of(context).pop(); // close progress
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Error'),
          content: Text('${AppLocalizations.of(context)!.errorCreatingProduct}: $e'),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('OK')),
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.newProduct, style: GoogleFonts.montserrat()),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: InputDecoration(labelText: AppLocalizations.of(context)!.title),
                validator: (v) => v == null || v.trim().isEmpty ? AppLocalizations.of(context)!.enterTitle : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                decoration: InputDecoration(labelText: AppLocalizations.of(context)!.description),
                minLines: 2,
                maxLines: 4,
                validator: (v) => v == null || v.trim().isEmpty ? AppLocalizations.of(context)!.enterDescription : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _pointsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Ecopoints'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _imageCtrl,
                decoration: InputDecoration(labelText: AppLocalizations.of(context)!.imageOptional),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                child: Text(AppLocalizations.of(context)!.createProd),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
