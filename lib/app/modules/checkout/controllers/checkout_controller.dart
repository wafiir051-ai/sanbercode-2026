import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce_smk/app/core/network/firestore_error.dart';
import 'package:e_commerce_smk/app/core/services/auth_service.dart';
import 'package:e_commerce_smk/app/core/theme/app_colors.dart';
import 'package:e_commerce_smk/app/data/models/order_model.dart';
import 'package:e_commerce_smk/app/modules/cart/controllers/cart_controller.dart';
import 'package:e_commerce_smk/app/routes/app_pages.dart';
import 'package:e_commerce_smk/app/utils/currency.dart';

class CourierOption {
  final String name;
  final String estimatedTime;
  final int cost;

  const CourierOption({
    required this.name,
    required this.estimatedTime,
    required this.cost,
  });
}

class CheckoutController extends GetxController {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController phoneController;
  late final TextEditingController addressController;
  late final TextEditingController notesController;
  late final TextEditingController couponController;

  final selectedCourierIndex = 0.obs;
  final selectedPaymentMethod = 0.obs;
  final isLoading = false.obs;

  final discountAmount = 0.obs;
  final appliedCouponCode = ''.obs;

  String? _pendingOrderId;

  static const Map<String, int> coupons = {'SMKBISA': 25000, 'KICKS10': 25000};

  final List<CourierOption> courierOptions = const [
    CourierOption(
      name: 'JNE Reguler',
      estimatedTime: '2-3 hari kerja',
      cost: 25000,
    ),
    CourierOption(
      name: 'SiCepat BEST',
      estimatedTime: '1-2 hari kerja',
      cost: 22000,
    ),
    CourierOption(
      name: 'GoSend Instant',
      estimatedTime: 'Tiba hari ini (Instant 3-4 jam)',
      cost: 35000,
    ),
  ];

  final List<String> paymentMethods = const [
    'Transfer Bank (Virtual Account)',
    'E-Wallet (GoPay / OVO)',
    'COD (Bayar di Tempat)',
  ];

  CartController get cart => Get.find<CartController>();

  int get subtotal => cart.subtotal;
  int get tax => cart.tax;
  int get courierFee => cart.selectedItems.isEmpty
      ? 0
      : courierOptions[selectedCourierIndex.value].cost;
  int get promoDiscount => discountAmount.value;
  int get grandTotal => max(0, subtotal + tax + courierFee - promoDiscount);

  @override
  void onInit() {
    super.onInit();
    nameController = TextEditingController();
    phoneController = TextEditingController();
    addressController = TextEditingController();
    notesController = TextEditingController();
    couponController = TextEditingController();
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    notesController.dispose();
    couponController.dispose();
    super.onClose();
  }

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama penerima wajib diisi';
    }
    if (value.trim().length < 3) {
      return 'Nama minimal 3 karakter';
    }
    return null;
  }

  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nomor WhatsApp wajib diisi';
    }
    if (!RegExp(r'^(\+62|62|0)8[1-9][0-9]{6,10}$').hasMatch(value.trim())) {
      return 'Format nomor tidak valid (contoh: 081234567890)';
    }
    return null;
  }

  String? validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Alamat lengkap wajib diisi';
    }
    if (value.trim().length < 10) {
      return 'Alamat terlalu singkat (minimal 10 karakter)';
    }
    return null;
  }

  void selectCourier(int index) => selectedCourierIndex.value = index;

  void selectPayment(int index) => selectedPaymentMethod.value = index;

  void applyCoupon(String couponCode) {
    final code = couponCode.trim().toUpperCase();
    final discount = coupons[code];

    if (discount == null) {
      Get.snackbar(
        'Kupon Tidak Valid',
        'Kode kupon promo tidak ditemukan atau telah kedaluwarsa.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        icon: const Icon(Icons.error_outline_rounded, color: Colors.white),
      );
      return;
    }

    discountAmount.value = discount;
    appliedCouponCode.value = code;
    Get.snackbar(
      'Kupon Berhasil Dipasang! 🎉',
      'Hemat ${formatRupiah(discount)} untuk pesanan sneakers impianmu.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.success,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(Icons.local_offer_rounded, color: Colors.white),
    );
  }

  void removeCoupon() {
    discountAmount.value = 0;
    appliedCouponCode.value = '';
    couponController.clear();
  }

  Future<void> saveOrder(OrderModel order) {
    return FirebaseFirestore.instance
        .collection('orders')
        .doc(order.id)
        .set(order.toMap());
  }

  Future<void> placeOrder() async {
    if (isLoading.value || cart.selectedItems.isEmpty) return;
    if (formKey.currentState != null && !formKey.currentState!.validate()) {
      return;
    }

    final auth = AuthService.to;
    final userId = auth.currentUserId.value;
    if (userId.isEmpty) {
      _showOrderError('Sesi login berakhir. Silakan masuk kembali.');
      return;
    }

    isLoading.value = true;
    final createdAt = DateTime.now();
    final orderId = _pendingOrderId ??=
        'ORD-${createdAt.millisecondsSinceEpoch}';

    final order = OrderModel(
      id: orderId,
      userId: userId,
      userEmail: auth.currentUserEmail.value,
      recipientName: nameController.text.trim(),
      recipientPhone: phoneController.text.trim(),
      shippingAddress: addressController.text.trim(),
      notes: notesController.text.trim(),
      courier: courierOptions[selectedCourierIndex.value].name,
      paymentMethod: paymentMethods[selectedPaymentMethod.value],
      items: cart.selectedItems
          .map(
            (item) => OrderItemModel(
              productId: item.product.id,
              name: item.product.name,
              imageUrl: item.product.imageUrl,
              size: item.selectedSize,
              price: item.product.price,
              quantity: item.quantity,
            ),
          )
          .toList(),
      subtotal: subtotal,
      tax: tax,
      courierFee: courierFee,
      discount: promoDiscount,
      couponCode: appliedCouponCode.value,
      grandTotal: grandTotal,
      status: 'Selesai',
      createdAt: createdAt,
    );

    try {
      await saveOrder(order).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      isLoading.value = false;
      _showOrderError(
        'Server belum merespons. Periksa internet, lalu coba lagi.',
      );
      return;
    } catch (e) {
      isLoading.value = false;
      _showOrderError(mapFirestoreError(e));
      return;
    }

    await cart.removeSelectedItemsAsync();
    _pendingOrderId = null;

    Get.offNamed(Routes.ORDERS);
    Get.snackbar(
      'Pesanan Berhasil Disimpan 🎉',
      'Pesanan $orderId tersimpan di cloud.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.success,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
    );
  }

  void _showOrderError(String message) {
    Get.snackbar(
      'Pesanan Gagal Disimpan',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.error,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(Icons.error_outline_rounded, color: Colors.white),
    );
  }
}
