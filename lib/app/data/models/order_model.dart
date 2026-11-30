import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import 'package:e_commerce_smk/app/utils/currency.dart';

class OrderItemModel {
  final String productId;
  final String name;
  final String imageUrl;
  final String size;
  final int price;
  final int quantity;

  const OrderItemModel({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.size,
    required this.price,
    required this.quantity,
  });

  int get subtotal => price * quantity;
  String get formattedSubtotal => formatRupiah(subtotal);

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'imageUrl': imageUrl,
      'size': size,
      'price': price,
      'quantity': quantity,
      'subtotal': subtotal,
    };
  }

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      productId: map['productId'] as String? ?? '',
      name: map['name'] as String? ?? 'Sepatu Sneakers',
      imageUrl: map['imageUrl'] as String? ?? '',
      size: map['size'] as String? ?? '-',
      price: (map['price'] as num?)?.toInt() ?? 0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
    );
  }
}

class OrderModel {
  final String id;
  final String userId;
  final String userEmail;
  final String recipientName;
  final String recipientPhone;
  final String shippingAddress;
  final String notes;
  final String courier;
  final String paymentMethod;
  final List<OrderItemModel> items;
  final int subtotal;
  final int tax;
  final int courierFee;
  final int discount;
  final String couponCode;
  final int grandTotal;
  final String status;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.userEmail,
    required this.recipientName,
    required this.recipientPhone,
    required this.shippingAddress,
    this.notes = '',
    required this.courier,
    required this.paymentMethod,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.courierFee,
    this.discount = 0,
    this.couponCode = '',
    required this.grandTotal,
    this.status = 'Selesai',
    required this.createdAt,
  });

  int get itemCount => items.fold(0, (total, item) => total + item.quantity);

  String get formattedTotal => formatRupiah(grandTotal);

  String get formattedDate {
    try {
      return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(createdAt);
    } catch (_) {
      String two(int n) => n.toString().padLeft(2, '0');
      return '${two(createdAt.day)}/${two(createdAt.month)}/${createdAt.year}, '
          '${two(createdAt.hour)}:${two(createdAt.minute)}';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userEmail': userEmail,
      'recipientName': recipientName,
      'recipientPhone': recipientPhone,
      'shippingAddress': shippingAddress,
      'notes': notes,
      'courier': courier,
      'paymentMethod': paymentMethod,
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'tax': tax,
      'courierFee': courierFee,
      'discount': discount,
      'couponCode': couponCode,
      'grandTotal': grandTotal,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    return OrderModel(
      id: docId ?? map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      userEmail: map['userEmail'] as String? ?? '',
      recipientName: map['recipientName'] as String? ?? 'Pembeli KicksStore',
      recipientPhone: map['recipientPhone'] as String? ?? '',
      shippingAddress: map['shippingAddress'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
      courier: map['courier'] as String? ?? 'Reguler',
      paymentMethod: map['paymentMethod'] as String? ?? 'Transfer Bank',
      items: (map['items'] as List<dynamic>? ?? [])
          .map(
            (item) =>
                OrderItemModel.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
      subtotal: (map['subtotal'] as num?)?.toInt() ?? 0,
      tax: (map['tax'] as num?)?.toInt() ?? 0,
      courierFee: (map['courierFee'] as num?)?.toInt() ?? 0,
      discount: (map['discount'] as num?)?.toInt() ?? 0,
      couponCode: map['couponCode'] as String? ?? '',
      grandTotal: (map['grandTotal'] as num?)?.toInt() ?? 0,
      status: map['status'] as String? ?? 'Selesai',
      createdAt: _parseDate(map['createdAt']),
    );
  }

  static DateTime _parseDate(Object? raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is String) return DateTime.tryParse(raw) ?? DateTime.now();
    return DateTime.now();
  }
}
