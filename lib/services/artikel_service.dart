import 'package:iTech/models/api_response.dart';
import 'package:iTech/models/artikel.dart';

import 'api_service.dart';

class ArtikelService {
  static final ArtikelService _instance = ArtikelService._internal();
  factory ArtikelService() => _instance;
  ArtikelService._internal();

  final ApiService _apiService = ApiService();

  Future<ApiResponse<List<Artikel>>> getArtikels({
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      final response = await _apiService.get<dynamic>(
        '/artikel',
        queryParameters: {'page': page, 'per_page': perPage},
      );

      print('🔍 Raw API Response:');
      print('Success: ${response.success}');
      print('Message: ${response.message}');
      print('Data type: ${response.data?.runtimeType}');

      // Handle pagination response
      if (response.success && response.data != null) {
        final data = response.data;

        // Jika response memiliki struktur pagination Laravel
        if (data is Map<String, dynamic> && data['data'] is List) {
          final List rawData = data['data'];
          print('📊 Pagination data length: ${rawData.length}');

          final artikelList = rawData
              .map((item) => Artikel.fromJson(item))
              .toList();

          print('✅ Successfully parsed ${artikelList.length} articles');
          return ApiResponse<List<Artikel>>(
            success: true,
            message: response.message,
            data: artikelList,
          );
        }
        // Jika response langsung list (fallback)
        else if (data is List) {
          print('📊 Direct list data length: ${data.length}');
          final artikelList = data
              .map((item) => Artikel.fromJson(item))
              .toList();

          return ApiResponse<List<Artikel>>(
            success: true,
            message: response.message,
            data: artikelList,
          );
        } else {
          print('❌ Unexpected data format');
          return ApiResponse<List<Artikel>>(
            success: false,
            message: 'Unexpected response format',
            data: [],
          );
        }
      }

      return ApiResponse<List<Artikel>>(
        success: false,
        message: response.message,
        data: [],
      );
    } catch (e) {
      print('❌ Error in getArtikels: $e');
      return ApiResponse<List<Artikel>>(
        success: false,
        message: 'Failed to load articles: $e',
        data: [],
      );
    }
  }

  Future<ApiResponse<Artikel>> getArtikelBySlug(String slug) async {
    try {
      final response = await _apiService.get<dynamic>('/artikel/search/$slug');

      print('🔍 Artikel by Slug Response:');
      print('Success: ${response.success}');
      print('Message: ${response.message}');
      print('Data: ${response.data}');

      if (response.success && response.data != null) {
        final data = response.data;

        // Handle nested data structure (data.data)
        if (data is Map<String, dynamic>) {
          Map<String, dynamic> artikelData;

          if (data['data'] is Map<String, dynamic>) {
            artikelData = data['data'];
          } else {
            artikelData = data;
          }

          final artikel = Artikel.fromJson(artikelData);
          print('✅ Successfully parsed artikel: ${artikel.judul}');

          return ApiResponse<Artikel>(
            success: true,
            message: response.message,
            data: artikel,
          );
        }
      }

      return ApiResponse<Artikel>(
        success: false,
        message: 'Artikel tidak ditemukan',
        data: null,
      );
    } catch (e) {
      print('❌ Error in getArtikelBySlug: $e');
      return ApiResponse<Artikel>(
        success: false,
        message: 'Failed to load article: $e',
        data: null,
      );
    }
  }

  Future<ApiResponse<List<Artikel>>> searchArtikels(
    String query, {
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      final response = await _apiService.get<List<Artikel>>(
        '/artikel/search',
        queryParameters: {'q': query, 'page': page, 'per_page': perPage},
        fromJson: (data) {
          if (data is List) {
            return data.map((item) => Artikel.fromJson(item)).toList();
          }
          return [];
        },
      );

      return response;
    } catch (e) {
      return ApiResponse<List<Artikel>>(
        success: false,
        message: 'Failed to search articles: $e',
        data: null,
      );
    }
  }

  Future<ApiResponse<List<Artikel>>> getLatestArtikels({int limit = 5}) async {
    try {
      final response = await _apiService.get<List<Artikel>>(
        '/artikel',
        queryParameters: {'page': 1, 'per_page': limit},
        fromJson: (data) {
          if (data is List) {
            return data.map((item) => Artikel.fromJson(item)).toList();
          }
          return [];
        },
      );

      return response;
    } catch (e) {
      return ApiResponse<List<Artikel>>(
        success: false,
        message: 'Failed to load latest articles: $e',
        data: null,
      );
    }
  }

  Future<ApiResponse<List<Artikel>>> getPopularArtikels({int limit = 5}) async {
    try {
      final response = await _apiService.get<List<Artikel>>(
        '/artikel',
        queryParameters: {'page': 1, 'per_page': limit, 'sort': 'popular'},
        fromJson: (data) {
          if (data is List) {
            return data.map((item) => Artikel.fromJson(item)).toList();
          }
          return [];
        },
      );

      return response;
    } catch (e) {
      return ApiResponse<List<Artikel>>(
        success: false,
        message: 'Failed to load popular articles: $e',
        data: null,
      );
    }
  }

  List<Artikel>? parseArtikelList(dynamic data) {
    try {
      if (data is List) {
        return data.map((item) => Artikel.fromJson(item)).toList();
      } else if (data is Map<String, dynamic> && data['data'] is List) {
        return (data['data'] as List)
            .map((item) => Artikel.fromJson(item))
            .toList();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Artikel? parseSingleArtikel(dynamic data) {
    try {
      if (data is Map<String, dynamic>) {
        return Artikel.fromJson(data);
      } else if (data is Map<String, dynamic> &&
          data['data'] is Map<String, dynamic>) {
        return Artikel.fromJson(data['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
