import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sfa_mobile/data/models/dashboard.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'dashboard_widgets.dart';
import 'styled_widgets.dart' show StyledAvatar;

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

// ═════════════════════════ Peringkat kinerja ═════════════════════════

/// Kartu posisi sales di antara semua sales aktif bulan ini.
/// Skor = bobot omzet + bobot kunjungan selesai, dibanding sales terbaik.
/// Hanya posisi sendiri yang ditampilkan, tanpa nama atau angka sales lain.
class SalesRankCard extends StatelessWidget {
  const SalesRankCard({super.key, required this.ranking});

  final SalesRanking ranking;

  String _caption(SalesRanking r) {
    if (r.overallRank == 1) return 'Kamu di posisi teratas bulan ini';
    if (r.overallRank <= 3) return 'Masuk 3 besar, pertahankan!';
    return 'Naikkan omzet dan kunjungan untuk naik peringkat';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final r = ranking;

    return DashCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _RankMedal(rank: r.overallRank, active: r.active),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.active
                          ? 'Peringkat ${r.overallRank} dari ${r.total} sales'
                          : 'Belum masuk peringkat',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: p.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      r.active ? _caption(r) : 'Belum ada penjualan atau kunjungan selesai bulan ini.',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: p.textFaint,
                      ),
                    ),
                  ],
                ),
              ),
              if (r.active) ...[
                const SizedBox(width: 8),
                _ScorePill(score: r.score),
              ],
            ],
          ),
          const SizedBox(height: 18),
          _MetricRow(
            icon: Icons.payments_rounded,
            label: 'Omzet',
            metric: r.revenue,
            valueText: rupiahCompact(r.revenue.value),
            color: kDone,
          ),
          const SizedBox(height: 14),
          _MetricRow(
            icon: Icons.route_rounded,
            label: 'Kunjungan selesai',
            metric: r.visits,
            valueText: '${r.visits.value} visit',
            color: kWarn,
          ),
          const SizedBox(height: 14),
          Text(
            'Skor = ${r.revenueWeight}% omzet + ${r.visitsWeight}% kunjungan '
            'selesai, dibanding sales terbaik bulan ini.',
            style: GoogleFonts.poppins(fontSize: 10.5, color: p.textFaint),
          ),
        ],
      ),
    );
  }
}

class _RankMedal extends StatelessWidget {
  const _RankMedal({required this.rank, required this.active});

  final int rank;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    final List<Color> colors;
    Color textColor = Colors.white;
    if (!active) {
      colors = [
        p.glassBorder.withValues(alpha: 0.7),
        p.glassBorder.withValues(alpha: 0.4),
      ];
      textColor = p.textFaint;
    } else if (rank == 1) {
      colors = const [Color(0xFFFFD54F), Color(0xFFFFA000)];
      textColor = const Color(0xFF3A2A00);
    } else if (rank == 2) {
      colors = const [Color(0xFFE0E6EA), Color(0xFF90A4AE)];
      textColor = const Color(0xFF263238);
    } else if (rank == 3) {
      colors = const [Color(0xFFE0A06A), Color(0xFFB36A2E)];
      textColor = const Color(0xFF3B1F05);
    } else {
      colors = const [Color(0xFFFF6B6B), AppColors.red];
    }

    return Container(
      width: 60,
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        boxShadow: active
            ? [
                BoxShadow(
                  color: colors.last.withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Text(
        active ? '#$rank' : '–',
        style: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

class _ScorePill extends StatelessWidget {
  const _ScorePill({required this.score});

  final double score;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = score == score.roundToDouble()
        ? score.round().toString()
        : score.toStringAsFixed(1);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: p.glassBorder.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: p.text,
              height: 1.1,
            ),
          ),
          Text(
            'skor',
            style: GoogleFonts.poppins(fontSize: 9.5, color: p.textFaint),
          ),
        ],
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.icon,
    required this.label,
    required this.metric,
    required this.valueText,
    required this.color,
  });

  final IconData icon;
  final String label;
  final RankMetric metric;
  final String valueText;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final pct = (metric.ratio * 100).round();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: p.text,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: p.glassBorder.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '#${metric.rank}',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: p.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              _Bar(fraction: metric.ratio, color: color),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      valueText,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: p.text,
                      ),
                    ),
                  ),
                  Text(
                    '$pct% dari tertinggi',
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      color: p.textFaint,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Batang proporsi (animasi saat muncul).
class _Bar extends StatelessWidget {
  const _Bar({required this.fraction, required this.color});

  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final target = fraction <= 0
        ? 0.0
        : math.max(0.03, math.min(1.0, fraction));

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
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withValues(alpha: 0.7), color],
                    ),
                    borderRadius: BorderRadius.circular(4),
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

// ═════════════════════════ Tren omzet pribadi ═════════════════════════

/// Grafik batang omzet per bulan milik sales ini. Ketuk batang untuk memilih
/// bulan. Warnanya mengikuti tema (dipakai di atas kartu, bukan di kartu merah).
class SalesRevenueTrend extends StatefulWidget {
  const SalesRevenueTrend({super.key, required this.points});

  final List<RevenuePoint> points;

  @override
  State<SalesRevenueTrend> createState() => _SalesRevenueTrendState();
}

class _SalesRevenueTrendState extends State<SalesRevenueTrend> {
  int? _selected; // null = bulan terakhir (bulan ini)

  int get _index {
    final last = widget.points.length - 1;
    final s = _selected;
    return (s == null || s > last) ? last : s;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final pts = widget.points;
    if (pts.isEmpty) return const SizedBox.shrink();

    final sel = _index;
    final cur = pts[sel];
    final prev = sel > 0 ? pts[sel - 1] : null;
    final maxV = pts.fold<int>(0, (m, e) => math.max(m, e.revenue));

    String? growth;
    bool up = true;
    if (prev != null && prev.revenue > 0) {
      final pct = ((cur.revenue - prev.revenue) / prev.revenue * 100).round();
      up = pct >= 0;
      growth = '${up ? '+' : ''}$pct% vs ${_monthShort[prev.month.month - 1]}';
    }
    final growthColor = up ? kDone : kOverdue;

    return DashCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Penjualanmu ${pts.length} bulan terakhir',
            style: GoogleFonts.poppins(fontSize: 11.5, color: p.textFaint),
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
                        color: p.textMuted,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${rupiah(cur.revenue)} · ${cur.orders} order',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: p.text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (growth != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: growthColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: growthColor.withValues(alpha: 0.30),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        up
                            ? Icons.trending_up_rounded
                            : Icons.trending_down_rounded,
                        size: 14,
                        color: growthColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        growth,
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: growthColor,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 96,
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
      ),
    );
  }

  Widget _bar(RevenuePoint pt, int maxV, bool selected) {
    final p = context.palette;
    const maxH = 70.0;
    final h = maxV == 0 ? 4.0 : math.max(4.0, maxH * pt.revenue / maxV);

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
              gradient: selected
                  ? const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFF6B6B), AppColors.red],
                    )
                  : null,
              color: selected ? null : AppColors.red.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(7),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _monthShort[pt.month.month - 1],
          style: GoogleFonts.poppins(
            fontSize: 10.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? p.text : p.textFaint,
          ),
        ),
      ],
    );
  }
}

// ═════════════════════════ Penjualan per customer ═════════════════════════

/// Customer dengan penjualan terbesar bulan ini (dari order sales ini).
class CustomerSalesCard extends StatelessWidget {
  const CustomerSalesCard({super.key, required this.items});

  final List<CustomerSales> items;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final maxV = items.fold<int>(1, (m, e) => math.max(m, e.revenue));

    return DashCard(
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StyledAvatar(name: items[i].name, color: AppColors.red),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              items[i].name,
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
                            rupiahCompact(items[i].revenue),
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: p.text,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      _Bar(
                        fraction: items[i].revenue / maxV,
                        color: AppColors.red,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${items[i].quantity} box · ${items[i].orders} order',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: p.textFaint,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
