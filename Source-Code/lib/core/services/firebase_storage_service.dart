import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

import '../../features/auth/data/firebase_initializer.dart';
import '../utils/licensia_validators.dart';
import 'local_storage_service.dart';

/// Metadata for a file uploaded to Firebase Storage (or local fallback).
class StoredAssetRecord {
  const StoredAssetRecord({
    required this.storagePath,
    required this.downloadUrl,
    required this.contentType,
    required this.sizeBytes,
    required this.uploadedAt,
  });

  final String storagePath;
  final String downloadUrl;
  final String contentType;
  final int sizeBytes;
  final String uploadedAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'storagePath': storagePath,
        'downloadUrl': downloadUrl,
        'contentType': contentType,
        'sizeBytes': sizeBytes,
        'uploadedAt': uploadedAt,
      };

  factory StoredAssetRecord.fromJson(Map<String, dynamic> json) {
    return StoredAssetRecord(
      storagePath: (json['storagePath'] as String?) ?? '',
      downloadUrl: (json['downloadUrl'] as String?) ?? '',
      contentType: (json['contentType'] as String?) ?? 'application/octet-stream',
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      uploadedAt: (json['uploadedAt'] as String?) ?? '',
    );
  }
}

/// Integrates Firebase Storage for user avatars, downloadable lesson assets,
/// and JSON/PDF study note exports, with automatic offline fallback.
class FirebaseStorageService {
  FirebaseStorageService({
    LocalStorageService? storage,
    this.useFirebaseOverride,
  }) : _storage = storage ?? LocalStorageService();

  static const String _localManifestKey = 'licensia_storage_manifest';

  final LocalStorageService _storage;
  final bool? useFirebaseOverride;

  bool get isUsingFirebase =>
      useFirebaseOverride ?? FirebaseInitializer.isReady;

  Future<StoredAssetRecord> uploadProfileAvatar({
    required String userId,
    required String fileName,
    required Uint8List bytes,
    String contentType = 'image/png',
  }) async {
    final fileError = LicensiaValidators.validateStorageFileName(fileName);
    if (fileError != null) {
      throw ArgumentError.value(fileName, 'fileName', fileError);
    }
    final path = 'avatars/$userId/$fileName';
    return _uploadBytes(path: path, bytes: bytes, contentType: contentType);
  }

  Future<StoredAssetRecord> uploadUserExport({
    required String userId,
    required String fileName,
    required String jsonContent,
  }) async {
    final fileError = LicensiaValidators.validateStorageFileName(fileName);
    if (fileError != null) {
      throw ArgumentError.value(fileName, 'fileName', fileError);
    }
    final path = 'user_exports/$userId/$fileName';
    final bytes = Uint8List.fromList(utf8.encode(jsonContent));
    return _uploadBytes(
      path: path,
      bytes: bytes,
      contentType: 'application/json',
    );
  }

  Future<StoredAssetRecord> _uploadBytes({
    required String path,
    required Uint8List bytes,
    required String contentType,
  }) async {
    final nowIso = DateTime.now().toIso8601String();
    String url;

    if (isUsingFirebase) {
      final ref = FirebaseStorage.instance.ref().child(path);
      await ref.putData(bytes, SettableMetadata(contentType: contentType));
      url = await ref.getDownloadURL();
    } else {
      url = 'https://storage.licensia.local/$path';
    }

    final record = StoredAssetRecord(
      storagePath: path,
      downloadUrl: url,
      contentType: contentType,
      sizeBytes: bytes.length,
      uploadedAt: nowIso,
    );

    final manifest = await _storage.readJson(_localManifestKey);
    manifest[path] = record.toJson();
    await _storage.writeJson(_localManifestKey, manifest);
    return record;
  }

  Future<String?> getDownloadUrl(String storagePath) async {
    if (isUsingFirebase) {
      try {
        return await FirebaseStorage.instance.ref().child(storagePath).getDownloadURL();
      } catch (_) {
        return null;
      }
    }
    final manifest = await _storage.readJson(_localManifestKey);
    final raw = manifest[storagePath];
    if (raw is Map<String, dynamic>) {
      return raw['downloadUrl'] as String?;
    }
    return null;
  }

  Future<List<StoredAssetRecord>> listUserAssets(String userId) async {
    final manifest = await _storage.readJson(_localManifestKey);
    return manifest.values
        .whereType<Map<String, dynamic>>()
        .map(StoredAssetRecord.fromJson)
        .where((rec) => rec.storagePath.contains('/$userId/'))
        .toList();
  }

  Future<void> deleteAsset(String storagePath) async {
    if (isUsingFirebase) {
      try {
        await FirebaseStorage.instance.ref().child(storagePath).delete();
      } catch (_) {
        // Ignore if already removed remotely.
      }
    }
    final manifest = await _storage.readJson(_localManifestKey);
    manifest.remove(storagePath);
    await _storage.writeJson(_localManifestKey, manifest);
  }
}
