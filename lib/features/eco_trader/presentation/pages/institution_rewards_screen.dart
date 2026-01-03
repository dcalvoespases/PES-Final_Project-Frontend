import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../nav_bar.dart';
import '../../../rewards/data/rewards_publish_service.dart';
import '../../../rewards/presentation/bloc/rewards_bloc.dart';
import '../../../rewards/presentation/bloc/rewards_event.dart';
import '../../../rewards/presentation/bloc/rewards_state.dart';
import '../../../rewards/presentation/pages/reward_detail_page.dart';
import '../../../rewards/presentation/widgets/reward_grid_widget.dart';

class InstitutionRewardsScreen extends StatefulWidget {
  const InstitutionRewardsScreen({super.key});

  @override
  State<InstitutionRewardsScreen> createState() =>
      _InstitutionRewardsScreenState();
}

class _InstitutionRewardsScreenState extends State<InstitutionRewardsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _shortDescCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _picker = ImagePicker();

  File? _image;
  int? _pointsPrice;
  bool _isSubmitting = false;

  static const List<int> _allowedPrices = [500, 1000, 2000, 5000];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        context.read<RewardsBloc>().add(const GetRewardsEvent());
      } catch (_) {}
    });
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
        title: const Text('Selecciona una imagen'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galería'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Cámara'),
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
        const SnackBar(content: Text('Completa los campos obligatorios')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final created = await const RewardsPublishService().createReward(
        title: _titleCtrl.text.trim(),
        description: _shortDescCtrl.text.trim(),
        content: _contentCtrl.text.trim(),
        pointsPrice: _pointsPrice!,
        imageFile: _image,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Reward publicado: ${created.name}')),
      );
      context.read<RewardsBloc>().add(const GetRewardsEvent());
      _clearForm();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('No se pudo publicar: $e')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _clearForm() {
    _titleCtrl.clear();
    _shortDescCtrl.clear();
    _contentCtrl.clear();
    _pointsPrice = null;
    _image = null;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(
          'Eco-Trader | Rewards',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.4,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Publica rewards (solo instituciones)',
                      style: GoogleFonts.montserrat(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey[900],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Los rewards se publicarán en el marketplace para que los clientes los canjeen con EcoPoints.',
                      style: GoogleFonts.montserrat(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _titleCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Título del reward',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Introduce un título'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _shortDescCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Descripción breve',
                              border: OutlineInputBorder(),
                            ),
                            maxLines: 2,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Añade una descripción'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _contentCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Contenido completo / condiciones',
                              border: OutlineInputBorder(),
                            ),
                            maxLines: 5,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Detalla el contenido'
                                : null,
                          ),
                          const SizedBox(height: 12),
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
                            onChanged: (value) =>
                                setState(() => _pointsPrice = value),
                            decoration: const InputDecoration(
                              labelText: 'Precio en EcoPoints',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) =>
                                v == null ? 'Selecciona un precio' : null,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              ElevatedButton.icon(
                                onPressed: _pickImage,
                                icon: const Icon(Icons.photo_camera_back),
                                label: Text(
                                  _image == null
                                      ? 'Añadir imagen'
                                      : 'Cambiar imagen',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF4E8138),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),
                              if (_image != null)
                                Expanded(
                                  child: Text(
                                    _image!.path
                                        .split(Platform.isWindows ? '\\' : '/')
                                        .last,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _isSubmitting ? null : _submit,
                              icon: _isSubmitting
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.cloud_upload),
                              label: Text(
                                _isSubmitting
                                    ? 'Publicando...'
                                    : 'Publicar reward',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1B5E20),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Text(
                    'Vista cliente de rewards',
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey[900],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => context.read<RewardsBloc>().add(
                      const GetRewardsEvent(),
                    ),
                    icon: const Icon(Icons.refresh),
                    tooltip: l10n?.retry ?? 'Recargar',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                height: 420,
                child: BlocBuilder<RewardsBloc, RewardsState>(
                  builder: (context, state) {
                    if (state is RewardsLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF4E8138),
                        ),
                      );
                    }
                    if (state is RewardsError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: Colors.red,
                                size: 40,
                              ),
                              const SizedBox(height: 12),
                              Text(state.message, textAlign: TextAlign.center),
                              const SizedBox(height: 8),
                              ElevatedButton(
                                onPressed: () => context
                                    .read<RewardsBloc>()
                                    .add(const GetRewardsEvent()),
                                child: Text(l10n?.retry ?? 'Reintentar'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    if (state is RewardsLoaded) {
                      return RewardGridWidget(
                        rewards: state.rewards,
                        onRewardTap: (reward) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => RewardDetailPage(reward: reward),
                            ),
                          );
                        },
                      );
                    }
                    return const Center(child: SizedBox.shrink());
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const NavBar(currentScreen: 'trader'),
    );
  }
}
