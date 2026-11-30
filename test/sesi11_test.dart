import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:e_commerce_smk/app/data/models/cart_item_model.dart';
import 'package:e_commerce_smk/app/data/models/product_model.dart';
import 'package:e_commerce_smk/app/data/repository/product_repository.dart';
import 'package:e_commerce_smk/app/modules/cart/controllers/cart_controller.dart';
import 'package:e_commerce_smk/app/modules/home/controllers/home_controller.dart';

class _FakeProductRepository implements ProductRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

ProductModel _product(
  String id,
  String name,
  String category,
  int price,
  double rating,
) {
  return ProductModel(
    id: id,
    name: name,
    category: category,
    price: price,
    rating: rating,
    reviewCount: 10,
    imageUrl: 'https://example.com/$id.jpg',
    description: 'Deskripsi $name',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HomeController pencarian, filter, dan sortir', () {
    late HomeController controller;

    setUp(() {
      controller = HomeController(_FakeProductRepository());
      controller.products.assignAll([
        _product('a', 'Nike Air Jordan', 'Basketball', 2500000, 4.9),
        _product('b', 'Adidas Ultraboost', 'Running', 3100000, 4.5),
        _product('c', 'Puma Slipstream', 'Casual', 1500000, 4.7),
      ]);
    });

    tearDown(() => controller.searchController.dispose());

    test('urutan bawaan dipertahankan tanpa filter', () {
      expect(controller.filteredProducts.map((p) => p.id), ['a', 'b', 'c']);
    });

    test('kata kunci menyaring berdasarkan nama tanpa peduli huruf besar', () {
      controller.appliedQuery.value = 'jordan';
      expect(controller.filteredProducts.map((p) => p.id), ['a']);
    });

    test('kata kunci yang tidak cocok menghasilkan daftar kosong', () {
      controller.appliedQuery.value = 'xyz123';
      expect(controller.filteredProducts, isEmpty);
    });

    test('filter kategori dan kata kunci digabung', () {
      controller.changeCategory('Running');
      controller.appliedQuery.value = 'jordan';
      expect(controller.filteredProducts, isEmpty);
      controller.appliedQuery.value = 'ultraboost';
      expect(controller.filteredProducts.map((p) => p.id), ['b']);
    });

    test('sortir harga terendah ke tertinggi', () {
      controller.setSortBy('price_low');
      expect(controller.filteredProducts.map((p) => p.id), ['c', 'a', 'b']);
    });

    test('sortir harga tertinggi ke terendah', () {
      controller.setSortBy('price_high');
      expect(controller.filteredProducts.map((p) => p.id), ['b', 'a', 'c']);
    });

    test('sortir rating tertinggi', () {
      controller.setSortBy('rating');
      expect(controller.filteredProducts.map((p) => p.id), ['a', 'c', 'b']);
    });

    test('sortir tidak mengubah urutan list produk asli', () {
      controller.setSortBy('price_low');
      final sorted = controller.filteredProducts;

      expect(sorted.first.id, 'c');
      expect(controller.products.map((p) => p.id), ['a', 'b', 'c']);
    });

    test('resetFilters mengembalikan semua pengaturan', () {
      controller.changeCategory('Running');
      controller.onSearchChanged('ultra');
      controller.appliedQuery.value = 'ultra';
      controller.setSortBy('rating');

      controller.resetFilters();

      expect(controller.selectedCategory.value, 'Semua');
      expect(controller.searchQuery.value, isEmpty);
      expect(controller.appliedQuery.value, isEmpty);
      expect(controller.sortBy.value, 'default');
      expect(controller.filteredProducts.length, 3);
    });
  });

  group('CartController selective checkout', () {
    late CartController cart;
    late CartItemModel first;
    late CartItemModel second;

    setUp(() {
      cart = CartController();
      first = CartItemModel(
        product: _product('a', 'Nike Air Jordan', 'Basketball', 1000000, 4.9),
        selectedSize: '42',
        quantity: 2,
      );
      second = CartItemModel(
        product: _product('b', 'Adidas Ultraboost', 'Running', 500000, 4.5),
        selectedSize: '41',
        quantity: 1,
      );
      cart.items.assignAll([first, second]);
    });

    test('semua item terpilih secara bawaan', () {
      expect(cart.isAllSelected, isTrue);
      expect(cart.selectedItems.length, 2);
      expect(cart.subtotal, 2500000);
      expect(cart.selectedItemCount, 3);
    });

    test('subtotal hanya menghitung item yang dicentang', () {
      cart.toggleSelectItem(first.id);

      expect(cart.isSelected(first.id), isFalse);
      expect(cart.isAllSelected, isFalse);
      expect(cart.subtotal, 500000);
      expect(cart.tax, 55000);
    });

    test('toggleSelectAll mencentang dan membatalkan semua item', () {
      cart.toggleSelectAll(false);
      expect(cart.selectedItems, isEmpty);
      expect(cart.subtotal, 0);
      expect(cart.shippingFee, 0);

      cart.toggleSelectAll(true);
      expect(cart.selectedItems.length, 2);
      expect(cart.isAllSelected, isTrue);
    });

    test(
      'removeSelectedItemsAsync menyisakan item yang tidak dicentang',
      () async {
        cart.toggleSelectItem(second.id);

        await cart.removeSelectedItemsAsync();

        expect(cart.items.length, 1);
        expect(cart.items.first.id, second.id);
      },
    );

    test(
      'removeSelectedItemsAsync mengosongkan keranjang bila semua dipilih',
      () async {
        await cart.removeSelectedItemsAsync();

        expect(cart.items, isEmpty);
        expect(cart.deselectedItemIds, isEmpty);
      },
    );

    test('removeItem juga membersihkan status centang item tersebut', () {
      cart.toggleSelectItem(first.id);
      cart.removeItem(first.id);

      expect(cart.items.length, 1);
      expect(cart.deselectedItemIds, isEmpty);
    });
  });
}
