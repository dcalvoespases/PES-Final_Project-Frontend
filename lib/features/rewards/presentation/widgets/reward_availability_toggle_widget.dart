import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../bloc/rewards_bloc.dart';
import '../bloc/rewards_event.dart';
import '../bloc/rewards_state.dart';

class RewardAvailabilityToggleWidget extends StatefulWidget {
  final String rewardId;
  final bool currentAvailability;
  final VoidCallback? onSuccess;
  final Function(String)? onError;

  const RewardAvailabilityToggleWidget({
    required this.rewardId,
    required this.currentAvailability,
    this.onSuccess,
    this.onError,
    super.key,
  });

  @override
  State<RewardAvailabilityToggleWidget> createState() =>
      _RewardAvailabilityToggleWidgetState();
}

class _RewardAvailabilityToggleWidgetState
    extends State<RewardAvailabilityToggleWidget> {
  late bool _isAvailable;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _isAvailable = widget.currentAvailability;
  }

  @override
  void didUpdateWidget(RewardAvailabilityToggleWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentAvailability != widget.currentAvailability) {
      setState(() {
        _isAvailable = widget.currentAvailability;
      });
    }
  }

  Future<void> _toggleAvailability() async {
    setState(() => _isLoading = true);

    context.read<RewardsBloc>().add(
      UpdateRewardAvailabilityEvent(
        rewardId: widget.rewardId,
        available: !_isAvailable,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RewardsBloc, RewardsState>(
      listener: (context, state) {
        if (state is RewardAvailabilityUpdated &&
            state.reward.id == widget.rewardId) {
          setState(() {
            _isAvailable = state.reward.available;
            _isLoading = false;
          });
          widget.onSuccess?.call();
        } else if (state is RewardsError) {
          setState(() => _isLoading = false);
          widget.onError?.call(state.message);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cambiar disponibilidad',
              style: GoogleFonts.montserrat(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isAvailable ? 'Disponible' : 'No disponible',
                        style: GoogleFonts.montserrat(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: _isAvailable
                              ? const Color(0xFF38A83F)
                              : Colors.red,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Toca el botón para cambiar el estado',
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _toggleAvailability,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isAvailable
                        ? Colors.red[50]
                        : const Color(0xFF38A83F).withOpacity(0.1),
                    foregroundColor: _isAvailable ? Colors.red : Colors.green,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    disabledBackgroundColor: Colors.grey[100],
                  ),
                  icon: _isLoading
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _isAvailable ? Colors.red : Colors.green,
                            ),
                          ),
                        )
                      : Icon(_isAvailable ? Icons.block : Icons.check_circle),
                  label: Text(
                    _isAvailable ? 'Desactivar' : 'Activar',
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
