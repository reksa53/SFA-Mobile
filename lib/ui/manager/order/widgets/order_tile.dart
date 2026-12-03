import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sfa_mobile/data/models/order.dart';
import 'package:sfa_mobile/ui/core/theme/app_theme.dart';
import 'package:sfa_mobile/ui/core/widgets/order_status_badge.dart';

class OrderTile extends StatelessWidget {
  const OrderTile({super.key, required this.number, required this.order, this.showSales = false});

  final int number;
  final Order order;
  final bool showSales;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final subtitles = [
      if (showSales && order.salesName != null) 'Sales: ${order.salesName}',
      if (order.invoice != null) 'Inv. ${order.invoice}',
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              child: Container(
                width: 32,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F3F7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${number.toString().padLeft(2, '0')}.',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: p.onSurfaceMuted,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    order.storeName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: p.onSurface,
                    ),
                  ),
                  for (final line in subtitles)
                    Text(
                      line,
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: p.onSurfaceMuted,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Align(
              alignment: Alignment.bottomRight,
              child: OrderStatusBadge(status: order.status),
            ),
          ],
        ),
      ),
    );
  }
}