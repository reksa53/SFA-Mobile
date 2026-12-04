import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/order.dart';
import 'order_service.dart';

/// Daftar order berhalaman (15 per halaman). Halaman berikutnya dimuat lewat
/// [loadMore] saat list di-scroll mendekati dasar.
class OrderPager extends ChangeNotifier {
  final _service = OrderService();

  List<Order> orders = const [];
  OrderSummaryCount summary = OrderSummaryCount.zero;
  bool loading = true;
  bool loadingMore = false;
  String? error;
  String? period;
  String? status;

  int _page = 0;
  int _lastPage = 1;
  int _gen = 0; // naik tiap reload/refresh, supaya respons lama dibuang
  Future<void>? _more;
  bool _disposed = false;

  bool get hasMore => _page < _lastPage;

  Future<OrderResult> _get(int page) =>
      _service.fetch(period: period, status: status, page: page);

  String _message(Object e) {
    if (e is DioException) return OrderService.errorMessage(e);
    debugPrint('$e');
    return 'Data order tidak terbaca';
  }

  void _apply(OrderResult r, List<Order> list) {
    orders = list;
    summary = r.summary;
    _page = r.page;
    _lastPage = r.lastPage;
  }

  /// Mulai dari halaman 1 dengan spinner (buka layar, ganti filter).
  Future<void> reload() async {
    final gen = ++_gen;
    loading = true;
    loadingMore = false;
    error = null;
    notifyListeners();
    try {
      final r = await _get(1);
      if (gen != _gen) return;
      _apply(r, r.orders);
    } catch (e) {
      if (gen != _gen) return;
      error = _message(e);
    }
    loading = false;
    notifyListeners();
  }

  /// Halaman berikutnya. Aman dipanggil berulang: yang sedang berjalan dipakai ulang.
  Future<void> loadMore() {
    if (loading || !hasMore) return Future.value();
    return _more ??= _next().whenComplete(() => _more = null);
  }

  Future<void> _next() async {
    final gen = _gen;
    loadingMore = true;
    notifyListeners();
    try {
      final r = await _get(_page + 1);
      if (gen != _gen) return;
      _apply(r, [...orders, ...r.orders]);
    } catch (e) {
      if (gen != _gen) return;
      debugPrint('$e'); // gagal: daftar tetap, dicoba lagi saat di-scroll
    }
    loadingMore = false;
    notifyListeners();
  }

  /// Pencarian jalan di aplikasi, jadi semua halaman harus termuat.
  Future<void> loadAll() async {
    while (hasMore && !loading) {
      final before = _page;
      await loadMore();
      if (_page == before) break; // gagal atau di-reset
    }
  }

  /// Muat ulang diam-diam (tanpa spinner) sampai halaman yang sudah terbuka,
  /// supaya posisi scroll tidak lompat. Dipakai setelah accept/reject.
  Future<void> refresh() async {
    final gen = ++_gen;
    final upto = _page < 1 ? 1 : _page;
    try {
      OrderResult? last;
      final all = <Order>[];
      for (var p = 1; p <= upto; p++) {
        last = await _get(p);
        if (gen != _gen) return;
        all.addAll(last.orders);
        if (p >= last.lastPage) break;
      }
      _apply(last!, all);
      error = null;
    } catch (e) {
      if (gen != _gen) return;
      error = _message(e);
    }
    loading = false;
    loadingMore = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }
}