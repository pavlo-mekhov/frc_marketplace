import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/listing.dart';

class PagedResult {
  final List<Listing> items;
  final bool hasMore;
  PagedResult(this.items, this.hasMore);
}

class ListingService {
  static const _endpoint = 'https://script.google.com/macros/s/YOUR_SCRIPT_ID/exec';

  Future<PagedResult> fetchFilteredPaged({
    int page = 1,
    int pageSize = 20,
    String? area,
    double? minPrice,
    double? maxPrice,
  }) async {
    final params = {
      'page': '$page',
      'pageSize': '$pageSize',
      if (area != null && area != 'All') 'area': area,
      if (minPrice != null) 'minPrice': '$minPrice',
      if (maxPrice != null) 'maxPrice': '$maxPrice',
    };

    final uri = Uri.parse(_endpoint).replace(queryParameters: params);
    final res = await http.get(uri);

    if (res.statusCode != 200) throw Exception('Failed to load');

    final data = json.decode(res.body);
    final listings = (data['data'] as List).map((j) => Listing.fromJson(j)).toList();
    return PagedResult(listings, data['hasMore'] == true);
  }
}