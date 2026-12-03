import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sfa_mobile/ui/core/theme/app_theme.dart';
import 'package:sfa_mobile/ui/core/widgets/list_board.dart';

class OrderSummary extends StatelessWidget {
  const OrderSummary({
    super.key,
    required this.all,
    required this.pending,
    required this.accepted,
    required this.rejected,
  });

  final int all;
  final int pending;
  final int accepted;
  final int rejected;

  @override
  Widget build(BuildContext context) {
    return ListStatFooter(
      items: [
        ListStatItem('All Order', all),
        ListStatItem('Pending', pending),
        ListStatItem('Accepted', accepted),
        ListStatItem('Rejected', rejected),
      ],
    );
  }
}

class OrderStat extends StatelessWidget {
  const OrderStat({super.key, required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: p.text,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          constraints: const BoxConstraints(minWidth: 32),
          height: 22,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: p.glassChip,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$value',
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: p.text,
            ),
          ),
        ),
      ],
    );
  }
}