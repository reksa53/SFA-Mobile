import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sfa_mobile/data/models/customer_store.dart';
import 'package:sfa_mobile/data/services/customer_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/list_board.dart';
import '../../core/widgets/manager_header.dart';
import 'add_customer_screen.dart';
import 'customer_detail_screen.dart';

// Supaya file lain yang mengimpor layar ini tetap menemukan CustomerStore.
export 'package:sfa_mobile/data/models/customer_store.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key, this.canEdit = true});

  /// Manager = true. Sales = false: hanya daftar customer yang ditugaskan
  /// ke sales itu (dibatasi server), tanpa tombol tambah, detail read-only.
  final bool canEdit;

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  final _service = CustomerService();
  List<CustomerStore> _stores = const [];
  bool _loading = true;
  bool _failed = false;
  bool _searching = false;
  String _query = '';
  final _search = TextEditingController();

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
    final added = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AddCustomerScreen()),
    );
    if (added == true) _load(); // ambil ulang dari server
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
                searchHint: 'Cari toko...',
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
              'Gagal memuat data customer',
              style: GoogleFonts.poppins(color: p.onSurface),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _retry,
              style: FilledButton.styleFrom(backgroundColor: AppColors.red),
              child: const Text('Coba lagi'),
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
                      ? 'Belum ada customer'
                      : 'Belum ada customer yang ditugaskan ke kamu')
                : 'Toko tidak ditemukan',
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
        itemBuilder: (_, i) => _StoreTile(
          store: stores[i],
          canEdit: widget.canEdit,
          onReturn: _load,
        ),
      ),
    );
  }
}

class _StoreTile extends StatelessWidget {
  const _StoreTile({
    required this.store,
    required this.canEdit,
    required this.onReturn,
  });

  final CustomerStore store;
  final bool canEdit;

  /// Dipanggil setelah kembali dari layar detail (data mungkin berubah).
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final photo = store.photoUrl;
    final detailStyle = GoogleFonts.poppins(
      fontSize: 11.5,
      fontWeight: FontWeight.w400,
      color: p.onSurfaceMuted,
    );
    return InkWell(
      onTap: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CustomerDetailScreen(store: store, canEdit: canEdit),
          ),
        );
        onReturn();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 44,
                height: 44,
                color: const Color(0xFFA8A8A8),
                child: (photo == null || photo.isEmpty)
                    ? const Icon(
                        Icons.storefront_outlined,
                        color: AppColors.white,
                        size: 22,
                      )
                    : Image.network(
                        photo,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.storefront_outlined,
                          color: AppColors.white,
                          size: 22,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.storeName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: p.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          store.ownerName.isEmpty ? '-' : store.ownerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: detailStyle,
                        ),
                      ),
                      if (store.phone.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Text(store.phone, style: detailStyle),
                      ],
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    store.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: detailStyle,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}