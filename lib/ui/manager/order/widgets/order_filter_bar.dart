import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sfa_mobile/ui/core/theme/app_colors.dart';
import 'package:sfa_mobile/ui/core/theme/app_theme.dart';

class OrderFilterBar extends StatelessWidget {
  const OrderFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
    this.onStatusTap,
  });

  /// Kunci = nilai parameter `period` di API, value = label chip.
  static const _periods = {
    'hari': 'Hari',
    'minggu': 'Minggu',
    'bulan': 'Bulan',
    'tahun': 'Tahun',
  };

  final String? selected;
  final ValueChanged<String> onSelected;
  final VoidCallback? onStatusTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final e in _periods.entries)
                  GestureDetector(
                    onTap: () => onSelected(e.key),
                    child: Container(
                      height: 26,
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: e.key == selected ? AppColors.red : p.chip,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Text(
                        e.value,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: e.key == selected ? AppColors.white : p.onSurface,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: onStatusTap,
          child: Row(
            children: [
              Icon(Icons.tune, size: 16, color: p.text),
              const SizedBox(width: 4),
              Text(
                'Status',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: p.text,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}