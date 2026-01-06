import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';

import '../../../rewards/domain/entities/reward.dart';
import '../../../rewards/presentation/bloc/rewards_bloc.dart';
import '../../../rewards/presentation/bloc/rewards_event.dart';
import '../../../rewards/presentation/bloc/rewards_state.dart';

class RewardEditScreen extends StatefulWidget {
  final Reward reward;

  const RewardEditScreen({required this.reward, super.key});

  @override
  State<RewardEditScreen> createState() => _RewardEditScreenState();
}

class _RewardEditScreenState extends State<RewardEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _shortDescCtrl;
  late TextEditingController _contentCtrl;
  final _picker = ImagePicker();

  File? _image;
  int? _pointsPrice;
  bool _isSubmitting = false;
  bool _removeExistingImage = false;

  static const List<int> _allowedPrices = [500, 1000, 2000, 5000];

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.reward.name);
    _shortDescCtrl = TextEditingController(text: widget.reward.description);
    _contentCtrl = TextEditingController(text: widget.reward.content ?? '');
    _pointsPrice = widget.reward.ecoPoints;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _shortDescCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final source = await showDialog<ImageSource?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.selectImage),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(AppLocalizations.of(context)!.gallery),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(AppLocalizations.of(context)!.camera),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1920,
      maxHeight: 1080,
      imageQuality: 85,
    );
    if (picked != null) {
      setState(() => _image = File(picked.path));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _pointsPrice == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.fillMandatoryFields),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    context.read<RewardsBloc>().add(
      UpdateRewardEvent(
        rewardId: widget.reward.id,
        title: _titleCtrl.text.trim(),
        description: _shortDescCtrl.text.trim(),
        content: _contentCtrl.text.trim(),
        pointsPrice: _pointsPrice!,
        existingImageUrl: widget.reward.imageUrls.isNotEmpty
            ? widget.reward.imageUrls.first
            : null,
        imageFile: _image,
        removeImage: _image == null && _removeExistingImage,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RewardsBloc, RewardsState>(
      listener: (context, state) {
        if (state is RewardUpdated) {
          Navigator.of(context).pop(true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.rewardUpdated),
            ),
          );
        } else if (state is RewardsError) {
          setState(() => _isSubmitting = false);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.editReward,
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
          ),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0.4,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    AppLocalizations.of(context)!.editRewardDescription,
                    style: GoogleFonts.montserrat(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Título
                  TextFormField(
                    controller: _titleCtrl,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.title,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? AppLocalizations.of(context)!.enterTitle
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // Descripción breve
                  TextFormField(
                    controller: _shortDescCtrl,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.description,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    maxLines: 2,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? AppLocalizations.of(context)!.enterDescription
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // Contenido completo
                  TextFormField(
                    controller: _contentCtrl,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(
                        context,
                      )!.additionalContent,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    maxLines: 5,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? AppLocalizations.of(context)!.additionalContent
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // Precio en EcoPoints
                  DropdownButtonFormField<int>(
                    value: _pointsPrice,
                    items: _allowedPrices
                        .map(
                          (p) => DropdownMenuItem<int>(
                            value: p,
                            child: Text('$p EcoPoints'),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _pointsPrice = value),
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.priceInEcopoints,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (v) => v == null
                        ? AppLocalizations.of(context)!.selectPrice
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // Imagen actual o nueva
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.imageOptional,
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (_image != null) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              _image!,
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ] else if (widget.reward.imageUrls.isNotEmpty) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              widget.reward.imageUrls.first,
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    height: 200,
                                    color: Colors.grey[300],
                                    child: const Icon(Icons.broken_image),
                                  ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Checkbox(
                                value: _removeExistingImage,
                                onChanged: (v) => setState(() => _removeExistingImage = v ?? false),
                              ),
                              Text(AppLocalizations.of(context)!.deleteImage),
                            ],
                          ),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _pickImage,
                                icon: const Icon(Icons.photo_camera_back),
                                label: Text(
                                  _image != null ||
                                          widget.reward.imageUrls.isNotEmpty
                                      ? AppLocalizations.of(
                                          context,
                                        )!.changeImage
                                      : AppLocalizations.of(
                                          context,
                                        )!.selectImage,
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF4E8138),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ),
                            if (_image != null) ...[
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: () => setState(() => _image = null),
                                icon: const Icon(Icons.delete),
                                color: Colors.red,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Botón de actualizar
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              AppLocalizations.of(context)!.updateReward,
                              style: GoogleFonts.montserrat(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
