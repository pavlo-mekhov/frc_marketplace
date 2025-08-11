import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:frc_marketplace/providers/listings_provider.dart' as lp;

import 'pages/splash_page.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';
import 'pages/listing_detail_page.dart';
import 'pages/create_listing_page.dart';
import 'pages/profile_page.dart';

void main() {
  runApp(
    ChangeNotifierProvider<lp.ListingsProvider>(
      // If your provider needs initial data, kick it off here.
      create: (_) => lp.ListingsProvider()..refresh(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  static const String title = 'FRC Marketplace';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: title,
      debugShowCheckedModeBanner: false,
      // Make sure these routeName constants exist on each page.
      initialRoute: SplashPage.routeName,
      routes: {
        SplashPage.routeName: (_) => SplashPage(),
        LoginPage.routeName: (_) => LoginPage(),
        HomePage.routeName: (_) => const HomePage(),
        ProfilePage.routeName: (_) => ProfilePage(),
      },
      // Handle dynamic route like: /listing/123
      onGenerateRoute: (settings) {
        final name = settings.name;
        if (name == null) return null;

        final uri = Uri.parse(name);
        if (uri.pathSegments.length == 2 && uri.pathSegments.first == 'listing') {
          final id = uri.pathSegments[1];
          return MaterialPageRoute(
            builder: (_) => ListingDetailPage(listingId: id),
            settings: settings,
          );
        }
        return null; // Triggers onUnknownRoute
      },
      // Graceful fallback for unknown routes
      onUnknownRoute: (settings) => MaterialPageRoute(
        builder: (_) => const HomePage(),
        settings: settings,
      ),
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
    );
  }
}