

int _int(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

DateTime? _date(dynamic v) =>
    v is String && v.isNotEmpty ? DateTime.tryParse(v)?.toLocal() : null;

Map<String, dynamic> _map(dynamic v) =>
    v is Map ? v.cast<String, dynamic>() : const <String, dynamic>{};

List<Map<String, dynamic>> _list(dynamic v) =>
    v is List ? v.map(_map).toList() : const [];

class VisitStats {
  const VisitStats({
    required this.total,
    required this.done,
    required this.pending,
    required this.overdue,
    required this.missed,
  });

  final int total;
  final int done;
  final int pending;
  final int overdue;
  final int missed;

  factory VisitStats.fromJson(Map<String, dynamic> j) => VisitStats(
    total: _int(j['total']),
    done: _int(j['done']),
    pending: _int(j['pending']),
    overdue: _int(j['overdue']),
    missed: _int(j['missed']),
  );
}

/// Order bulan berjalan + omzet dari order accepted.
class OrderStats {
  const OrderStats({
    required this.all,
    required this.pending,
    required this.accepted,
    required this.rejected,
    required this.revenue,
  });

  final int all;
  final int pending;
  final int accepted;
  final int rejected;
  final int revenue;

  factory OrderStats.fromJson(Map<String, dynamic> j) => OrderStats(
    all: _int(j['all']),
    pending: _int(j['pending']),
    accepted: _int(j['accepted']),
    rejected: _int(j['rejected']),
    revenue: _int(j['revenue']),
  );
}

// ───────────── Manager ─────────────

class PendingOrder {
  const PendingOrder({
    required this.id,
    required this.customer,
    required this.sales,
    required this.total,
    this.createdAt,
  });

  final int id;
  final String customer;
  final String sales;
  final int total;
  final DateTime? createdAt;

  factory PendingOrder.fromJson(Map<String, dynamic> j) => PendingOrder(
    id: _int(j['id']),
    customer: '${j['customer'] ?? '-'}',
    sales: '${j['sales'] ?? '-'}',
    total: _int(j['total']),
    createdAt: _date(j['created_at']),
  );
}

class BehindSales {
  const BehindSales({
    required this.id,
    required this.name,
    required this.overdue,
  });

  final int id;
  final String name;
  final int overdue;

  factory BehindSales.fromJson(Map<String, dynamic> j) => BehindSales(
    id: _int(j['id']),
    name: '${j['name'] ?? '-'}',
    overdue: _int(j['overdue']),
  );
}

/// Omzet satu bulan (untuk grafik tren).
class RevenuePoint {
  const RevenuePoint({
    required this.month,
    required this.revenue,
    required this.orders,
  });

  /// Tanggal 1 bulan yang bersangkutan.
  final DateTime month;
  final int revenue;
  final int orders;

  factory RevenuePoint.fromJson(Map<String, dynamic> j) {
    final parts = '${j['month']}'.split('-');
    final year = int.tryParse(parts.first) ?? 1970;
    final mon = parts.length > 1 ? int.tryParse(parts[1]) ?? 1 : 1;
    return RevenuePoint(
      month: DateTime(year, mon),
      revenue: _int(j['revenue']),
      orders: _int(j['orders']),
    );
  }
}

/// Kinerja satu sales bulan ini (dari order accepted).
class SalesPerformance {
  const SalesPerformance({
    required this.id,
    required this.name,
    required this.revenue,
    required this.quantity,
    required this.orders,
  });

  final int id;
  final String name;
  final int revenue;

  /// Total barang (box) yang terjual.
  final int quantity;
  final int orders;

  factory SalesPerformance.fromJson(Map<String, dynamic> j) => SalesPerformance(
    id: _int(j['id']),
    name: '${j['name'] ?? '-'}',
    revenue: _int(j['revenue']),
    quantity: _int(j['quantity']),
    orders: _int(j['orders']),
  );
}

class ManagerDashboard {
  const ManagerDashboard({
    required this.orders,
    required this.revenueTrend,
    required this.salesPerformance,
    required this.pendingTotal,
    required this.pendingList,
    required this.visitsToday,
    required this.visitsMonth,
    required this.behindSales,
    required this.customersTotal,
    required this.customersUnassigned,
    required this.salesTotal,
    required this.outOfStock,
    required this.nearExpiredBatches,
    required this.nearExpiryDays,
  });

  final OrderStats orders;
  final List<RevenuePoint> revenueTrend;
  final List<SalesPerformance> salesPerformance;
  final int pendingTotal;
  final List<PendingOrder> pendingList;
  final VisitStats visitsToday;
  final VisitStats visitsMonth;
  final List<BehindSales> behindSales;
  final int customersTotal;
  final int customersUnassigned;
  final int salesTotal;
  final int outOfStock;
  final int nearExpiredBatches;
  final int nearExpiryDays;

  factory ManagerDashboard.fromJson(Map<String, dynamic> j) {
    final orders = _map(j['orders']);
    final visits = _map(j['visits']);
    final customers = _map(j['customers']);
    final stock = _map(j['stock']);

    return ManagerDashboard(
      orders: OrderStats.fromJson(orders),
      revenueTrend: _list(j['revenue_trend'])
          .map(RevenuePoint.fromJson)
          .toList(),
      salesPerformance: _list(j['sales_performance'])
          .map(SalesPerformance.fromJson)
          .toList(),
      pendingTotal: _int(orders['pending_total']),
      pendingList: _list(orders['pending_list'])
          .map(PendingOrder.fromJson)
          .toList(),
      visitsToday: VisitStats.fromJson(_map(visits['today'])),
      visitsMonth: VisitStats.fromJson(_map(visits['month'])),
      behindSales: _list(visits['behind_sales'])
          .map(BehindSales.fromJson)
          .toList(),
      customersTotal: _int(customers['total']),
      customersUnassigned: _int(customers['unassigned']),
      salesTotal: _int(j['sales_total']),
      outOfStock: _int(stock['out_of_stock']),
      nearExpiredBatches: _int(stock['near_expired_batches']),
      nearExpiryDays: _int(stock['near_expiry_days']),
    );
  }
}

// ───────────── Sales ─────────────

class TodayVisit {
  const TodayVisit({
    required this.id,
    required this.status,
    required this.customerId,
    required this.customerName,
    this.customerAddress,
  });

  final int id;

  /// 'scheduled' | 'visited' | 'not_visited'
  final String status;
  final int? customerId;
  final String customerName;
  final String? customerAddress;

  factory TodayVisit.fromJson(Map<String, dynamic> j) {
    final c = _map(j['customer']);
    return TodayVisit(
      id: _int(j['id']),
      status: '${j['status'] ?? 'scheduled'}',
      customerId: c['id'] == null ? null : _int(c['id']),
      customerName: '${c['name'] ?? '-'}',
      customerAddress: c['address'] as String?,
    );
  }
}

class InactiveCustomer {
  const InactiveCustomer({
    required this.id,
    required this.name,
    this.address,
    this.daysSince,
  });

  final int id;
  final String name;
  final String? address;

  /// Null = belum pernah order.
  final int? daysSince;

  factory InactiveCustomer.fromJson(Map<String, dynamic> j) => InactiveCustomer(
    id: _int(j['id']),
    name: '${j['name'] ?? '-'}',
    address: j['address'] as String?,
    daysSince: j['days_since'] == null ? null : _int(j['days_since']),
  );
}

/// Penjualan satu customer bulan ini (dari order sales yang bersangkutan).
class CustomerSales {
  const CustomerSales({
    required this.id,
    required this.name,
    required this.revenue,
    required this.quantity,
    required this.orders,
  });

  final int id;
  final String name;
  final int revenue;
  final int quantity;
  final int orders;

  factory CustomerSales.fromJson(Map<String, dynamic> j) => CustomerSales(
    id: _int(j['id']),
    name: '${j['name'] ?? '-'}',
    revenue: _int(j['revenue']),
    quantity: _int(j['quantity']),
    orders: _int(j['orders']),
  );
}

/// Peringkat sales pada satu metrik (omzet atau kunjungan).
class RankMetric {
  const RankMetric({
    required this.rank,
    required this.value,
    required this.top,
  });

  final int rank;

  /// Nilai sales ini.
  final int value;

  /// Nilai tertinggi di antara semua sales (tanpa nama).
  final int top;

  /// Seberapa dekat dengan yang tertinggi, 0..1.
  double get ratio => top <= 0 ? 0 : (value / top).clamp(0.0, 1.0).toDouble();

  factory RankMetric.fromJson(Map<String, dynamic> j) => RankMetric(
    rank: _int(j['rank']),
    value: _int(j['value']),
    top: _int(j['top']),
  );
}

/// Posisi sales ini di antara semua sales aktif bulan ini.
class SalesRanking {
  const SalesRanking({
    required this.total,
    required this.overallRank,
    required this.score,
    required this.active,
    required this.revenue,
    required this.visits,
    required this.revenueWeight,
    required this.visitsWeight,
  });

  final int total;
  final int overallRank;

  /// Skor gabungan 0..100.
  final double score;

  /// False kalau belum ada penjualan maupun kunjungan selesai bulan ini.
  final bool active;
  final RankMetric revenue;
  final RankMetric visits;
  final int revenueWeight;
  final int visitsWeight;

  factory SalesRanking.fromJson(Map<String, dynamic> j) {
    final w = _map(j['weights']);
    final score = j['score'];
    return SalesRanking(
      total: _int(j['total']),
      overallRank: _int(j['overall_rank']),
      score: score is num ? score.toDouble() : 0,
      active: j['active'] == true,
      revenue: RankMetric.fromJson(_map(j['revenue'])),
      visits: RankMetric.fromJson(_map(j['visits'])),
      revenueWeight: _int(w['revenue']),
      visitsWeight: _int(w['visits']),
    );
  }
}

class SalesDashboard {
  const SalesDashboard({
    required this.customersTotal,
    required this.visitsToday,
    required this.visitsMonth,
    required this.todayVisits,
    required this.orders,
    required this.inactive,
    required this.inactiveDays,
    required this.revenueTrend,
    required this.customerSales,
    required this.ranking,
  });

  final int customersTotal;
  final VisitStats visitsToday;
  final VisitStats visitsMonth;
  final List<TodayVisit> todayVisits;
  final OrderStats orders;
  final List<InactiveCustomer> inactive;
  final int inactiveDays;
  final List<RevenuePoint> revenueTrend;
  final List<CustomerSales> customerSales;
  final SalesRanking? ranking;

  factory SalesDashboard.fromJson(Map<String, dynamic> j) {
    final visits = _map(j['visits']);
    return SalesDashboard(
      customersTotal: _int(_map(j['customers'])['total']),
      visitsToday: VisitStats.fromJson(_map(visits['today'])),
      visitsMonth: VisitStats.fromJson(_map(visits['month'])),
      todayVisits: _list(j['today_visits']).map(TodayVisit.fromJson).toList(),
      orders: OrderStats.fromJson(_map(j['orders'])),
      inactive: _list(j['inactive_customers'])
          .map(InactiveCustomer.fromJson)
          .toList(),
      inactiveDays: _int(j['inactive_days']),
      revenueTrend: _list(j['revenue_trend'])
          .map(RevenuePoint.fromJson)
          .toList(),
      customerSales: _list(j['customer_sales'])
          .map(CustomerSales.fromJson)
          .toList(),
      ranking: j['ranking'] is Map
          ? SalesRanking.fromJson(_map(j['ranking']))
          : null,
    );
  }
}

/// Format rupiah ringkas: Rp 1,5 jt / Rp 2,3 M / Rp 750 rb.
String rupiahCompact(num v) {
  final neg = v < 0;
  final a = v.abs();
  String s;
  if (a >= 1000000000) {
    s = '${_trimDecimal(a / 1000000000)} M';
  } else if (a >= 1000000) {
    s = '${_trimDecimal(a / 1000000)} jt';
  } else if (a >= 1000) {
    s = '${(a / 1000).round()} rb';
  } else {
    s = a.round().toString();
  }
  return '${neg ? '-' : ''}Rp $s';
}

String _trimDecimal(num x) {
  final t = x.toStringAsFixed(1);
  return (t.endsWith('.0') ? t.substring(0, t.length - 2) : t).replaceAll(
    '.',
    ',',
  );
}
