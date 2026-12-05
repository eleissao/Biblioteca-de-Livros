import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:web/web.dart' as web;

import 'failures.dart';
import 'file_storage_service.dart';

class WebFileStorageService implements FileStorageService {
  WebFileStorageService._(this._database);

  static const _store = 'documents';
  static const _sizes = 'sizes';
  final web.IDBDatabase _database;

  static Future<WebFileStorageService> open() async {
    final request = web.window.indexedDB.open('livro-files', 1);
    request.onupgradeneeded = ((web.Event _) {
      final database = request.result as web.IDBDatabase;
      database.createObjectStore(_store);
      database.createObjectStore(_sizes);
    }).toJS;
    final database = await _result(request) as web.IDBDatabase;
    database.onversionchange = ((web.Event _) => database.close()).toJS;
    return WebFileStorageService._(database);
  }

  @override
  Future<ImportSource> prepareImport(PlatformFile picked) async {
    final uri = picked.uri;
    if (uri.scheme != 'blob') throw AppFailure.fileNotFound;
    final location = uri.toString();
    unawaited(_requestPersistence());
    return ImportSource(
      location: location,
      displayName: picked.name,
      length: () async =>
          await picked.length() ?? (await _fetchBlob(location)).size,
      openRead: picked.readAsByteStream,
      cleanup: () async => web.URL.revokeObjectURL(location),
    );
  }

  @override
  Future<String> storePdf(String id, ImportSource source) async {
    // Store typed arrays in IndexedDB because WebKit can reject Blob records.
    final parts = <JSUint8Array>[];
    var size = 0;
    await for (final chunk in source.openRead()) {
      final bytes = chunk is Uint8List ? chunk : Uint8List.fromList(chunk);
      parts.add(bytes.toJS);
      size += bytes.length;
    }
    return _put('$id.pdf', parts.toJS, size);
  }

  @override
  Future<String> writeCover(String id, Uint8List jpeg) =>
      _put('$id.jpg', jpeg.toJS, jpeg.length);

  @override
  Future<StoredPdf?> openPdf(String path) async {
    final parts = await _get(path) as JSArray<web.BlobPart>?;
    if (parts == null) return null;
    final blob = web.Blob(parts, web.BlobPropertyBag(type: 'application/pdf'));
    final location = web.URL.createObjectURL(blob);
    return StoredPdf(
      location,
      release: () => web.URL.revokeObjectURL(location),
    );
  }

  @override
  Future<Uint8List?> readCover(String path) async {
    final jpeg = await _get(path) as JSUint8Array?;
    return jpeg?.toDart;
  }

  @override
  Future<void> deleteBookFiles({String? storedPath, String? coverPath}) async {
    if (storedPath == null && coverPath == null) return;
    final transaction = _writeTransaction();
    final completed = _completed(transaction);
    final documents = transaction.objectStore(_store);
    final sizes = transaction.objectStore(_sizes);
    for (final path in [storedPath, coverPath].nonNulls) {
      documents.delete(path.toJS);
      sizes.delete(path.toJS);
    }
    await completed;
  }

  @override
  Future<StorageUsage> computeUsage() async {
    final transaction = _database.transaction(_sizes.toJS);
    final store = transaction.objectStore(_sizes);
    final results = await Future.wait([
      _result(store.getAllKeys()),
      _result(store.getAll()),
    ]);
    final keys = (results[0] as JSArray<JSString>).toDart;
    final sizes = (results[1] as JSArray<JSNumber>).toDart;
    var pdfBytes = 0;
    var coverBytes = 0;
    for (var index = 0; index < keys.length; index++) {
      final size = sizes[index].toDartInt;
      if (keys[index].toDart.endsWith('.pdf')) {
        pdfBytes += size;
      } else {
        coverBytes += size;
      }
    }
    return StorageUsage(
      pdfBytes: pdfBytes,
      coverBytes: coverBytes,
      databaseBytes: null,
    );
  }

  Future<JSAny?> _get(String key) {
    final store = _database.transaction(_store.toJS).objectStore(_store);
    return _result(store.get(key.toJS));
  }

  web.IDBTransaction _writeTransaction() =>
      _database.transaction([_store.toJS, _sizes.toJS].toJS, 'readwrite');

  Future<String> _put(String key, JSAny data, int bytes) async {
    final transaction = _writeTransaction();
    final completed = _completed(transaction);
    transaction.objectStore(_store).put(data, key.toJS);
    transaction.objectStore(_sizes).put(bytes.toJS, key.toJS);
    await completed;
    return key;
  }

  static Future<web.Blob> _fetchBlob(String location) async {
    final response = await web.window.fetch(location.toJS).toDart;
    if (!response.ok) throw AppFailure.fileNotFound;
    return response.blob().toDart;
  }

  static Future<void> _requestPersistence() async {
    try {
      await web.window.navigator.storage.persist().toDart;
    } catch (_) {
      // Some browsers grant persistence based on installation and usage.
    }
  }

  static Future<JSAny?> _result(web.IDBRequest request) {
    final result = Completer<JSAny?>();
    request.onsuccess = ((web.Event _) {
      result.complete(request.result);
    }).toJS;
    request.onerror = ((web.Event _) {
      result.completeError(_failure(request.error));
    }).toJS;
    return result.future;
  }

  static Future<void> _completed(web.IDBTransaction transaction) {
    final completed = Completer<void>();
    transaction.oncomplete = ((web.Event _) => completed.complete()).toJS;
    transaction.onabort = ((web.Event _) {
      completed.completeError(_failure(transaction.error));
    }).toJS;
    return completed.future;
  }

  static AppFailure _failure(web.DOMException? error) =>
      error?.name == 'QuotaExceededError'
      ? AppFailure.noSpace
      : AppFailure(
          FailureKind.copy,
          'Não foi possível acessar os arquivos locais do Livro.',
          detail: error?.message,
        );
}
