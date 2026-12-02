import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sfa_mobile/data/models/dashboard.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'dashboard_widgets.dart';

const _monthShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Rupiah ringkas untuk ruang sempit: Rp 850 rb, Rp 12,5 jt, Rp 1,2 M.
String rupiahCompact(num v) {
  final n = v.abs();
  String fmt(double x) {
    final s = x.toStringAsFixed(1);
    final trimmed = s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
    return trimmed.replaceAll('.', ',');
  }

  if (n >= 1e9) return 'Rp ${fmt(n / 1e9)} M';
  if (n >= 1e6) return 'Rp ${fmt(n / 1e6)} jt';
  if (n >= 1e3) return 'Rp ${fmt(n / 1e3)} rb';
  return 'Rp ${n.round()}';
}

// ═════════════════════════ Tren omzet (di kartu merah) ═════════════════════════

/// Grafik batang omzet per bulan. Dirancang untuk kartu omzet berlatar merah
/// (hero), jadi warnanya putih di kedua mode. Ketuk batang untuk memilih bulan.
class RevenueTrendChart extends StatefulWidget {
  const RevenueTrendChart({super.key, required this.points});

  final List<RevenuePoint> points;

  @override
  State<RevenueTrendChart> createState() => _RevenueTrendChartState();
}

class _RevenueTrendChartState extends State<RevenueTrendChart> {
  int? _selected; // null = bulan terakhir (bulan ini)

  int get _index {
    final last = widget.points.length - 1;
    final s = _selected;
    return (s == null || s > last) ? last : s;
  }

  @override
  Widget build(BuildContext context) {
    final pts = widget.points;
    if (pts.isEmpty) return const SizedBox.shrink();

    final sel = _index;
    final cur = pts[sel];
    final prev = sel > 0 ? pts[sel - 1] : null;
    final maxV = pts.fold<int>(0, (m, p) => math.max(m, p.revenue));

    String? growth;
    bool up = true;
    if (prev != null && prev.revenue > 0) {
      final pct = ((cur.revenue - prev.revenue) / prev.revenue * 100).round();
      up = pct >= 0;
      growth = '${up ? '+' : ''}$pct% vs ${_monthShort[prev.month.month - 1]}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tren ${pts.length} bulan terakhir',
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_monthShort[cur.month.month - 1]} ${cur.month.year}',
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${rupiah(cur.revenue)} · ${cur.orders} order',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (growth != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      up
                          ? Icons.trending_up_rounded
                          : Icons.trending_down_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      growth,
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 92,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < pts.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _selected = i),
                    child: _bar(pts[i], maxV, i == sel),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bar(RevenuePoint p, int maxV, bool selected) {
    const maxH = 68.0;
    final h = maxV == 0 ? 4.0 : math.max(4.0, maxH * p.revenue / maxV);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: h),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          builder: (_, value, _) => Container(
            width: 22,
            height: value,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: selected ? 1 : 0.38),
              borderRadius: BorderRadius.circular(7),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _monthShort[p.month.month - 1],
          style: GoogleFonts.poppins(
            fontSize: 10.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: Colors.white.withValues(alpha: selected ? 1 : 0.7),
          ),
        ),
      ],
    );
  }
}

// ═════════════════════════ Performa sales ═════════════════════════

enum _Metric { revenue, quantity }

/// Peringkat sales bulan ini: batang horizontal, bisa diurutkan berdasarkan
/// omzet atau jumlah barang terjual.
class SalesLeaderboard extends StatefulWidget {
  const SalesLeaderboard({super.key, required this.items, this.limit = 5});

  final List<SalesPerformance> items;

  /// Jumlah sales yang tampil sebelum "Lihat semua".
  final int limit;

  @override
  State<SalesLeaderboard> createState() => _SalesLeaderboardState();
}

class _SalesLeaderboardState extends State<SalesLeaderboard> {
  _Metric _metric = _Metric.revenue;
  bool _showAll = false;

  int _value(SalesPerformance s) =>
      _metric == _Metric.revenue ? s.revenue : s.quantity;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final sorted = [...widget.items]
      ..sort((a, b) => _value(b).compareTo(_value(a)));
    final shown = _showAll ? sorted : sorted.take(widget.limit).toList();
    final maxV = sorted.isEmpty ? 1 : math.max(1, _value(sorted.first));
    final totalRevenue = widget.items.fold<int>(0, (s, e) => s + e.revenue);
    final totalQty = widget.items.fold<int>(0, (s, e) => s + e.quantity);

    return DashCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _MetricChip(
                label: 'Omzet',
                selected: _metric == _Metric.revenue,
                onTap: () => setState(() => _metric = _Metric.revenue),
              ),
              const SizedBox(width: 8),
              _MetricChip(
                label: 'Barang terjual',
                selected: _metric == _Metric.quantity,
                onTap: () => setState(() => _metric = _Metric.quantity),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < shown.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            _row(i, shown[i], _value(shown[i]) / maxV),
          ],
          if (sorted.length > widget.limit)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Center(
                child: TextButton(
                  onPressed: () => setState(() => _showAll = !_showAll),
                  style: TextButton.styleFrom(foregroundColor: p.textMuted),
                  child: Text(
                    _showAll ? 'Ringkas' : 'Lihat semua (${sorted.length})',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          Divider(height: 24, color: p.glassBorder),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total tim',
                  style: GoogleFonts.poppins(fontSize: 12, color: p.textMuted),
                ),
              ),
              Text(
                '${rupiahCompact(totalRevenue)} · $totalQty box',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: p.text,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(int i, SalesPerformance s, double fraction) {
    final p = context.palette;
    final byRevenue = _metric == _Metric.revenue;
    final primary = byRevenue ? rupiah(s.revenue) : '${s.quantity} box';
    final secondary = byRevenue
        ? '${s.quantity} box · ${s.orders} order'
        : '${rupiahCompact(s.revenue)} · ${s.orders} order';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _RankBadge(rank: i + 1),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      s.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: p.text,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    primary,
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: p.text,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              _ProgressBar(fraction: fraction),
              const SizedBox(height: 4),
              Text(
                secondary,
                style: GoogleFonts.poppins(fontSize: 11, color: p.textFaint),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.red
              : p.glassBorder.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.white : p.textMuted,
          ),
        ),
      ),
    );
  }
}

class _RankBadge extends StatelessWidget {
  const _RankBadge({required this.rank});

  final int rank;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final medal = switch (rank) {
      1 => const Color(0xFFFFC107),
      2 => const Color(0xFFB0BEC5),
      3 => const Color(0xFFCD7F32),
      _ => null,
    };

    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: medal ?? p.glassBorder.withValues(alpha: 0.5),
      ),
      child: Text(
        '$rank',
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: medal != null ? const Color(0xFF3A2A00) : p.textMuted,
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final target = fraction.clamp(0.03, 1.0).toDouble();

    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 6,
        child: Stack(
          children: [
            Positioned.fill(
              child: ColoredBox(color: p.glassBorder.withValues(alpha: 0.5)),
            ),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: target),
              duration: const Duration(milliseconds: 550),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: v,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFF6B6B), AppColors.red],
                    ),
                    borderRadius: BorderRadius.all(Radius.circular(4)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
