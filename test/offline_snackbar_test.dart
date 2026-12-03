import 'package:e_commerce_smk/app/core/network/result.dart';
import 'package:e_commerce_smk/app/data/models/product_model.dart';
import 'package:e_commerce_smk/app/data/repository/product_repository.dart';
import 'package:e_commerce_smk/app/modules/home/controllers/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _OfflineRepository implements ProductRepository {
  @override
  Future<Result<List<ProductModel>, String>> fetchProducts() async =>
      const Failure('offline');

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  testWidgets('snackbar Mode Offline hanya saat sudah ada data', (t) async {
    await t.pumpWidget(const GetMaterialApp(home: Scaffold()));
    final c = HomeController(_OfflineRepository());

    await c.fetchProducts();
    await t.pump();
    expect(find.text('Mode Offline'), findsNothing);
    expect(c.products, isNotEmpty);

    await c.fetchProducts();
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Mode Offline'), findsOneWidget);

    await t.pumpAndSettle(const Duration(seconds: 3));
  });
}
