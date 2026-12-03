import 'package:flutter/material.dart';

import '../../../data/models/product.dart';
import '../../../data/services/product_service.dart';
import '/utils/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '/ui/core/widgets/common.dart';
import 'product_detail_screen.dart';
import 'product_form_screen.dart';

enum _Status { available, outOfStock, nearExpired }

const _statusLabel = {
  _Status.available: 'Available',
  _Status.outOfStock: 'Out of stock',
  _Status.nearExpired: 'Near expired',
};

const _statusIcon = {
  _Status.available: Icons.check_circle_outline,
  _Status.outOfStock: Icons.remove_shopping_cart_outlined,
  _Status.nearExpired: Icons.schedule,
};

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key, this.canEdit = true});

  final bool canEdit; // sales = false (hanya baca)

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _svc = ProductService.instance;
  final _search = TextEditingController();
  final _scroll = ScrollController();
  bool _searching = false;
  final _brands = <String>{};
  final _cats = <String>{};
  _Status? _status;

  @override
  void initState() {
    super.initState();
    _svc.loadFirstPage();
    // dekat dasar list: ambil halaman berikutnya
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

  bool get _filtered => _brands.isNotEmpty || _cats.isNotEmpty || _status != null;

  bool _match(Product p) {
    final q = _search.text.trim().toLowerCase();
    if (q.isNotEmpty && !p.name.toLowerCase().contains(q) && !p.sku.toLowerCase().contains(q)) {
      return false;
    }
    if (_brands.isNotEmpty && !_brands.contains(p.brand)) return false;
    if (_cats.isNotEmpty && !_cats.contains(p.category)) return false;
    return switch (_status) {
      null => true,
      _Status.available => p.stock > 0,
      _Status.outOfStock => p.stock == 0,
      _Status.nearExpired => p.nearExpired,
    };
  }

  void _flipBrand(String b) {
    if (!_brands.remove(b)) _brands.add(b);
    _cats.retainAll(_svc.categoriesFor(_brands)); // kategori ikut menyempit
    // filter jalan di aplikasi, jadi semua halaman harus ada
    if (_brands.isNotEmpty) Future.microtask(_svc.loadRest);
  }

  void _flipCat(String c) {
    if (!_cats.remove(c)) _cats.add(c);
  }

  void _toggleSearch() => setState(() {
        _searching = !_searching;
        if (!_searching) _search.clear();
      });

  void _openAdd() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProductFormScreen()),
      );

  void _openFilter() {
    _svc.loadRest(); // kategori dan hasil filter dihitung dari produk yang termuat
    showAppSheet<void>(
      context,
      (_) => ListenableBuilder(
        listenable: _svc, // sheet ikut terbarui saat halaman selesai dimuat
        builder: (_, __) => StatefulBuilder(builder: (ctx, setSheet) {
          void upd(VoidCallback f) {
            setState(f);
            setSheet(() {});
          }

          return SheetFrame(
            title: 'Filter',
            action: 'Reset',
            onAction: () => upd(() {
              _brands.clear();
              _cats.clear();
              _status = null;
            }),
            child: Column(children: [
              SheetBox(
                title: 'Brand',
                child: Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final b in _svc.chipBrands)
                    PillChip(
                      label: b,
                      selected: _brands.contains(b),
                      showClose: true,
                      onTap: () => upd(() => _flipBrand(b)),
                    ),
                ]),
              ),
              SheetBox(
                title: 'Kategori',
                caption: 'sesuai brand terpilih',
                child: Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final c in _svc.categoriesFor(_brands))
                    PillChip(
                      label: c,
                      icon: categoryIcon(c),
                      selected: _cats.contains(c),
                      showClose: true,
                      onTap: () => upd(() => _flipCat(c)),
                    ),
                ]),
              ),
              SheetBox(
                title: 'Status',
                child: Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final s in _Status.values)
                    PillChip(
                      label: _statusLabel[s]!,
                      icon: _statusIcon[s],
                      selected: _status == s,
                      showClose: true,
                      onTap: () => upd(() => _status = _status == s ? null : s),
                    ),
                ]),
              ),
            ]),
          );
        }),
      ),
      maxHeightFactor: 0.5, // sheet filter setengah layar, isinya scroll di dalam
    );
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
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(
                      child: _searching
                          ? Container(
                              height: 44,
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                color: p.surface,
                                border: p.surfaceBorder,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: TextField(
                                controller: _search,
                                autofocus: true,
                                onChanged: (v) {
                                  setState(() {});
                                  if (v.trim().isNotEmpty) _svc.loadRest();
                                },
                                style: kInputStyle,
                                decoration: const InputDecoration(
                                  hintText: 'Cari nama atau SKU...',
                                  hintStyle: TextStyle(color: kTextMuted),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(vertical: 13),
                                ),
                              ),
                            )
                          : Text(
                              'Product List',
                              style: TextStyle(color: p.text, fontSize: 32, fontWeight: FontWeight.bold),
                            ),
                    ),
                    const SizedBox(width: 10),
                    _IconBtn(
                      icon: _searching ? Icons.close : Icons.search,
                      bg: p.surface,
                      fg: p.onSurface,
                      border: p.surfaceBorder,
                      onTap: _toggleSearch,
                    ),
                    if (widget.canEdit) ...[
                      const SizedBox(width: 10),
                      _IconBtn(icon: Icons.add, bg: AppColors.red, fg: AppColors.white, onTap: _openAdd),
                    ],
                  ]),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(children: [
                          for (final b in _svc.chipBrands)
                            GestureDetector(
                              onTap: () => setState(() => _flipBrand(b)),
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
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: _brands.contains(b) ? AppColors.white : p.onSurface,
                                  ),
                                ),
                              ),
                            ),
                        ]),
                      ),
                    ),
                    const SizedBox(width: 12), // jarak chip brand ke tombol Filter
                    GestureDetector(
                      onTap: _openFilter,
                      child: Row(children: [
                        Icon(Icons.tune, color: p.text, size: 16),
                        const SizedBox(width: 4),
                        Text('Filter', style: TextStyle(color: p.text, fontSize: 12)),
                        if (_filtered) ...[
                          const SizedBox(width: 4),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(color: AppColors.red, shape: BoxShape.circle),
                          ),
                        ],
                      ]),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(color: p.surface, border: p.surfaceBorder, borderRadius: BorderRadius.circular(24)),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: shown.isEmpty
                            ? Center(
                                child: (_svc.loading || _svc.loadingMore)
                                    ? const CircularProgressIndicator(color: AppColors.red)
                                    : Text(
                                        _svc.error ?? 'Produk tidak ditemukan',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.black),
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
                                    separatorBuilder: (_, __) =>
                                        const Divider(height: 1, indent: 14, endIndent: 14),
                                    itemBuilder: (_, i) => i == shown.length
                                        ? const Padding(
                                            padding: EdgeInsets.all(16),
                                            child: Center(
                                              child: SizedBox(
                                                width: 24,
                                                height: 24,
                                                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.red),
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
                                                  canEdit: widget.canEdit,
                                                ),
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // angka dari server (semua produk), bukan dari halaman yang sudah termuat
                  Row(children: [
                    Expanded(
                      child: Column(children: [
                        _Stat('All Product', _svc.stat('total')),
                        const SizedBox(height: 8),
                        _Stat('Near Expired', _svc.stat('near_expired')),
                      ]),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(children: [
                        _Stat('Available', _svc.stat('available')),
                        const SizedBox(height: 8),
                        _Stat('Out of Stock', _svc.stat('out_of_stock')),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: 16),
                ]),
              ),
            ),
            ),
          );
        },
      );
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({required this.icon, required this.bg, required this.fg, required this.onTap, this.border});

  final IconData icon;
  final Color bg;
  final Color fg;
  final Border? border;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: bg, border: border, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: fg),
        ),
      );
}

class _Row extends StatelessWidget {
  const _Row({required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final out = p.stock == 0;
    final exp = p.nearestExpiry;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(children: [
          ProductThumb(p.photoUrl),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.black)),
              const SizedBox(height: 2),
              Text.rich(
                TextSpan(
                  style: const TextStyle(fontSize: 11, color: kTextMuted),
                  children: [
                    TextSpan(text: '${p.sku} · EXP. '),
                    TextSpan(
                      text: exp == null ? '-' : fmtDate(exp),
                      style: p.nearExpired
                          ? const TextStyle(color: AppColors.red, fontWeight: FontWeight.bold)
                          : null,
                    ),
                  ],
                ),
              ),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Container(
              width: 72,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: AppColors.grey, borderRadius: BorderRadius.circular(8)),
              child: Text(
                out ? 'Out of stock' : '${p.stock} ${p.unit}',
                style: TextStyle(fontSize: out ? 10 : 13, fontWeight: FontWeight.bold, color: AppColors.black),
              ),
            ),
            const SizedBox(height: 4),
            Text(fmtRp(p.price),
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.black)),
          ]),
        ]),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(children: [
      Expanded(child: Text(label, style: TextStyle(color: p.text, fontSize: 13))),
      Container(
        width: 32,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: p.glassChip, borderRadius: BorderRadius.circular(8)),
        child: Text('$value', style: TextStyle(color: p.text, fontSize: 11)),
      ),
    ]);
  }
}