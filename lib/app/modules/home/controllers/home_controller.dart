import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce_smk/app/core/network/result.dart';
import 'package:e_commerce_smk/app/core/theme/app_colors.dart';
import 'package:e_commerce_smk/app/data/models/product_model.dart';
import 'package:e_commerce_smk/app/data/repository/product_repository.dart';
import 'package:e_commerce_smk/app/modules/cart/controllers/cart_controller.dart';
import 'package:e_commerce_smk/app/routes/app_pages.dart';

class HomeController extends GetxController {
  HomeController(this._productRepository);

  final ProductRepository _productRepository;

  final isLoading = false.obs;
  final errorMessage = ''.obs;

  final selectedCategory = 'Semua'.obs;
  final favoriteIds = <String>{}.obs;

  final searchQuery = ''.obs;
  final appliedQuery = ''.obs;
  final sortBy = 'default'.obs;
  final searchController = TextEditingController();

  static const searchDebounce = Duration(milliseconds: 300);

  CartController get cartController => Get.find<CartController>();
  int get cartCount => cartController.totalItemCount;

  List<String> get categories => [
    'Semua',
    ...products.map((p) => p.category).toSet(),
  ];

  static const _fallbackProducts = <ProductModel>[
    ProductModel(
      id: 'shoe-01',
      name: 'Nike Air Jordan 1 High OG',
      category: 'Basketball',
      price: 2499000,
      rating: 4.9,
      reviewCount: 312,
      imageUrl: 'https://images.unsplash.com/photo-1552346154-21d32810aba3?auto=format&fit=crop&w=800&q=80',
      description: 'Sepatu legendaris dengan material kulit premium, bantalan Air-Sole klasik, dan sol traksi karet tangguh untuk gaya hidup dan performa maksimal.',
    ),
    ProductModel(
      id: 'shoe-02',
      name: 'Adidas Ultraboost Light 23',
      category: 'Running',
      price: 3100000,
      rating: 4.8,
      reviewCount: 195,
      imageUrl: 'https://images.unsplash.com/photo-1584735935682-2f2b69dff9d2?auto=format&fit=crop&w=800&q=80',
      description: 'Sepatu lari paling responsif dengan teknologi bantalan Light BOOST 30% lebih ringan, memberikan dorongan energi tanpa henti di setiap kilometer.',
    ),
    ProductModel(
      id: 'shoe-03',
      name: 'Puma Slipstream Retro Bball',
      category: 'Casual',
      price: 1499000,
      rating: 4.7,
      reviewCount: 84,
      imageUrl: 'https://images.unsplash.com/photo-1608231387042-66d1773070a5?auto=format&fit=crop&w=800&q=80',
      description: 'Kembalinya siluet basket era 80-an dengan pembaruan modern. Sentuhan suede lembut dan sol karet tebal yang sangat pas untuk outfit harian.',
    ),
    ProductModel(
      id: 'shoe-04',
      name: 'New Balance 550 Vintage White',
      category: 'Casual',
      price: 2099000,
      rating: 4.9,
      reviewCount: 420,
      imageUrl: 'https://images.unsplash.com/photo-1539185441755-769473a23570?auto=format&fit=crop&w=800&q=80',
      description: 'Desain clean dan vintage yang mendominasi tren streetwear dunia. Tahan lama, nyaman, dan mudah dipadukan dengan berbagai celana.',
    ),
    ProductModel(
      id: 'shoe-05',
      name: 'Nike ZoomX Vaporfly Next% 3',
      category: 'Running',
      price: 3899000,
      rating: 5.0,
      reviewCount: 118,
      imageUrl: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=800&q=80',
      description: 'Sepatu marathon kompetisi tercepat dengan pelat serat karbon penuh dan busa ZoomX yang memberikan efisiensi tenaga superior di garis finis.',
    ),
    ProductModel(
      id: 'shoe-06',
      name: 'Converse Chuck 70 Canvas High',
      category: 'Lifestyle',
      price: 999000,
      rating: 4.8,
      reviewCount: 560,
      imageUrl: 'https://images.unsplash.com/photo-1607522370275-f14206abe5d3?auto=format&fit=crop&w=800&q=80',
      description: 'Versi premium dari siluet Chuck Taylor klasik dengan kanvas 12oz lebih tebal, jahitan samping vintage, dan insole OrthoLite super empuk.',
    ),
  ];

  final products = <ProductModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    debounce(
      searchQuery,
      (String value) => appliedQuery.value = value.trim().toLowerCase(),
      time: searchDebounce,
    );
    favoriteIds.addAll(_productRepository.getWishlist().map((e) => e.id));
    fetchProducts();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> fetchProducts() async {
    isLoading.value = true;
    errorMessage.value = '';

    final result = await _productRepository.fetchProducts();
    switch (result) {
      case Success(data: final remote):
        if (remote.isNotEmpty) {
          products.assignAll(remote);
          selectedCategory.value = 'Semua';
          final fromCache = _productRepository.lastFetchFromCache;
          Get.snackbar(
            fromCache ? 'Mode Offline' : 'Katalog Berhasil Diperbarui',
            fromCache
                ? 'Tidak ada koneksi. Menampilkan ${remote.length} sepatu dari penyimpanan lokal.'
                : 'Berhasil mengunduh ${remote.length} sepatu terbaru dari server!',
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 2),
            backgroundColor: fromCache ? AppColors.accent : AppColors.success,
            colorText: Colors.white,
            margin: const EdgeInsets.all(16),
            borderRadius: 12,
            icon: Icon(
              fromCache ? Icons.cloud_off_rounded : Icons.cloud_done_rounded,
              color: Colors.white,
            ),
          );
        }
      case Failure(error: final error):
        errorMessage.value = error;
        if (products.isNotEmpty) {
          Get.snackbar(
            'Mode Offline',
            'Koneksi ke server terputus. Menampilkan data produk terakhir.',
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 2),
            backgroundColor: const Color(0xFFEF4444),
            colorText: Colors.white,
            margin: const EdgeInsets.all(16),
            borderRadius: 12,
            icon: const Icon(Icons.cloud_off_rounded, color: Colors.white),
          );
        } else {
          products.assignAll(_fallbackProducts);
        }
    }
    isLoading.value = false;
  }

  List<ProductModel> get filteredProducts {
    var result = products.toList();

    if (selectedCategory.value != 'Semua') {
      result = result
          .where((item) => item.category == selectedCategory.value)
          .toList();
    }

    final query = appliedQuery.value;
    if (query.isNotEmpty) {
      result = result
          .where(
            (item) =>
                item.name.toLowerCase().contains(query) ||
                item.description.toLowerCase().contains(query),
          )
          .toList();
    }

    switch (sortBy.value) {
      case 'price_low':
        result.sort((a, b) => a.price.compareTo(b.price));
      case 'price_high':
        result.sort((a, b) => b.price.compareTo(a.price));
      case 'rating':
        result.sort((a, b) => b.rating.compareTo(a.rating));
    }

    return result;
  }

  void changeCategory(String category) {
    selectedCategory.value = category;
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    appliedQuery.value = '';
  }

  void setSortBy(String option) {
    sortBy.value = option;
  }

  void resetFilters() {
    clearSearch();
    selectedCategory.value = 'Semua';
    sortBy.value = 'default';
  }

  void addToCart(
    ProductModel product, {
    String size = '42',
    int quantity = 1,
  }) => cartController.addItem(product, size: size, quantity: quantity);

  Future<void> toggleFavorite(String productId) async {
    final product = products.firstWhereOrNull((p) => p.id == productId);
    if (product == null) return;

    final isNowFav = await _productRepository.toggleWishlist(product);
    if (isNowFav) {
      favoriteIds.add(productId);
      Get.snackbar(
        'Disimpan ke Wishlist',
        'Sepatu berhasil ditambahkan ke daftar favorit!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.primary.withValues(alpha: 0.9),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 2),
        icon: const Icon(Icons.favorite, color: Colors.white),
      );
    } else {
      favoriteIds.remove(productId);
    }
  }

  bool isFavorite(String productId) => favoriteIds.contains(productId);

  void openDetail(ProductModel product) {
    Get.toNamed(Routes.DETAIL, arguments: product);
  }
}
