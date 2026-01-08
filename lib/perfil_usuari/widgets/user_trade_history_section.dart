import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';

import '../entities/user_product.dart';
import 'create_valoration_dialog.dart';
import '../../features/eco_trader/data/posts_service.dart';
import '../../features/eco_trader/domain/entities/product.dart';
import '../../features/eco_trader/domain/entities/trader_user.dart';
import '../../features/eco_trader/presentation/pages/product_detail_screen.dart';

/// Widget que muestra el historial de trades del usuario con filtros
class UserTradeHistorySection extends StatefulWidget {
  final List<UserProduct> completedTrades;
  final List<UserProduct> pendingTrades;
  final List<UserProduct> cancelledTrades;

  const UserTradeHistorySection({
    super.key,
    required this.completedTrades,
    required this.pendingTrades,
    required this.cancelledTrades,
  });

  @override
  State<UserTradeHistorySection> createState() => _UserTradeHistorySectionState();
}

class _UserTradeHistorySectionState extends State<UserTradeHistorySection> {
  static const Color primaryColor = Color(0xFF4E8138);
  static const Color backgroundColor = Color(0xFFF5F5F5);
  
  // Estados: 'completed', 'pending', 'cancelled'
  String _selectedFilter = 'completed';

  List<UserProduct> get _currentTrades {
    switch (_selectedFilter) {
      case 'completed':
        return widget.completedTrades;
      case 'pending':
        return widget.pendingTrades;
      case 'cancelled':
        return widget.cancelledTrades;
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Filtros
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip(
                label: l10n.tradeStatusCompleted,
                value: 'completed',
                count: widget.completedTrades.length,
                icon: Icons.check_circle,
                color: Colors.green,
              ),
              const SizedBox(width: 8),
              _buildFilterChip(
                label: l10n.tradeStatusPending,
                value: 'pending',
                count: widget.pendingTrades.length,
                icon: Icons.pending,
                color: Colors.orange,
              ),
              const SizedBox(width: 8),
              _buildFilterChip(
                label: l10n.tradeStatusCancelled,
                value: 'cancelled',
                count: widget.cancelledTrades.length,
                icon: Icons.cancel,
                color: Colors.red,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Lista de trades
        if (_currentTrades.isEmpty)
          _buildEmptyState()
        else
          ..._currentTrades.map((trade) => _buildTradeCard(trade, l10n)),
      ],
    );
  }

  Widget _buildFilterChip({
    required String label,
    required String value,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    final isSelected = _selectedFilter == value;

    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: isSelected ? Colors.white : color,
          ),
          const SizedBox(width: 4),
          Text(
            '$label ($count)',
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : Colors.black87,
            ),
          ),
        ],
      ),
      selected: isSelected,
      onSelected: (bool selected) {
        setState(() {
          _selectedFilter = value;
        });
      },
      backgroundColor: Colors.white,
      selectedColor: color,
      checkmarkColor: Colors.white,
      side: BorderSide(
        color: isSelected ? color : Colors.grey[300]!,
        width: 1.5,
      ),
    );
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context)!;
    String message;
    IconData icon;

    switch (_selectedFilter) {
      case 'completed':
        message = l10n.noCompletedTrades;
        icon = Icons.check_circle_outline;
        break;
      case 'pending':
        message = l10n.noPendingTrades;
        icon = Icons.pending_outlined;
        break;
      case 'cancelled':
        message = l10n.noCancelledTrades;
        icon = Icons.cancel_outlined;
        break;
      default:
        message = l10n.noTrades;
        icon = Icons.shopping_bag_outlined;
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTradeCard(UserProduct trade, AppLocalizations l10n) {
    Color statusColor;
    IconData statusIcon;
    String statusText;

    switch (_selectedFilter) {
      case 'completed':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        statusText = l10n.tradeStatusCompleted;
        break;
      case 'pending':
        statusColor = Colors.orange;
        statusIcon = Icons.pending;
        statusText = l10n.tradeStatusPending;
        break;
      case 'cancelled':
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
        statusText = l10n.tradeStatusCancelled;
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.help_outline;
        statusText = l10n.unknownStatus;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _navigateToProductDetail(trade),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Imagen del producto
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: trade.imageUrl != null && trade.imageUrl!.isNotEmpty
                    ? Image.network(
                        trade.imageUrl!,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildPlaceholderImage();
                        },
                      )
                    : _buildPlaceholderImage(),
              ),
              const SizedBox(width: 12),

              // Información del producto
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trade.title,
                      style: GoogleFonts.montserrat(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    
                    // Estado del trade
                    Row(
                      children: [
                        Icon(
                          statusIcon,
                          size: 16,
                          color: statusColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          statusText,
                          style: GoogleFonts.montserrat(
                            fontSize: 12,
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Precio en EcoPoints
                    Row(
                      children: [
                        const Icon(
                          Icons.eco,
                          size: 16,
                          color: primaryColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${trade.price.toInt()} EcoPoints',
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),

                    // Fecha de reserva si está disponible
                    if (trade.reservationDate != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 12,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatDate(trade.reservationDate!),
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],

                    // Botón de valoración para trades completados
                    if (_selectedFilter == 'completed' &&
                        trade.reservationId != null) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _showRatingDialog(trade, l10n),
                          icon: const Icon(Icons.star_outline, size: 18),
                          label: Text(
                            l10n.rateUser,
                            style: GoogleFonts.montserrat(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: primaryColor,
                            side: BorderSide(color: primaryColor.withOpacity(0.6)),
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: 80,
      height: 80,
      color: Colors.grey[200],
      child: Icon(
        Icons.image,
        size: 40,
        color: Colors.grey[400],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }

  void _showRatingDialog(UserProduct trade, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => CreateValorationDialog(
        reservationId: trade.reservationId!,
        productTitle: trade.title,
        onSuccess: () {
          // Opcional: recargar historial o actualizar estado
          setState(() {
            // Podemos marcar el trade como valorado si agregamos esa propiedad
          });
        },
      ),
    );
  }

  /// Navega al detalle del producto
  Future<void> _navigateToProductDetail(UserProduct userProduct) async {
    try {
      // Mostrar indicador de carga
      if (!mounted) return;
      
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(color: primaryColor),
        ),
      );

      // Convertir UserProduct a Product y crear TraderUser
      final product = Product(
        id: userProduct.id,
        title: userProduct.title,
        description: userProduct.description ?? '',
        imageUrl: userProduct.imageUrl,
        price: userProduct.price.toInt(),
        traderId: userProduct.clientId ?? '',
        status: _selectedFilter,
        itemState: userProduct.state ?? 'new',
        isReserved: userProduct.confirmed ?? false,
      );

      // Crear un TraderUser básico (el propietario del producto)
      final trader = TraderUser(
        id: userProduct.clientId ?? '',
        name: userProduct.clientName ?? 'Usuario',
        username: userProduct.clientName ?? 'usuario',
        town: '',
      );

      // Cerrar el diálogo de carga
      if (mounted) Navigator.of(context).pop();

      // Navegar a la pantalla de detalle
      if (mounted) {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ProductDetailScreen(
              product: product,
              trader: trader,
            ),
          ),
        );
      }
    } catch (e) {
      // Cerrar el diálogo de carga si hubo error
      if (mounted) Navigator.of(context).pop();
      
      // Mostrar error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al abrir el detalle: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
