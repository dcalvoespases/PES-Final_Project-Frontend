import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/ecopoint_transaction.dart';
import '../bloc/ecopoints_bloc.dart';
import '../bloc/ecopoints_event.dart';
import '../bloc/ecopoints_state.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  @override
  void initState() {
    super.initState();
    context.read<EcoPointsBloc>().add(LoadTransactionHistory());
  }

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFFF5F5F5);
    const Color darkGreen = Color(0xFF1B5E20);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF4E8138), size: 30),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context)!.actionHistory,
          style: GoogleFonts.montserrat(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: BlocBuilder<EcoPointsBloc, EcoPointsState>(
        builder: (context, state) {
          if (state is EcoPointsLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: darkGreen,
              ),
            );
          }

          if (state is EcoPointsError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.redAccent,
                    size: 64,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    style: GoogleFonts.montserrat(
                      color: Colors.black87,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      context.read<EcoPointsBloc>().add(LoadTransactionHistory());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkGreen,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(AppLocalizations.of(context)!.retry),
                  ),
                ],
              ),
            );
          }

          if (state is TransactionHistoryLoaded) {
            final transactions = state.transactions;

            if (transactions.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.receipt_long_outlined,
                      color: Colors.grey,
                      size: 80,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppLocalizations.of(context)!.noTransactions,
                      style: GoogleFonts.montserrat(
                        color: Colors.black87,
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppLocalizations.of(context)!.startRecyclingToEarnPoints,
                      style: GoogleFonts.montserrat(
                        color: Colors.grey[600],
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final transaction = transactions[index];
                return _buildTransactionCard(transaction);
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildTransactionCard(EcoPointTransaction transaction) {
    final isEarn = transaction.type == 'earn';
    final color = isEarn ? Colors.green : Colors.red;
    final icon = isEarn ? Icons.add_circle : Icons.remove_circle;
    final prefix = isEarn ? '+' : '-';
    final points = transaction.points.abs();

    // Traducir descripción si es un texto estático conocido
    String displayDescription = transaction.description;
    final l10n = AppLocalizations.of(context)!;
    
    final descUpper = transaction.description.toUpperCase();
    if (descUpper.contains('SALE') || descUpper.contains('VENDA') || descUpper.contains('VENTA')) {
      displayDescription = l10n.transactionSourceSale;
    } else if (descUpper.contains('RECYCLE') || descUpper.contains('RECICLATGE') || descUpper.contains('RECICLAJE')) {
      displayDescription = l10n.transactionSourceRecycle;
    } else if (descUpper.contains('REWARD') || descUpper.contains('RECOMPENSA') || descUpper.contains('CANJE') || descUpper.contains('BESCANVI')) {
      // Intentar extraer el nombre de la recompensa si viene en formatos comunes
      String rawDesc = transaction.description;
      String? rewardName;
      
      if (rawDesc.contains(':')) {
        final parts = rawDesc.split(':');
        if (parts.length > 1) rewardName = parts[1].trim();
      } else {
        // Por si viene como "REWARD Nombre" o "RECOMPENSA Nombre"
        final parts = rawDesc.split(' ');
        if (parts.length > 1) {
          // Si el primer término es la palabra clave, el resto es el nombre
          rewardName = rawDesc.substring(parts[0].length).trim();
        }
      }

      if (rewardName != null && rewardName.isNotEmpty) {
        displayDescription = '${l10n.rewardPrefix}$rewardName';
      } else {
        displayDescription = l10n.transactionSourceReward;
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayDescription,
                  style: GoogleFonts.montserrat(
                    color: Colors.black87,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat.yMd(Localizations.localeOf(context).languageCode)
                      .add_Hm()
                      .format(transaction.date),
                  style: GoogleFonts.montserrat(
                    color: Colors.grey[600],
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$prefix$points',
            style: GoogleFonts.montserrat(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
