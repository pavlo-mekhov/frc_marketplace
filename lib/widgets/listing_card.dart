import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/listing.dart';

class ListingCard extends StatelessWidget {
  final Listing listing;

  const ListingCard({required this.listing});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1.5,
            child: CachedNetworkImage(
              imageUrl: listing.images.first,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(color: Colors.grey[200]),
              errorWidget: (_, __, ___) => Icon(Icons.broken_image),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(8),
            child: Text(listing.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Text('\$${listing.price.toStringAsFixed(0)}'),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Text('${listing.area}', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}