import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../entities/user.dart';

class UserHeaderInfo extends StatelessWidget {
  final User user;

  const UserHeaderInfo({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // FOTO DE PERFIL
          CircleAvatar(
            radius: 40,
            backgroundImage: (user.photoUrl != null && user.photoUrl!.isNotEmpty && user.photoUrl!.startsWith('http'))
                ? NetworkImage(user.photoUrl!)
                : null,
            backgroundColor: const Color(0xFFE8E8E8),
            child: user.photoUrl == null
                ? const Icon(Icons.person, size: 40, color: Colors.grey)
                : null,
          ),

          const SizedBox(width: 18),

          // INFO DE USUARIO
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // NOMBRE COMPLETO
                Text(
                  user.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.montserrat(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF4E8138),
                  ),
                ),

                const SizedBox(height: 4),

                // USERNAME
                Text(
                  user.username.isNotEmpty ? "@${user.username}" : "Sin usuario",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.montserrat(
                    fontSize: 16,
                    color: user.username.isEmpty ? Colors.grey : const Color(0xFF14240F),
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 8),

                // RATING
                Row(
                  children: [
                    const Icon(
                      Icons.star,
                      color: Colors.amber,
                      size: 22,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      user.rating.toStringAsFixed(1),
                      style: GoogleFonts.montserrat(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF14240F),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
