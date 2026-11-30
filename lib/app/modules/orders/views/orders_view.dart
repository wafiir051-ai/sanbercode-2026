import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce_smk/app/core/services/auth_service.dart';
import 'package:e_commerce_smk/app/core/theme/app_colors.dart';
import 'package:e_commerce_smk/app/data/models/order_model.dart';
import 'package:e_commerce_smk/app/modules/orders/controllers/orders_controller.dart';
import 'package:e_commerce_smk/app/routes/app_pages.dart';
import 'package:e_commerce_smk/app/utils/currency.dart';

class OrdersView extends GetView<OrdersController> {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = controller;

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pesanan')),
      body: Column(
        children: [
          _buildFilterBar(orders),
          Expanded(child: Obx(() => _buildContent(orders))),
        ],
      ),
    );
  }

  Widget _buildFilterBar(OrdersController orders) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          for (final status in OrdersController.statusFilters)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Obx(
                () => ChoiceChip(
                  label: Text(status),
                  selected: orders.selectedStatus.value == status,
                  onSelected: (_) => orders.selectStatus(status),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContent(OrdersController orders) {
    if (orders.isLoading.value) {
      return const Center(child: CircularProgressIndicator());
    }
    if (AuthService.to.currentUserId.value.isEmpty) {
      return _buildMessage(
        icon: Icons.lock_outline_rounded,
        title: 'Belum Masuk Akun',
        subtitle: 'Silakan masuk untuk melihat riwayat pesanan Anda.',
        buttonLabel: 'Masuk Akun',
        onPressed: () => Get.toNamed(Routes.LOGIN),
      );
    }
    if (orders.errorMessage.value.isNotEmpty) {
      return _buildMessage(
        icon: Icons.cloud_off_rounded,
        title: 'Gagal Memuat Pesanan',
        subtitle: orders.errorMessage.value,
        buttonLabel: 'Coba Lagi',
        onPressed: orders.initOrderStream,
      );
    }
    final visible = orders.filteredOrders;
    if (visible.isEmpty) {
      return _buildMessage(
        icon: Icons.receipt_long_outlined,
        title: 'Belum Ada Pesanan',
        subtitle: 'Pesanan pada kategori ini akan muncul otomatis di sini.',
        buttonLabel: 'Mulai Belanja',
        onPressed: () => Get.offAllNamed(Routes.HOME),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: visible.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) => _buildOrderCard(visible[index]),
    );
  }

  Widget _buildMessage({
    required IconData icon,
    required String title,
    required String subtitle,
    required String buttonLabel,
    required VoidCallback onPressed,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 72, color: AppColors.lightTextMuted),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(subtitle, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onPressed, child: Text(buttonLabel)),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    final statusColor = switch (order.status) {
      'Selesai' => AppColors.success,
      'Dikirim' => AppColors.primary,
      _ => AppColors.accent,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.id,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(30),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    order.status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(order.formattedDate, style: const TextStyle(fontSize: 12)),
            const Divider(height: 20),
            for (final item in order.items) _buildItemRow(item),
            const Divider(height: 20),
            Text('${order.recipientName} (${order.recipientPhone})'),
            Text(order.shippingAddress, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 6),
            Text(
              '${order.courier} - ${formatRupiah(order.courierFee)}',
              style: const TextStyle(fontSize: 12),
            ),
            Text(order.paymentMethod, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${order.itemCount} pasang - ${order.formattedTotal}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => controller.trackOrder(order),
                  child: const Text('Lacak Pesanan'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemRow(OrderItemModel item) {
    const placeholder = SizedBox(
      width: 56,
      height: 56,
      child: Icon(Icons.image_not_supported_outlined),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              item.imageUrl,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  'Ukuran ${item.size} - ${item.quantity} x ${formatRupiah(item.price)}',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
