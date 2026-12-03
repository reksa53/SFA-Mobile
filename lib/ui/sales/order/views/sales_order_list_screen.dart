import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:sfa_mobile/data/models/customer_store.dart';
import 'package:sfa_mobile/data/models/order.dart';
import 'package:sfa_mobile/data/services/customer_service.dart';
import 'package:sfa_mobile/data/services/order_service.dart';
import 'package:sfa_mobile/ui/core/theme/app_colors.dart';
import 'package:sfa_mobile/ui/core/theme/app_text_styles.dart';
import 'package:sfa_mobile/ui/core/theme/app_theme.dart';
import 'package:sfa_mobile/ui/core/widgets/manager_header.dart';
import 'package:sfa_mobile/ui/manager/order/widgets/order_summary.dart';
import 'package:sfa_mobile/ui/manager/order/widgets/order_tile.dart';
import 'package:sfa_mobile/ui/sales/order/views/order_cart_screen.dart';
import 'package:sfa_mobile/ui/sales/order/widgets/store_picker_dialog.dart';

class SalesOrderListScreen extends StatefulWidget {
  const SalesOrderListScreen({super.key});

  @override
  State<SalesOrderListScreen> createState() => _SalesOrderListScreenState();
}

class _SalesOrderListScreenState extends State<SalesOrderListScreen> {
  final _orderService = OrderService();
  final _customerService = CustomerService();
  bool _loading = true;
  String? _error;
  List<Order> _orders = const [];
  OrderSummaryCount _summary = OrderSummaryCount.zero;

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

  String _orderText(Order o) => '${o.storeName} ${o.invoice ?? ''}'.toLowerCase();

  List<Order> get _shown => _query.isEmpty
      ? _orders
      : _orders.where((o) => _orderText(o).contains(_query)).toList();

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _orderService.fetch();
      if (!mounted) return;
      setState(() {
        _orders = result.orders;
        _summary = result.summary;
        _loading = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = OrderService.errorMessage(e);
        _loading = false;
      });
    }
  }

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

    _load();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order terkirim')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final shown = _shown;

    return ThemedPage(
      child: SafeArea(
        child: Column(
          children: [
            ManagerHeader(
              title: 'Sales Order',
              searchOpen: _searchOpen,
              searchController: _search,
              onSearchToggle: _toggleSearch,
              onSearchChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              searchHint: 'Cari order...',
            ),
            const SizedBox(height: 4),
            Expanded(
              child: _loading
                  ? Center(child: CircularProgressIndicator(color: p.text))
                  : _error != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_error!, style: TextStyle(color: p.text)),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: _load,
                            style: TextButton.styleFrom(
                              foregroundColor: p.text,
                            ),
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: p.surface,
                              borderRadius: BorderRadius.circular(24),
                              border: p.surfaceBorder,
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: ListView.separated(
                              padding: EdgeInsets.zero,
                              itemCount: shown.length,
                              separatorBuilder: (_, _) =>
                                  Divider(height: 1, color: p.divider),
                              itemBuilder: (_, i) => OrderTile(
                                number: i + 1,
                                order: shown[i],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Column(
                                children: [
                                  OrderStat(
                                    label: 'Semua order',
                                    value: _summary.all,
                                  ),
                                  const SizedBox(height: 8),
                                  OrderStat(
                                    label: 'disetujui',
                                    value: _summary.accepted,
                                  ),
                                ],
                              ),
                              FilledButton(
                                onPressed: _addOrder,
                                style: FilledButton.styleFrom(
                                  backgroundColor: p.surface,
                                  side: p.isDark
                                      ? null
                                      : BorderSide(color: p.divider),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text(
                                  'Add Order',
                                  style: AppTextStyles.navLabel.copyWith(
                                    fontSize: 14,
                                    color: AppColors.red,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}