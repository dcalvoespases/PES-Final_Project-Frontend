import 'package:flutter/material.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';
import '../services/report_user_service.dart';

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
  final ReportUserService _reportService = ReportUserService();

  bool _isSubmitting = false;
  static const int _maxDescriptionLength = 500;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    final l10n = AppLocalizations.of(context)!;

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

    setState(() => _isSubmitting = true);

    try {
      await _reportService.reportUser(
        userId: widget.userId,
        reason: _selectedReason!.apiValue,
        description: _descriptionController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.userReportedMessage),
          backgroundColor: Colors.orange,
        ),
      );

      Navigator.pop(context);
    } catch (_) {
      _showError(l10n.genericErrorMessage);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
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
              _buildRadioTile(
                reason: ReportReason.inappropriateContent,
                label: l10n.reportReasonInappropriateContent,
              ),
              _buildRadioTile(
                reason: ReportReason.harassment,
                label: l10n.reportReasonHarassment,
              ),
              _buildRadioTile(
                reason: ReportReason.fakeProfile,
                label: l10n.reportReasonFakeProfile,
              ),
              _buildRadioTile(
                reason: ReportReason.spam,
                label: l10n.reportReasonSpam,
              ),
              _buildRadioTile(
                reason: ReportReason.other,
                label: l10n.reportReasonOther,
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
                  onPressed: _isSubmitting ? null : _submitReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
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
                      : Text(l10n.sendReportButton),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadioTile({required ReportReason reason, required String label}) {
    return RadioListTile<ReportReason>(
      value: reason,
      groupValue: _selectedReason,
      onChanged: _isSubmitting ? null : (val) => setState(() => _selectedReason = val),
      title: Text(label),
      dense: true,
    );
  }
}
