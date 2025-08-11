import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  static const String routeName = '/profile';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('My Profile')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(radius: 40, child: Icon(Icons.person, size: 48)),
            SizedBox(height: 12),
            Text('Mentor Name', style: TextStyle(fontSize: 20)),
            SizedBox(height: 20),
            ListTile(
              leading: Icon(Icons.list),
              title: Text('My Listings'),
              onTap: () {
                // TODO: navigate to mentor’s listing dashboard
              },
            ),
            ListTile(
              leading: Icon(Icons.logout),
              title: Text('Sign Out'),
              onTap: () {
                // TODO: sign out flow
              },
            ),
          ],
        ),
      ),
    );
  }
}