import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sfa_mobile/data/models/order.dart';
import 'package:sfa_mobile/data/services/order_service.dart';
import 'package:sfa_mobile/ui/core/theme/app_colors.dart';
import 'package:sfa_mobile/ui/core/theme/app_theme.dart';
import 'package:sfa_mobile/ui/core/widgets/list_board.dart';
import 'package:sfa_mobile/ui/core/widgets/manager_header.dart';
import 'package:sfa_mobile/ui/manager/order/widgets/order_detail_sheet.dart';
import 'package:sfa_mobile/ui/manager/order/widgets/order_filter_bar.dart';
import 'package:sfa_mobile/ui/manager/order/widgets/order_summary.dart';
import 'package:sfa_mobile/ui/manager/order/widgets/order_tile.dart';
import 'package:sfa_mobile/data/services/order_pager.dart';

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  final _pager = OrderPager();
  final _service = OrderService();
  final _scroll = ScrollController();
  final _search = TextEditingController();
  bool _searchOpen = false;
  String _query = '';
  String? _period; // kunci periode di OrderFilterBar, null = semua waktu
  OrderStatus? _status; // null = semua status

  @override
  void initState() {
    super.initState();
    _pager.reload();
    // dekat dasar list: ambil halaman berikutnya
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 300) _pager.loadMore();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    _pager.dispose();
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
      ? _pager.orders
      : _pager.orders.where((o) => _orderText(o).contains(_query)).toList();

  Future<void> _setFilter(VoidCallback change) async {
    change();
    _pager
      ..period = _period
      ..status = _status?.name;
    await _pager.reload();
    if (_query.isNotEmpty) _pager.loadAll();
  }

  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> _review(Future<void> Function() action) async {
    try {
      await action();
      _pager.refresh();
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
    final textStyle = GoogleFonts.poppins(color: p.onSurface);

    if (_pager.loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.red));
    }
    if (_pager.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_pager.error!, style: textStyle),
            TextButton(
              onPressed: _pager.reload,
              style: TextButton.styleFrom(foregroundColor: AppColors.red),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }
    final orders = _shown;
    if (orders.isEmpty) {
      return Center(
        child: _pager.loadingMore
            ? const CircularProgressIndicator(color: AppColors.red)
            : Text('Belum ada order', style: textStyle),
      );
    }
    return ListView.separated(
      controller: _scroll,
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: orders.length + (_pager.loadingMore ? 1 : 0),
      separatorBuilder: (_, _) => const ListBoardDivider(),
      itemBuilder: (_, i) {
        if (i == orders.length) return const ListLoadingRow();
        final o = orders[i];
        return InkWell(
          onTap: () => showOrderDetail(
            context,
            o,
            onAccept: () => _review(() => _service.accept(o.id!)),
            onReject: (reason) => _review(() => _service.reject(o.id!, reason)),
          ),
          child: OrderTile(number: i + 1, order: o, showSales: true),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _pager,
        builder: (context, _) {
          final p = context.palette;
          final s = _pager.summary;
          return ThemedPage(
            child: Scaffold(
              backgroundColor: p.bg,
              body: SafeArea(
                child: Column(
                  children: [
                    ManagerHeader(
                      title: 'Order',
                      searchOpen: _searchOpen,
                      searchController: _search,
                      onSearchToggle: _toggleSearch,
                      onSearchChanged: (v) {
                        setState(() => _query = v.trim().toLowerCase());
                        if (_query.isNotEmpty) _pager.loadAll();
                      },
                      searchHint: 'Cari order...',
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: OrderFilterBar(
                        selected: _period,
                        onSelected: (v) => _setFilter(() => _period = _period == v ? null : v),
                        onStatusTap: _pickStatus,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(child: ListBoard(child: _body())),
                    OrderSummary(
                      all: s.all,
                      pending: s.pending,
                      accepted: s.accepted,
                      rejected: s.rejected,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
}