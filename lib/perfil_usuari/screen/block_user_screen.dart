import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';

import '../controllers/user_actions_controller.dart';

enum BlockReason {
  harassment,
  spam,
  inappropriateContent,
  unwantedContact,
  other,
}

class BlockUserScreen extends StatefulWidget {
  final String userId;

  const BlockUserScreen({super.key, required this.userId});

  @override
  State<BlockUserScreen> createState() => _BlockUserScreenState();
}

class _BlockUserScreenState extends State<BlockUserScreen> {
  BlockReason? _selectedReason;

  Future<void> _submitBlock() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.read<UserActionsController>();

    if (_selectedReason == null) {
      _showError(l10n.blockReasonRequired);
      return;
    }

    final confirmed = await _showBlockConfirmationDialog(l10n);
    if (!confirmed) return;

    await controller.blockUser(userId: widget.userId, l10n: l10n);

    if (!mounted) return;

    if (controller.error != null) {
      _showError(controller.error!);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.userBlockedMessage),
        backgroundColor: Colors.red,
      ),
    );

    Navigator.pop(context);
  }

  Future<bool> _showBlockConfirmationDialog(AppLocalizations l10n) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          title: Text(l10n.blockUserTitle),
          content: Text(l10n.blockFinalConfirmationMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.confirm),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<UserActionsController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.blockUserTitle),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.blockReasonLabel,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildRadio(l10n.blockReasonHarassment, BlockReason.harassment),
              _buildRadio(l10n.blockReasonSpam, BlockReason.spam),
              _buildRadio(
                l10n.blockReasonInappropriateContent,
                BlockReason.inappropriateContent,
              ),
              _buildRadio(
                l10n.blockReasonUnwantedContact,
                BlockReason.unwantedContact,
              ),
              _buildRadio(l10n.blockReasonOther, BlockReason.other),
              const SizedBox(height: 24),
              Text(
                l10n.blockLegalNotice,
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: controller.isLoading ? null : _submitBlock,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: controller.isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(l10n.confirmBlockButton),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadio(String label, BlockReason reason) {
    return RadioListTile<BlockReason>(
      value: reason,
      groupValue: _selectedReason,
      onChanged: (value) => setState(() => _selectedReason = value),
      title: Text(label),
      dense: true,
    );
  }
}
