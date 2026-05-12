import 'dart:convert';

import 'package:prarunafoundation_new_app/app/models/store_product_model.dart';
import 'package:prarunafoundation_new_app/common/utils/constants.dart';
import 'package:prarunafoundation_new_app/common/utils/http_handler.dart';

class StoreService {
  static Future<List<StoreProductModel>> getProducts({
    int offset = 0,
    int limit = 100,
    bool? free,
    bool? freeShipping,
    bool? discount,
    String? sort,
    List<String>? types,
    String? cat,
    List<String>? options,
  }) async {
    try {
      final params = <String>[];
      params.add('offset=$offset');
      params.add('limit=$limit');

      if (free == true) params.add('free=1');
      if (freeShipping == true) params.add('free_shipping=1');
      if (discount == true) params.add('discount=1');
      if (sort != null && sort.isNotEmpty) params.add('sort=$sort');
      if (types != null && types.isNotEmpty) {
        for (final t in types) {
          params.add('type[]=${Uri.encodeComponent(t)}');
        }
      }
      if (cat != null && cat.isNotEmpty) params.add('cat=$cat');
      if (options != null && options.isNotEmpty) {
        params.add('options=${options.join('|')}');
      }

      final url = '${Constants.baseUrl}products?${params.join('&')}';
      print('STORE URL: $url');

      final res = await httpGet(url);
      final jsonRes = jsonDecode(res.body) as Map<String, dynamic>;

      if (jsonRes['success'] == true) {
        final dynamic d = jsonRes['data'];
        List<dynamic> data = [];
        if (d is Map<String, dynamic>) {
          final p = d['products'];
          if (p is List) data = List<dynamic>.from(p);
        } else if (d is List) {
          data = List<dynamic>.from(d);
        }
        return data
            .map((e) => StoreProductModel.fromJson(
                Map<String, dynamic>.from(e as Map)))
            .toList();
      }
      return [];
    } catch (e) {
      print('STORE ERROR: $e');
      return [];
    }
  }

  static Future<List<dynamic>> getProductComments(int productId) async {
    try {
      String url = '${Constants.baseUrl}products/$productId/comments';
      var res = await httpGet(url);
      var jsonRes = jsonDecode(res.body);
      if (jsonRes is Map && jsonRes['success'] == true) {
        final dynamic data = jsonRes['data'];
        if (data is List) return List<dynamic>.from(data);
        if (data is Map) {
          final dynamic comments = data['comments'] ?? data['product_comments'] ?? data['items'];
          if (comments is List) return List<dynamic>.from(comments);
          final dynamic product = data['product'];
          if (product is Map && product['comments'] is List) {
            return List<dynamic>.from(product['comments']);
          }
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<bool> submitComment(int productId, String comment) async {
    try {
      String url = '${Constants.baseUrl}panel/comments';
      var res = await httpPostWithToken(
        url,
        {
          "item_id": productId.toString(),
          "item_name": "product",
          "comment": comment,
        },
        isRedirectingStatusCode: false,
      );
      var jsonRes = jsonDecode(res.body);
      print('COMMENT SUBMIT RESPONSE: ${res.body}');
      return jsonRes['success'] == true || jsonRes['status'] == 'stored';
    } catch (e) {
      return false;
    }
  }

  static Future<List<StoreProductModel>> getProductsBySeller(
      String sellerName) async {
    try {
      final all = await getProducts();
      return all
          .where((p) =>
              (p.sellerName ?? '').toLowerCase() ==
              sellerName.toLowerCase())
          .toList();
    } catch (e) {
      return [];
    }
  }
}
