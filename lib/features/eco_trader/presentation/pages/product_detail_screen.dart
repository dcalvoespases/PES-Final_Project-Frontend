import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/posts_service.dart';
import '../../../../session_manager.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/trader_user.dart';

/// Pantalla de detalle de producto (placeholder)
class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final TraderUser trader;

  const ProductDetailScreen({super.key, required this.product, required this.trader});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool _isOwner = false;
  bool _deleting = false;
  String _currentUserId = '';

  @override
  void initState() {
    super.initState();
    _checkOwnership();
  }

  Future<void> _checkOwnership() async {
    try {
      var profile = await SessionManager.getUserProfile();

      // Algunos endpoints devuelven { success, message, data: { ... } }
      if (profile.containsKey('data') && profile['data'] is Map) {
        profile = Map<String, dynamic>.from(profile['data'] as Map);
      }

      // Intentar extraer id desde varios campos posibles dentro del profile (posiblemente anidado)
      dynamic rawId;
      for (final key in ['_id', 'id', 'uid', 'userId', 'user_id', 'uuid', 'client_id', 'sub']) {
        if (profile.containsKey(key) && profile[key] != null) {
          rawId = profile[key];
          break;
        }
      }

      final String currentId = rawId != null ? rawId.toString() : '';

      if (mounted) {
        setState(() {
          _currentUserId = currentId;
          final left = currentId.trim().toLowerCase();
          final right = widget.product.traderId.trim().toLowerCase();
          _isOwner = left.isNotEmpty && right.isNotEmpty && left == right;
        });
      }
    } catch (e) {
      // Si no se puede obtener perfil, no es owner
      if (mounted) setState(() => _isOwner = false);
    }
  }

  Future<void> _deleteProduct() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.deleteProductTitle),
        content: Text(AppLocalizations.of(context)!.deleteProductConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(AppLocalizations.of(context)!.cancel)),
          ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(AppLocalizations.of(context)!.yesLabel)),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _deleting = true);
    try {
      final ok = await PostsService().deletePost(publicationId: widget.product.id, tradeId: widget.product.tradeId);
      if (ok) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.deleteProductSuccess)));
          Navigator.of(context).pop(true);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _deleting = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${AppLocalizations.of(context)!.serverProblemTryAgain}: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final trader = widget.trader;

    return Scaffold(
      appBar: AppBar(
        title: Text(product.title, style: GoogleFonts.montserrat()),
        actions: [
          if (_isOwner)
            IconButton(
              onPressed: _deleting ? null : _deleteProduct,
              icon: _deleting ? const CircularProgressIndicator(color: Colors.white) : const Icon(Icons.delete),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: (product.imageUrl.startsWith('assets/') || product.imageUrl.contains('via.placeholder.com'))
                    ? Image.asset(
                        'assets/images/ecomap_logo.png',
                        width: double.infinity,
                        height: 220,
                        fit: BoxFit.cover,
                      )
                    : Image.network(
                        product.imageUrl,
                        width: double.infinity,
                        height: 220,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(
                          color: Colors.grey[300],
                          height: 220,
                          child: const Center(child: Icon(Icons.image_not_supported, size: 64)),
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              Text(product.title, style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  CircleAvatar(
                    backgroundImage: (trader.avatarUrl.isNotEmpty && !trader.avatarUrl.contains('via.placeholder.com')) ? NetworkImage(trader.avatarUrl) : null,
                    child: (trader.avatarUrl.isEmpty || trader.avatarUrl.contains('via.placeholder.com')) ? const Icon(Icons.person) : null,
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trader.name, style: GoogleFonts.montserrat(fontWeight: FontWeight.w600)),
                      Text(trader.town, style: GoogleFonts.montserrat(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                  const Spacer(),
                  if (product.ecoPoints != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(color: Colors.green.shade700, borderRadius: BorderRadius.circular(8)),
                      child: Text('${product.ecoPoints} pts', style: GoogleFonts.montserrat(color: Colors.white)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(AppLocalizations.of(context)!.description, style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(product.description, style: GoogleFonts.montserrat()),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  // Placeholder action — en el futuro abrir chat/contacto
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.contactTraderPlaceholder)));
                },
                icon: const Icon(Icons.chat),
                label: Text(AppLocalizations.of(context)!.contactTraderButton),
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
