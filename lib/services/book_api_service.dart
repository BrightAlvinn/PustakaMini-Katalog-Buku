import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/api_book_model.dart';

/// Layanan integrasi REST API publik untuk mencari metadata buku (Job 11 & Layanan Cloud).
///
/// Menggunakan Google Books API (HTTPS + timeout + API key dari `ApiConfig`)
/// dengan fallback otomatis ke Open Library API jika Google Books dibatasi kuota.
class BookApiService {
  final http.Client _client;

  BookApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Mencari metadata buku berdasarkan kata kunci judul, penulis, atau ISBN.
  Future<List<ApiBookMetadata>> searchBooks(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return [];
    }

    try {
      return await _searchGoogleBooks(trimmed);
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server buku melewati batas waktu (${ApiConfig.requestTimeout.inSeconds} detik). Coba lagi.',
      );
    } on SocketException {
      throw Exception(
        'Tidak dapat terhubung ke internet. Periksa koneksi jaringan Anda.',
      );
    } catch (primaryError) {
      // Fallback ke Open Library API (HTTPS) jika Google Books menolak / rate-limit.
      try {
        return await _searchOpenLibrary(trimmed);
      } catch (_) {
        throw Exception(
          'Gagal mengambil metadata buku: ${primaryError.toString().replaceFirst('Exception: ', '')}',
        );
      }
    }
  }

  Future<List<ApiBookMetadata>> _searchGoogleBooks(String query) async {
    final Map<String, String> queryParams = {
      'q': query,
      'maxResults': ApiConfig.maxResults.toString(),
      'printType': 'books',
    };

    if (ApiConfig.googleBooksApiKey.isNotEmpty) {
      queryParams['key'] = ApiConfig.googleBooksApiKey;
    }

    final uri = Uri.parse(ApiConfig.googleBooksBaseUrl)
        .replace(queryParameters: queryParams);

    final response = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(ApiConfig.requestTimeout);

    if (response.statusCode != 200) {
      throw Exception('Google Books API mengembalikan kode ${response.statusCode}.');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final items = decoded['items'] as List<dynamic>?;
    if (items == null || items.isEmpty) {
      return [];
    }

    return items
        .whereType<Map<String, dynamic>>()
        .map(ApiBookMetadata.fromJson)
        .toList();
  }

  Future<List<ApiBookMetadata>> _searchOpenLibrary(String query) async {
    final uri = Uri.parse(ApiConfig.openLibrarySearchUrl).replace(
      queryParameters: {
        'q': query,
        'limit': ApiConfig.maxResults.toString(),
      },
    );

    final response = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(ApiConfig.requestTimeout);

    if (response.statusCode != 200) {
      throw Exception('Open Library API mengembalikan kode ${response.statusCode}.');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final docs = decoded['docs'] as List<dynamic>?;
    if (docs == null || docs.isEmpty) {
      return [];
    }

    return docs
        .whereType<Map<String, dynamic>>()
        .map(ApiBookMetadata.fromOpenLibraryJson)
        .toList();
  }
}
