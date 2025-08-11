import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Example provider with an in-memory cache
class ListingsProvider extends ChangeNotifier {
  final List<Listing> _items = [];

  List<Listing> get items => List.unmodifiable(_items);

  Listing? findById(String id) {
    try {
      return _items.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> refresh() async {
    // TODO: load from your ListingService
    // _items = await service.fetchAll();
    notifyListeners();
  }
}

class ListingDetailPage extends StatelessWidget {
  final String listingId;
  const ListingDetailPage({Key? key, required this.listingId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final listing = context.watch<ListingsProvider>().findById(listingId);

    return Scaffold(
      appBar: AppBar(title: const Text('Listing details')),
      body: listing == null
          ? const Center(child: CircularProgressIndicator())
          : _ListingBody(listing: listing),
    );
  }
}

class _ListingBody extends StatelessWidget {
  final Listing listing;
  const _ListingBody({Key? key, required this.listing}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: listing.images.isEmpty
              ? const ColoredBox(color: Colors.black12)
              : Image.network(listing.images.first, fit: BoxFit.cover),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(listing.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text('\$${listing.price.toStringAsFixed(2)}',
                  style: theme.textTheme.headlineSmall?.copyWith(color: theme.colorScheme.primary)),
              const SizedBox(height: 16),
              Text(listing.description, style: theme.textTheme.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }
}

// Reuse the Listing model from Option A
class Listing {
  final String id;
  final String title;
  final double price;
  final String description;
  final List<String> images;

  Listing({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    this.images = const [],
  });
}