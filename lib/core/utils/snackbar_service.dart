import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class SnackbarService {
  static final GlobalKey<ScaffoldMessengerState> messengerKey = GlobalKey<ScaffoldMessengerState>();
  static final AudioPlayer _audioPlayer = AudioPlayer();

  static void playNotificationSound() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/notification.mp3'));
    } catch (e) {
      debugPrint('Error al reproducir sonido: $e');
    }
  }

  static void showNotification({
    required String title,
    required String message,
    VoidCallback? onTap,
  }) {
    messengerKey.currentState?.hideCurrentSnackBar();
    messengerKey.currentState?.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: InkWell(
          onTap: () {
            messengerKey.currentState?.hideCurrentSnackBar();
            onTap?.call();
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(message, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }
}
