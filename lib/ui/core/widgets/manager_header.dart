import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

/// Header halaman: judul di kiri, tombol cari (dan tombol lain) di kanan.
/// Saat tombol cari ditekan, judul berganti menjadi kolom pencarian berkotak
/// dan ikon cari berubah jadi X. SafeArea dipasang oleh layar yang memakainya.
class ManagerHeader extends StatelessWidget {
  const ManagerHeader({
    super.key,
    required this.title,
    required this.searchOpen,
    required this.searchController,
    required this.onSearchToggle,
    this.onSearchChanged,
    this.searchHint = 'Search...',
    this.actions = const [],
    this.padding = const EdgeInsets.fromLTRB(24, 8, 24, 16),
  });

  final String title;
  final bool searchOpen;
  final TextEditingController searchController;
  final VoidCallback onSearchToggle;
  final ValueChanged<String>? onSearchChanged;
  final String searchHint;
  final List<Widget> actions; // tombol tambahan di kanan tombol cari
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Padding(
      padding: padding,
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            Expanded(
              child: searchOpen
                  ? Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: p.surface,
                        border: p.surfaceBorder,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextField(
                        controller: searchController,
                        autofocus: true,
                        onChanged: onSearchChanged,
                        cursorColor: p.onSurface,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: p.onSurface,
                        ),
                        decoration: InputDecoration(
                          hintText: searchHint,
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 14,
                            color: p.onSurfaceMuted,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 11),
                        ),
                      ),
                    )
                  : Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: p.text,
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Tooltip(
              message: searchOpen ? 'Close search' : 'Search',
              child: Material(
                color: p.surface,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: onSearchToggle,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: p.surfaceBorder,
                    ),
                    child: Icon(
                      searchOpen ? Icons.close : Icons.search,
                      color: p.onSurface,
                    ),
                  ),
                ),
              ),
            ),
            for (final a in actions) ...[const SizedBox(width: 12), a],
          ],
        ),
      ),
    );
  }
}