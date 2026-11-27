import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/catalog_product.dart';

class PriceApiService {
  static const String _catalogUrl =
      'https://gist.githubusercontent.com/turgutmertselik/1a3a9ce70a9040996edb2423efef17b7/raw/market_fiyatlari.json';

  Future<List<CatalogProduct>> fetchCatalog() async {
    final response = await http
        .get(Uri.parse(_catalogUrl))
        .timeout(const Duration(seconds: 8));

    if (response.statusCode != 200) {
      throw Exception('Fiyat listesi alınamadı (HTTP ${response.statusCode})');
    }

    final decoded =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final updatedAt = (decoded['updated_at'] as String?) ?? '';
    final list = decoded['products'] as List<dynamic>;

    return list
        .map((item) =>
            CatalogProduct.fromJson(item as Map<String, dynamic>, updatedAt))
        .toList();
  }
}