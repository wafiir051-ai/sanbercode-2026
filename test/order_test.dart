import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_commerce_smk/app/core/services/auth_service.dart';
import 'package:e_commerce_smk/app/data/models/order_model.dart';
import 'package:e_commerce_smk/app/modules/orders/controllers/orders_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

OrderModel _order(String id, DateTime createdAt, {String status = 'Selesai'}) =>
    OrderModel(
      id: id,
      userId: 'user-1',
      userEmail: 'siswa@sekolah.sch.id',
      recipientName: 'Siswa',
      recipientPhone: '081234567890',
      shippingAddress: 'Jl. Merdeka No. 10, Subang',
      courier: 'JNE Reguler',
      paymentMethod: 'COD (Bayar di Tempat)',
      items: const [
        OrderItemModel(
          productId: 'shoe-01',
          name: 'Shoe',
          imageUrl: 'x',
          size: '42',
          price: 100000,
          quantity: 2,
        ),
      ],
      subtotal: 200000,
      tax: 22000,
      courierFee: 25000,
      grandTotal: 247000,
      status: status,
      createdAt: createdAt,
    );

class _FakeOrdersController extends OrdersController {
  @override
  Stream<List<OrderModel>> watchOrders(String userId) => Stream.value([
    _order('lama', DateTime(2026, 11, 1)),
    _order('baru', DateTime(2026, 11, 20), status: 'Dikirim'),
  ]);
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID', null));
  tearDown(Get.reset);

  test('OrderModel tetap utuh setelah toMap dan fromMap', () {
    final date = DateTime(2026, 11, 16, 14, 30);
    final result = OrderModel.fromMap(_order('ORD-1', date).toMap(), 'ORD-1');

    expect(result.id, 'ORD-1');
    expect(result.recipientPhone, '081234567890');
    expect(result.items.single.subtotal, 200000);
    expect(result.itemCount, 2);
    expect(result.grandTotal, 247000);
    expect(result.createdAt, date);
    expect(result.formattedDate, '16 Nov 2026, 14:30');
  });

  test('fromMap membaca tanggal bertipe Timestamp', () {
    final date = DateTime(2026, 11, 16, 14, 30);
    final result = OrderModel.fromMap({'createdAt': Timestamp.fromDate(date)});

    expect(result.createdAt, date);
    expect(result.items, isEmpty);
  });

  test(
    'pesanan terurut terbaru dan bisa difilter berdasarkan status',
    () async {
      final auth = Get.put<AuthService>(AuthService());
      auth.currentUserId.value = 'user-1';
      final controller = Get.put<OrdersController>(_FakeOrdersController());
      await Future<void>.delayed(Duration.zero);

      expect(controller.orders.map((o) => o.id), ['baru', 'lama']);
      controller.selectStatus('Selesai');
      expect(controller.filteredOrders.single.id, 'lama');
      controller.selectStatus('Diproses');
      expect(controller.filteredOrders, isEmpty);

      auth.currentUserId.value = '';
      await Future<void>.delayed(Duration.zero);
      expect(controller.orders, isEmpty);
    },
  );
}
