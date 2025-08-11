import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:frc_marketplace/providers/listings_provider.dart' as lp;

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);
  static const String routeName = '/home';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<lp.ListingsProvider>(); // use the alias
    final listings = provider.listings;

    return Scaffold(
      appBar: AppBar(
        title: const Text('FRC Marketplace'),
      ),
      body: Builder(
        builder: (context) {
          // Initial loading state
          if (provider.isLoading && listings.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          // Empty state (not loading but no data)
          if (!provider.isLoading && listings.isEmpty) {
            return RefreshIndicator(
              onRefresh: provider.refresh,
              child: ListView(
                children: const [
                  SizedBox(height: 160),
                  Center(child: Text('No listings yet')),
                  SizedBox(height: 12),
                  Center(child: Text('Pull down to refresh')),
                ],
              ),
            );
          }

          // Data state
          return RefreshIndicator(
            onRefresh: provider.refresh,
            child: ListView.separated(
              itemCount: listings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 4),
              itemBuilder: (context, index) {
                final listing = listings[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: listing.images.isNotEmpty
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.network(
                        listing.images.first,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                        const Icon(Icons.broken_image),
                      ),
                    )
                        : const Icon(Icons.image_not_supported),
                    title: Text(
                      listing.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text('\$${listing.price.toStringAsFixed(2)}'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      // Use your dynamic named route: /listing/:id
                      Navigator.pushNamed(context, '/listing/${listing.id}');
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to your create listing page by route name
          Navigator.pushNamed(context, '/create');
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}