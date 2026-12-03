import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/models/product.dart';
import '../../../data/services/product_service.dart';
import '/utils/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '/ui/core/widgets/common.dart';
import '/ui/core/widgets/list_board.dart';
import '/ui/core/widgets/manager_header.dart';
import '../../manager/product/product_detail_screen.dart';

// Product List untuk role sales: hanya baca, tanpa tambah/filter.
class SalesProductListScreen extends StatefulWidget {
  const SalesProductListScreen({super.key});

  @override
  State<SalesProductListScreen> createState() => _SalesProductListScreenState();
}

class _SalesProductListScreenState extends State<SalesProductListScreen> {
  final _svc = ProductService.instance;
  final _search = TextEditingController();
  final _brands = <String>{};
  final _scroll = ScrollController();
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _svc.loadFirstPage();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 300) _svc.loadMore();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  bool _match(Product p) {
    final q = _search.text.trim().toLowerCase();
    if (q.isNotEmpty && !p.name.toLowerCase().contains(q) && !p.sku.toLowerCase().contains(q)) {
      return false;
    }
    return _brands.isEmpty || _brands.contains(p.brand);
  }

  void _toggleSearch() => setState(() {
        _searching = !_searching;
        if (!_searching) _search.clear();
      });

  void _flipBrand(String b) {
    setState(() {
      if (!_brands.remove(b)) _brands.add(b);
    });
    if (_brands.isNotEmpty) _svc.loadRest();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _svc,
        builder: (context, _) {
          final all = _svc.active;
          final shown = all.where(_match).toList();
          final p = context.palette;
          return ThemedPage(
            child: Scaffold(
              backgroundColor: p.bg,
              body: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ManagerHeader(
                      title: 'Product List',
                      searchOpen: _searching,
                      searchController: _search,
                      onSearchToggle: _toggleSearch,
                      onSearchChanged: (v) {
                        setState(() {});
                        if (v.trim().isNotEmpty) _svc.loadRest();
                      },
                      searchHint: 'Cari nama atau SKU...',
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(children: [
                          for (final b in _svc.chipBrands)
                            GestureDetector(
                              onTap: () => _flipBrand(b),
                              child: Container(
                                height: 26,
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _brands.contains(b) ? AppColors.red : p.chip,
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Text(
                                  b,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: _brands.contains(b) ? AppColors.white : p.onSurface,
                                  ),
                                ),
                              ),
                            ),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListBoard(
                        child: shown.isEmpty
                            ? Center(
                                child: (_svc.loading || _svc.loadingMore)
                                    ? const CircularProgressIndicator(color: AppColors.red)
                                    : Text(
                                        _svc.error ?? 'Produk tidak ditemukan',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w600,
                                          color: p.onSurface,
                                        ),
                                      ),
                              )
                            : ScrollConfiguration(
                                behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
                                child: Scrollbar(
                                  controller: _scroll,
                                  thickness: 3,
                                  radius: const Radius.circular(8),
                                  child: ListView.separated(
                                    controller: _scroll,
                                    physics: const ClampingScrollPhysics(),
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    itemCount: shown.length + (_svc.loadingMore ? 1 : 0),
                                    separatorBuilder: (_, _) => const ListBoardDivider(),
                                    itemBuilder: (_, i) => i == shown.length
                                        ? const Padding(
                                            padding: EdgeInsets.all(16),
                                            child: Center(
                                              child: SizedBox(
                                                width: 24,
                                                height: 24,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: AppColors.red,
                                                ),
                                              ),
                                            ),
                                          )
                                        : _Row(
                                            product: shown[i],
                                            onTap: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => ProductDetailScreen(
                                                  product: shown[i],
                                                  canEdit: false,
                                                ),
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                    // 2 item bertumpuk di sisi kiri
                    ListStatFooter(
                      items: [
                        ListStatItem('Available', _svc.stat('available')),
                        ListStatItem('Near Expired', _svc.stat('near_expired')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
}

class _Row extends StatelessWidget {
  const _Row({required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final p = product;
    final out = p.stock == 0;
    final exp = p.nearestExpiry;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(children: [
          ProductThumb(p.photoUrl),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                p.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: pal.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text.rich(
                TextSpan(
                  style: GoogleFonts.poppins(fontSize: 11.5, color: pal.onSurfaceMuted),
                  children: [
                    TextSpan(text: '${p.sku} · EXP. '),
                    TextSpan(
                      text: exp == null ? '-' : fmtDate(exp),
                      style: p.nearExpired
                          ? const TextStyle(color: AppColors.red, fontWeight: FontWeight.w600)
                          : null,
                    ),
                  ],
                ),
              ),
            ]),
          ),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Container(
              width: 72,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: AppColors.grey, borderRadius: BorderRadius.circular(8)),
              child: Text(
                out ? 'Out of stock' : '${p.stock} ${p.unit}',
                style: GoogleFonts.poppins(
                  fontSize: out ? 9.5 : 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              fmtRp(p.price),
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: pal.onSurface,
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}