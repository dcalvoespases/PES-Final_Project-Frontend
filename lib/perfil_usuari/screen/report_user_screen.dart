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

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.read<UserActionsController>();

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

    await controller.reportUser(
      userId: widget.userId,
      reason: _selectedReason!.apiValue,
      description: _descriptionController.text.trim(),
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
              ...ReportReason.values.map(
                (reason) => RadioListTile<ReportReason>(
                  value: reason,
                  groupValue: _selectedReason,
                  onChanged: controller.isLoading
                      ? null
                      : (val) => setState(() => _selectedReason = val),
                  title: Text(_labelForReason(l10n, reason)),
                  dense: true,
                ),
              ),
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
                decoration: InputDecoration(
                  hintText: l10n.reportDescriptionHint,
                  border: const OutlineInputBorder(),
                ),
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

  String _labelForReason(AppLocalizations l10n, ReportReason reason) {
    switch (reason) {
      case ReportReason.inappropriateContent:
        return l10n.reportReasonInappropriateContent;
      case ReportReason.harassment:
        return l10n.reportReasonHarassment;
      case ReportReason.fakeProfile:
        return l10n.reportReasonFakeProfile;
      case ReportReason.spam:
        return l10n.reportReasonSpam;
      case ReportReason.other:
        return l10n.reportReasonOther;
    }
  }
}
