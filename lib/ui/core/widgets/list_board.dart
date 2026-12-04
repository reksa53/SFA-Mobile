import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../theme/app_colors.dart';

/// Kotak putih standar untuk seluruh halaman daftar (Manager & Sales).
/// Selalu membentang penuh ke bawah demi konsistensi antar-tab.
class ListBoard extends StatelessWidget {
  const ListBoard({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.symmetric(horizontal: 24),
  });

  final Widget child;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: p.surface,
        border: p.surfaceBorder,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

/// Garis pemisah standar di dalam [ListBoard] dengan jarak kiri-kanan.
class ListBoardDivider extends StatelessWidget {
  const ListBoardDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 14,
      endIndent: 14,
      color: context.palette.divider,
    );
  }
}

/// Data satu item statistik pada footer bawah layar.
class ListStatItem {
  const ListStatItem(this.label, this.value);

  final String label;
  final int value;
}

/// Footer statistik standar di bawah [ListBoard]:
/// - 1 item: 1 baris di sisi kiri (kotak putih otomatis lebih panjang).
/// - 2 item: bertumpuk 2 baris di sisi kiri (tinggi sama dengan 4 item).
/// - 4 item: 2 baris di kiri dan 2 baris di kanan.
class ListStatFooter extends StatelessWidget {
  const ListStatFooter({
    super.key,
    required this.items,
    this.padding = const EdgeInsets.fromLTRB(24, 12, 24, 16),
  });

  final List<ListStatItem> items;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final leftItems = items.length <= 2 ? items : items.sublist(0, 2);
    final rightItems = items.length > 2 ? items.sublist(2) : const <ListStatItem>[];

    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < leftItems.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _StatRow(item: leftItems[i]),
                ],
              ],
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: rightItems.isEmpty
                ? const SizedBox.shrink()
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < rightItems.length; i++) ...[
                        if (i > 0) const SizedBox(height: 8),
                        _StatRow(item: rightItems[i]),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// Spinner kecil di dasar list saat halaman berikutnya dimuat.
class ListLoadingRow extends StatelessWidget {
  const ListLoadingRow({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.red),
          ),
        ),
      );
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.item});

  final ListStatItem item;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: p.text,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          constraints: const BoxConstraints(minWidth: 32),
          height: 22,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: p.glassChip,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${item.value}',
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: p.text,
            ),
          ),
        ),
      ],
    );
  }
}