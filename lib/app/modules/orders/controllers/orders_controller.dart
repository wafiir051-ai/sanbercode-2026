import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce_smk/app/core/network/firestore_error.dart';
import 'package:e_commerce_smk/app/core/services/auth_service.dart';
import 'package:e_commerce_smk/app/core/theme/app_colors.dart';
import 'package:e_commerce_smk/app/data/models/order_model.dart';

class OrdersController extends GetxController {
  static const statusFilters = ['Semua', 'Diproses', 'Dikirim', 'Selesai'];

  final orders = <OrderModel>[].obs;
  final selectedStatus = 'Semua'.obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  StreamSubscription<List<OrderModel>>? _ordersSubscription;
  Worker? _userWorker;

  List<OrderModel> get filteredOrders {
    final status = selectedStatus.value;
    return orders
        .where((order) => status == 'Semua' || order.status == status)
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    _userWorker = ever<String>(
      AuthService.to.currentUserId,
      (_) => initOrderStream(),
    );
    initOrderStream();
  }

  @override
  void onClose() {
    _ordersSubscription?.cancel();
    _userWorker?.dispose();
    super.onClose();
  }

  Stream<List<OrderModel>> watchOrders(String userId) {
    return FirebaseFirestore.instance
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  void initOrderStream() {
    _ordersSubscription?.cancel();
    _ordersSubscription = null;
    orders.clear();
    errorMessage.value = '';

    final userId = AuthService.to.currentUserId.value;
    if (userId.isEmpty) {
      isLoading.value = false;
      return;
    }

    isLoading.value = true;
    _ordersSubscription = watchOrders(userId).listen(
      (fetched) {
        final sorted = [...fetched]
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        orders.assignAll(sorted);
        errorMessage.value = '';
        isLoading.value = false;
      },
      onError: (Object error) {
        errorMessage.value = mapFirestoreError(error);
        isLoading.value = false;
      },
    );
  }

  void selectStatus(String status) => selectedStatus.value = status;

  void trackOrder(OrderModel order) {
    Get.snackbar(
      'Lacak Pesanan',
      '${order.id} dikirim via ${order.courier}. Status: ${order.status}.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primary,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(Icons.local_shipping_outlined, color: Colors.white),
    );
  }
}
