# 👟 KicksStore

Aplikasi toko sepatu dengan Flutter dan GetX, tugas Bootcamp Flutter SMK Sanbercode.

> **Sesi 12:** Ikon, release signing, APK dan AAB

## Menjalankan

```bash
flutter pub get
flutter run
```

## Build rilis

```bash
flutter build apk --split-per-abi
flutter build appbundle --release
```

Tanpa `android/key.properties`, hasil build ditandatangani dengan kunci debug. Aset toko ada di [docs/playstore](docs/playstore).

## Daftar sesi

| Sesi | Materi | Branch |
|:---:|---|---|
| 02 | State reaktif: counter kuantitas, wishlist, badge keranjang | [tugas-sesi-02](https://github.com/wafiir051-ai/sanbercode-2026/tree/tugas-sesi-02) |
| 03 | Arsitektur MVVM, CartController, dependency injection | [tugas-sesi-03](https://github.com/wafiir051-ai/sanbercode-2026/tree/tugas-sesi-03) |
| 04 | Form login dan register dengan validasi regex | [tugas-sesi-04](https://github.com/wafiir051-ai/sanbercode-2026/tree/tugas-sesi-04) |
| 05 | REST API dengan Dio, repository pattern, pull-to-refresh | [tugas-sesi-05](https://github.com/wafiir051-ai/sanbercode-2026/tree/tugas-sesi-05) |
| 06 | Tema tersimpan, Hive CE, shimmer loading | [tugas-sesi-06](https://github.com/wafiir051-ai/sanbercode-2026/tree/tugas-sesi-06) |
| 07 | Cache offline dan wishlist dengan Hive CE | [tugas-sesi-07](https://github.com/wafiir051-ai/sanbercode-2026/tree/tugas-sesi-07) |
| 08 | Keranjang persisten, checkout, route guard, kupon | [tugas-sesi-08](https://github.com/wafiir051-ai/sanbercode-2026/tree/tugas-sesi-08) |
| 09 | Firebase Authentication | [tugas-sesi-09](https://github.com/wafiir051-ai/sanbercode-2026/tree/tugas-sesi-09) |
| 10 | Pesanan real-time dengan Cloud Firestore | [tugas-sesi-10](https://github.com/wafiir051-ai/sanbercode-2026/tree/tugas-sesi-10) |
| 11 | Pencarian, filter, selective checkout | [tugas-sesi-11](https://github.com/wafiir051-ai/sanbercode-2026/tree/tugas-sesi-11) |
| **12** | Ikon, release signing, APK dan AAB | [tugas-sesi-12](https://github.com/wafiir051-ai/sanbercode-2026/tree/tugas-sesi-12) |
