import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sfa_mobile/data/models/customer_store.dart';
import 'package:sfa_mobile/data/services/customer_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/list_board.dart';
import '../../core/widgets/manager_header.dart';
import '../../manager/customer/add_customer_screen.dart';
import '../../manager/customer/customer_detail_screen.dart';
import '../../manager/customer/customer_list_widgets.dart';

// Supaya file lain yang mengimpor layar ini tetap menemukan CustomerStore.
export 'package:sfa_mobile/data/models/customer_store.dart';

class SalesCustomerListScreen extends StatefulWidget {
  const SalesCustomerListScreen({super.key, this.canEdit = false});

  /// Manager = true. Sales = false: hanya daftar customer yang ditugaskan
  /// ke sales itu (dibatasi server), tanpa tombol tambah, detail read-only.
  final bool canEdit;

  @override
  State<SalesCustomerListScreen> createState() => _SalesCustomerListScreenState();
}

class _SalesCustomerListScreenState extends State<SalesCustomerListScreen> {
  final _service = CustomerService();
  List<CustomerStore> _stores = const [];
  bool _loading = true;
  bool _failed = false;
  final _search = TextEditingController();
  bool _searching = false;
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await _service.fetchAll();
      if (!mounted) return;
      setState(() {
        _stores = data;
        _loading = false;
        _failed = false;
      });
    } catch (e) {
      debugPrint('LOAD CUSTOMERS ERROR: $e');
      if (!mounted) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  void _retry() {
    setState(() {
      _loading = true;
      _failed = false;
    });
    _load();
  }

  List<CustomerStore> get _filtered {
    if (_query.isEmpty) return _stores;
    final q = _query.toLowerCase();
    return _stores
        .where(
          (s) =>
              s.storeName.toLowerCase().contains(q) ||
              s.ownerName.toLowerCase().contains(q) ||
              s.address.toLowerCase().contains(q),
        )
        .toList();
  }

  void _toggleSearch() {
    setState(() {
      _searching = !_searching;
      if (!_searching) {
        _query = '';
        _search.clear();
      }
    });
  }

  Future<void> _onAddStore() async {
    final added = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const AddCustomerScreen()));
    if (added == true) _load();
  }

  Future<void> _openDetail(CustomerStore store) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            CustomerDetailScreen(store: store, canEdit: widget.canEdit),
      ),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final stores = _filtered;
    return ThemedPage(
      child: Scaffold(
        backgroundColor: p.bg,
        body: SafeArea(
          child: Column(
            children: [
              ManagerHeader(
                title: 'Customer',
                searchOpen: _searching,
                searchController: _search,
                onSearchToggle: _toggleSearch,
                onSearchChanged: (v) => setState(() => _query = v),
                searchHint: 'Search store...',
                actions: [
                  if (widget.canEdit)
                    GestureDetector(
                      onTap: _onAddStore,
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
              Expanded(
                child: ListBoard(
                  child: _buildBody(stores),
                ),
              ),
              ListStatFooter(
                items: [
                  ListStatItem(
                    widget.canEdit ? 'All Store' : 'My Store',
                    _stores.length,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(List<CustomerStore> stores) {
    final p = context.palette;
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.red),
      );
    }
    if (_failed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Failed to load customers',
              style: GoogleFonts.poppins(color: p.onSurface),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _retry,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.red,
                shape: const StadiumBorder(),
              ),
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }
    if (stores.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            _stores.isEmpty
                ? (widget.canEdit
                      ? 'No customers yet'
                      : 'No customers have been assigned to you yet')
                : 'No store found',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(color: p.onSurface),
          ),
        ),
      );
    }
    return RefreshIndicator(
      color: AppColors.red,
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 4),
        itemCount: stores.length,
        separatorBuilder: (_, _) => const ListBoardDivider(),
        itemBuilder: (_, i) => CustomerStoreRow(
          store: stores[i],
          onTap: () => _openDetail(stores[i]),
        ),
      ),
    );
  }
}