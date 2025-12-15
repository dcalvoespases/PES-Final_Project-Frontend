import 'package:flutter/material.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';
import '../services/block_user_service.dart';

enum BlockReason {
  harassment,
  spam,
  inappropriateContent,
  unwantedContact,
  other,
}

extension BlockReasonX on BlockReason {
  String get apiValue {
    switch (this) {
      case BlockReason.harassment:
        return 'harassment';
      case BlockReason.spam:
        return 'spam';
      case BlockReason.inappropriateContent:
        return 'inappropriate_content';
      case BlockReason.unwantedContact:
        return 'unwanted_contact';
      case BlockReason.other:
        return 'other';
    }
  }
}

class BlockUserScreen extends StatefulWidget {
  final String userId;

  const BlockUserScreen({super.key, required this.userId});

  @override
  State<BlockUserScreen> createState() => _BlockUserScreenState();
}

class _BlockUserScreenState extends State<BlockUserScreen> {
  BlockReason? _selectedReason;
  final BlockUserService _blockService = BlockUserService();
  bool _isSubmitting = false;

  Future<void> _submitBlock() async {
    final l10n = AppLocalizations.of(context)!;

    if (_selectedReason == null) {
      _showError(l10n.blockReasonRequired);
      return;
    }

    final confirmed = await _showBlockConfirmationDialog();
    if (!confirmed) return;

    setState(() => _isSubmitting = true);

    try {
      await _blockService.blockUser(
        userId: widget.userId,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.userBlockedMessage),
          backgroundColor: Colors.red,
        ),
      );

      Navigator.pop(context);
    } catch (_) {
      _showError(l10n.genericErrorMessage);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<bool> _showBlockConfirmationDialog() async {
    final l10n = AppLocalizations.of(context)!;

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
              _buildRadioTile(reason: BlockReason.harassment, label: l10n.blockReasonHarassment),
              _buildRadioTile(reason: BlockReason.spam, label: l10n.blockReasonSpam),
              _buildRadioTile(reason: BlockReason.inappropriateContent, label: l10n.blockReasonInappropriateContent),
              _buildRadioTile(reason: BlockReason.unwantedContact, label: l10n.blockReasonUnwantedContact),
              _buildRadioTile(reason: BlockReason.other, label: l10n.blockReasonOther),
              const SizedBox(height: 24),
              Text(
                l10n.blockLegalNotice,
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitBlock,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: _isSubmitting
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

  Widget _buildRadioTile({required BlockReason reason, required String label}) {
    return RadioListTile<BlockReason>(
      value: reason,
      groupValue: _selectedReason,
      onChanged: _isSubmitting ? null : (value) => setState(() => _selectedReason = value),
      title: Text(label),
      dense: true,
    );
  }
}
