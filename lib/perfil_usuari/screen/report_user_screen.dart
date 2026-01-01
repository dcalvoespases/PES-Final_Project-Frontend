import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';

import '../controllers/user_actions_controller.dart';

enum ReportReason {
  inappropriateContent,
  harassment,
  fakeProfile,
  spam,
  other,
}

extension ReportReasonX on ReportReason {
  String get apiValue {
    switch (this) {
      case ReportReason.inappropriateContent:
        return 'inappropriate_content';
      case ReportReason.harassment:
        return 'harassment';
      case ReportReason.fakeProfile:
        return 'fake_profile';
      case ReportReason.spam:
        return 'spam';
      case ReportReason.other:
        return 'other';
    }
  }
}

class ReportUserScreen extends StatefulWidget {
  final String userId;

  const ReportUserScreen({super.key, required this.userId});

  @override
  State<ReportUserScreen> createState() => _ReportUserScreenState();
}

class _ReportUserScreenState extends State<ReportUserScreen> {
  ReportReason? _selectedReason;
  final TextEditingController _descriptionController = TextEditingController();

  static const int _maxDescriptionLength = 500;

  Future<void> _submitReport() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.read<UserActionsController>();

    // Validaciones
    if (_selectedReason == null) {
      _showError(l10n.reportReasonRequired);
      return;
    }

    if (_selectedReason == ReportReason.other &&
        _descriptionController.text.trim().isEmpty) {
      _showError(l10n.reportDescriptionRequiredForOther);
      return;
    }

    if (_descriptionController.text.length > _maxDescriptionLength) {
      _showError(l10n.reportDescriptionTooLong);
      return;
    }

    final confirmed = await _showReportConfirmationDialog(l10n);
    if (!confirmed) return;

    await controller.reportUser(
      userId: widget.userId,
      reason: _selectedReason!.apiValue,
      description: _descriptionController.text.trim(),
      l10n: l10n,
    );

    if (!mounted) return;

    if (controller.error != null) {
      _showError(controller.error!);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.userReportedMessage),
        backgroundColor: Colors.orange,
      ),
    );

    Navigator.pop(context);
  }

  Future<bool> _showReportConfirmationDialog(AppLocalizations l10n) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text(l10n.reportUserTitle),
        content: Text(l10n.reportFinalConfirmationMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.confirm),
          ),
        ],
      ),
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
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<UserActionsController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.reportUserTitle),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.reportReasonLabel,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildRadioTile(ReportReason.inappropriateContent, l10n.reportReasonInappropriateContent),
              _buildRadioTile(ReportReason.harassment, l10n.reportReasonHarassment),
              _buildRadioTile(ReportReason.fakeProfile, l10n.reportReasonFakeProfile),
              _buildRadioTile(ReportReason.spam, l10n.reportReasonSpam),
              _buildRadioTile(ReportReason.other, l10n.reportReasonOther),
              const SizedBox(height: 24),
              Text(
                l10n.reportDescriptionLabel,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _descriptionController,
                maxLines: 4,
                maxLength: _maxDescriptionLength,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  hintText: l10n.reportDescriptionHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.reportLegalNotice,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: controller.isLoading ? null : _submitReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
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
                      : Text(l10n.sendReportButton),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadioTile(ReportReason reason, String label) {
    return RadioListTile<ReportReason>(
      value: reason,
      groupValue: _selectedReason,
      onChanged: (value) => setState(() => _selectedReason = value),
      title: Text(label),
      dense: true,
    );
  }
}
