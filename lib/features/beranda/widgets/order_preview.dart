import 'package:flutter/material.dart';

import '../../../core/models/pesanan.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/demo_ui.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../order/widgets/order_detail_sheet.dart';

class OrderPreview extends StatelessWidget {
  final Pesanan order;
  final bool admin;
  const OrderPreview({super.key, required this.order, this.admin = false});

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 14),
    leading: CircleAvatar(
      backgroundColor: const Color(0xFFE5EDFF),
      child: Icon(
        admin ? Icons.fact_check_outlined : Icons.work_outline_rounded,
        color: AppColors.primary,
        size: 20,
      ),
    ),
    title: Text(
      order.namaJasa,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
    ),
    subtitle: Text(
      [
        formatRupiah(order.harga),
        admin ? order.paket : statusLabels[order.status] ?? order.status,
      ].join('  /  '),
      style: const TextStyle(fontSize: 12, color: AppColors.inkSoft),
    ),
    trailing: const Icon(Icons.chevron_right, size: 20),
    onTap: () => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => OrderDetailSheet(order: order, admin: admin),
    ),
  );
}
