import 'package:flutter/material.dart';
import '../services/listing_service.dart';
import '../models/listing.dart';

class ListingsProvider with ChangeNotifier {
  final service = ListingService();
  final listings = <Listing>[];
  int _page = 1;
  bool isLoading = false;
  bool hasMore = true;

  String selectedArea = 'All';
  double minPrice = 0;
  double maxPrice = 20000;

  Future<void> refresh() async {
    _page = 1;
    listings.clear();
    hasMore = true;
    await loadMore();
  }

  Future<void> loadMore() async {
    if (isLoading || !hasMore) return;
    isLoading = true;
    notifyListeners();

    try {
      final result = await service.fetchFilteredPaged(
        page: _page,
        area: selectedArea == 'All' ? null : selectedArea,
        minPrice: minPrice,
        maxPrice: maxPrice,
      );
      listings.addAll(result.items);
      hasMore = result.hasMore;
      _page++;
    } catch (e) {
      // Handle error
    }

    isLoading = false;
    notifyListeners();
  }

  void updateFilters({String? area, double? min, double? max}) {
    selectedArea = area ?? selectedArea;
    minPrice = min ?? minPrice;
    maxPrice = max ?? maxPrice;
    refresh();
  }
}