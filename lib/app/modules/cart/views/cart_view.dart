import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce_smk/app/core/theme/app_colors.dart';

import 'package:e_commerce_smk/app/data/models/cart_item_model.dart';
import 'package:e_commerce_smk/app/utils/currency.dart';
import 'package:e_commerce_smk/app/modules/cart/controllers/cart_controller.dart';
import 'package:e_commerce_smk/app/routes/app_pages.dart';

class CartView extends GetView<CartController> {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang Belanja')),
      body: Obx(() {
        if (controller.items.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shopping_bag_outlined, size: 72, color: Colors.grey),
                SizedBox(height: 12),
                Text(
                  'Keranjang masih kosong',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
          );
        }
        return Column(
          children: [
            _SelectAllBar(controller: controller),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: controller.items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) =>
                    _CartItemTile(item: controller.items[index]),
              ),
            ),
            _SummaryCard(controller: controller),
          ],
        );
      }),
    );
  }
}

class _SelectAllBar extends StatelessWidget {
  final CartController controller;
  const _SelectAllBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Row(
          children: [
            Checkbox(
              value: controller.isAllSelected,
              onChanged: controller.toggleSelectAll,
              activeColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Text('Pilih Semua (${controller.items.length})'),
            const Spacer(),
            Text('${controller.selectedItems.length} dipilih'),
          ],
        ),
      ),
    );
  }
}

class _CartItemTile extends GetView<CartController> {
  final CartItemModel item;
  const _CartItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Obx(
              () => Checkbox(
                value: controller.isSelected(item.id),
                onChanged: (_) => controller.toggleSelectItem(item.id),
                activeColor: AppColors.primary,
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                item.product.imageUrl,
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 72,
                  height: 72,
                  color: Colors.grey.shade300,
                  child: const Icon(Icons.image_not_supported_outlined),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    'Ukuran ${item.selectedSize}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.formattedSubtotal,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _stepperButton(
                        Icons.remove_rounded,
                        () => item.quantity <= 1
                            ? _confirmDelete()
                            : controller.decreaseQuantity(item.id),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          '${item.quantity}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      _stepperButton(
                        Icons.add_rounded,
                        () => controller.increaseQuantity(item.id),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.error,
              ),
              onPressed: () => _confirmDelete(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepperButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18),
      ),
    );
  }

  void _confirmDelete() {
    Get.defaultDialog(
      title: 'Hapus dari Keranjang?',
      middleText:
          'Apakah kamu yakin ingin menghapus ${item.product.name} '
          '(Ukuran ${item.selectedSize})?',
      textCancel: 'Batal',
      textConfirm: 'Ya, Hapus',
      confirmTextColor: Colors.white,
      buttonColor: AppColors.error,
      radius: 12,
      onConfirm: () {
        controller.removeItem(item.id);
        Get.back();
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final CartController controller;
  const _SummaryCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final hasSelection = controller.selectedItems.isNotEmpty;
      return SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(blurRadius: 10, color: Colors.black.withAlpha(30)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _row('Subtotal', formatRupiah(controller.subtotal)),
              _row('PPN 11%', formatRupiah(controller.tax)),
              _row(
                'Ongkos Kirim',
                controller.shippingFee == 0
                    ? 'Gratis'
                    : formatRupiah(controller.shippingFee),
              ),
              const Divider(),
              _row(
                'Total Pembayaran',
                formatRupiah(controller.totalAmount),
                bold: true,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: hasSelection
                    ? () => Get.toNamed(Routes.CHECKOUT)
                    : null,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(
                  hasSelection
                      ? 'Lanjut ke Checkout (${controller.selectedItemCount})'
                      : 'Pilih Item untuk Checkout',
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _row(String label, String value, {bool bold = false}) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      fontSize: bold ? 16 : 14,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
