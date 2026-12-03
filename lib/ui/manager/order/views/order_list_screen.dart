import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:sfa_mobile/data/models/order.dart';
import 'package:sfa_mobile/data/services/order_service.dart';
import 'package:sfa_mobile/ui/core/theme/app_colors.dart';
import 'package:sfa_mobile/ui/core/theme/app_text_styles.dart';
import 'package:sfa_mobile/ui/core/theme/app_theme.dart';
import 'package:sfa_mobile/ui/manager/order/widgets/order_detail_sheet.dart';
import 'package:sfa_mobile/ui/manager/order/widgets/order_filter_bar.dart';
import 'package:sfa_mobile/ui/manager/order/widgets/order_summary.dart';
import 'package:sfa_mobile/ui/manager/order/widgets/order_tile.dart';
import 'package:sfa_mobile/ui/core/widgets/manager_header.dart';

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  final _service = OrderService();
  List<Order> _orders = const [];
  OrderSummaryCount _summary = OrderSummaryCount.zero;
  bool _loading = true;
  String? _error;
  String? _period; // kunci periode di OrderFilterBar, null = semua waktu
  OrderStatus? _status; // null = semua status

  @override
  void initState() {
    super.initState();
    _load();
  }

  final _search = TextEditingController();
  bool _searchOpen = false;
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toggleSearch() => setState(() {
    _searchOpen = !_searchOpen;
    if (!_searchOpen) {
      _search.clear();
      _query = '';
    }
  });

  String _orderText(Order o) => '${o.storeName} ${o.salesName ?? ''} ${o.invoice ?? ''}'.toLowerCase();

  List<Order> get _shown => _query.isEmpty
      ? _orders
      : _orders.where((o) => _orderText(o).contains(_query)).toList();

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    OrderResult? result;
    String? error;
    try {
      result = await _service.fetch(period: _period, status: _status?.name);
    } on DioException catch (e) {
      error = OrderService.errorMessage(e);
    } catch (e) {
      debugPrint('$e');
      error = 'Data order tidak terbaca';
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = error;
      _orders = result?.orders ?? _orders;
      _summary = result?.summary ?? _summary;
    });
  }

  void _setFilter(VoidCallback change) {
    change();
    _load();
  }

  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> _review(Future<void> Function() action) async {
    try {
      await action();
      _load();
      return null;
    } on DioException catch (e) {
      return OrderService.errorMessage(e);
    }
  }

  void _pickStatus() => showModalBottomSheet(
    context: context,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final s in [null, ...OrderStatus.values])
          ListTile(
            title: Text(s?.label ?? 'Semua'),
            selected: s == _status,
            onTap: () {
              Navigator.pop(ctx);
              _setFilter(() => _status = s);
            },
          ),
      ],
    ),
  );

  Widget _body() {
    final p = context.palette;
    final textStyle = TextStyle(color: p.text);

    if (_loading) {
      return Center(child: CircularProgressIndicator(color: p.text));
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: textStyle),
            TextButton(
              onPressed: _load,
              style: TextButton.styleFrom(foregroundColor: p.text),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }
    final orders = _shown;
    if (orders.isEmpty) {
      return Center(child: Text('Belum ada order', style: textStyle));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: p.isDark ? BorderSide.none : BorderSide(color: p.divider),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListView.separated(
          padding: EdgeInsets.zero,
          itemCount: orders.length,
          separatorBuilder: (_, _) => Divider(height: 1, color: p.divider),
          itemBuilder: (_, i) {
            final o = orders[i];
            return InkWell(
              onTap: () => showOrderDetail(
                context,
                o,
                onAccept: () => _review(() => _service.accept(o.id!)),
                onReject: (reason) =>
                    _review(() => _service.reject(o.id!, reason)),
              ),
              child: OrderTile(number: i + 1, order: o, showSales: true),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ThemedPage(
      child: SafeArea(
        child: Column(
          children: [
            ManagerHeader(
              title: 'Order',
              searchOpen: _searchOpen,
              searchController: _search,
              onSearchToggle: _toggleSearch,
              onSearchChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              searchHint: 'Cari order...',
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: OrderFilterBar(
                selected: _period,
                onSelected: (v) =>
                    _setFilter(() => _period = _period == v ? null : v),
                onStatusTap: _pickStatus,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(child: _body()),
            const SizedBox(height: 14),
            OrderSummary(
              all: _summary.all,
              pending: _summary.pending,
              accepted: _summary.accepted,
              rejected: _summary.rejected,
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}