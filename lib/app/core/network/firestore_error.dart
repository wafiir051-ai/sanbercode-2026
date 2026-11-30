import 'package:firebase_core/firebase_core.dart';

String mapFirestoreError(Object error) {
  if (error is FirebaseException) {
    switch (error.code) {
      case 'permission-denied':
        return 'Akses ditolak. Periksa Rules Firestore di Firebase Console.';
      case 'unavailable':
        return 'Server tidak terjangkau. Periksa koneksi internet Anda.';
      case 'not-found':
        return 'Database Firestore belum dibuat di Firebase Console.';
    }
  }
  return 'Terjadi kesalahan pada database cloud. Silakan coba lagi.';
}
