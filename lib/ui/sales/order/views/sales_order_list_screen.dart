import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sfa_mobile/data/models/customer_store.dart';
import 'package:sfa_mobile/data/models/order.dart';
import 'package:sfa_mobile/data/services/customer_service.dart';
import 'package:sfa_mobile/data/services/order_service.dart';
import 'package:sfa_mobile/ui/core/theme/app_colors.dart';
import 'package:sfa_mobile/ui/core/theme/app_theme.dart';
import 'package:sfa_mobile/ui/core/widgets/list_board.dart';
import 'package:sfa_mobile/ui/core/widgets/manager_header.dart';
import 'package:sfa_mobile/ui/manager/order/widgets/order_summary.dart';
import 'package:sfa_mobile/ui/manager/order/widgets/order_tile.dart';
import 'package:sfa_mobile/ui/sales/order/views/order_cart_screen.dart';
import 'package:sfa_mobile/ui/sales/order/widgets/store_picker_dialog.dart';
import 'package:sfa_mobile/data/services/order_pager.dart';

class SalesOrderListScreen extends StatefulWidget {
  const SalesOrderListScreen({super.key});

  @override
  State<SalesOrderListScreen> createState() => _SalesOrderListScreenState();
}

class _SalesOrderListScreenState extends State<SalesOrderListScreen> {
  final _pager = OrderPager();
  final _customerService = CustomerService();
  final _scroll = ScrollController();
  final _search = TextEditingController();
  bool _searchOpen = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _pager.reload();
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

  String _orderText(Order o) => '${o.storeName} ${o.invoice ?? ''}'.toLowerCase();

  List<Order> get _shown => _query.isEmpty
      ? _pager.orders
      : _pager.orders.where((o) => _orderText(o).contains(_query)).toList();

  Future<void> _addOrder() async {
    List<CustomerStore> stores;
    try {
      stores = await _customerService.fetchAll();
    } on DioException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(CustomerService.errorMessage(e))),
        );
      }
      return;
    }
    if (!mounted) return;

    final store = await showStorePicker(context, stores);
    if (store == null || store.id == null || !mounted) return;

    final created = await Navigator.of(context).push<Order>(
      MaterialPageRoute(builder: (_) => OrderCartScreen(store: store)),
    );
    if (created == null || !mounted) return;

    _pager.reload();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order terkirim')),
    );
  }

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
            const SizedBox(height: 8),
            TextButton(
              onPressed: _pager.reload,
              style: TextButton.styleFrom(foregroundColor: AppColors.red),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }
    final shown = _shown;
    if (shown.isEmpty) {
      return Center(
        child: _pager.loadingMore
            ? const CircularProgressIndicator(color: AppColors.red)
            : Text('Belum ada order', style: textStyle),
      );
    }
    return ListView.separated(
      controller: _scroll,
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: shown.length + (_pager.loadingMore ? 1 : 0),
      separatorBuilder: (_, _) => const ListBoardDivider(),
      itemBuilder: (_, i) => i == shown.length
          ? const ListLoadingRow()
          : OrderTile(number: i + 1, order: shown[i]),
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
                      title: 'Sales Order',
                      searchOpen: _searchOpen,
                      searchController: _search,
                      onSearchToggle: _toggleSearch,
                      onSearchChanged: (v) {
                        setState(() => _query = v.trim().toLowerCase());
                        if (_query.isNotEmpty) _pager.loadAll();
                      },
                      searchHint: 'Cari order...',
                      actions: [
                        GestureDetector(
                          onTap: _addOrder,
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.red,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.add, color: AppColors.white),
                          ),
                        ),
                      ],
                    ),
                    Expanded(child: ListBoard(child: _body())),
                    ListStatFooter(
                      items: [
                        ListStatItem('Semua order', s.all),
                        ListStatItem('Disetujui', s.accepted),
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