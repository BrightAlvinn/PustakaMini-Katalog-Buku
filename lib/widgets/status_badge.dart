import 'package:flutter/material.dart';

/// Custom reusable badge untuk menampilkan status peminjaman atau kategori (Job 6).
class StatusBadge extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
  });

  factory StatusBadge.borrowed({Key? key}) {
    return StatusBadge(
      key: key,
      label: 'Dipinjam',
      icon: Icons.schedule_rounded,
      backgroundColor: const Color(0xFFFFF3CD),
      textColor: const Color(0xFF8A5300),
    );
  }

  factory StatusBadge.available({Key? key}) {
    return StatusBadge(
      key: key,
      label: 'Tersedia',
      icon: Icons.check_circle_outline_rounded,
      backgroundColor: const Color(0xFFDFF5EA),
      textColor: const Color(0xFF146C43),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
