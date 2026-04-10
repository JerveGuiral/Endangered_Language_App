import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 60,
              backgroundColor: Colors.brown,
              child: Icon(Icons.person, size: 80, color: Colors.white),
            ),
            const SizedBox(height: 24),
            const Text(
              'Language Learner',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Text(
              'Member since April 2026',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            const ListTile(
              leading: Icon(Icons.email, color: Colors.brown),
              title: Text('Email'),
              subtitle: Text('learner@mindanao.org'),
            ),
            const Divider(),
            const ListTile(
              leading: Icon(Icons.language, color: Colors.brown),
              title: Text('Interests'),
              subtitle: Text('Blaan, Higaonon, Maranao'),
            ),
            const Divider(),
            const ListTile(
              leading: Icon(Icons.settings, color: Colors.brown),
              title: Text('Settings'),
              trailing: Icon(Icons.chevron_right),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[50],
                foregroundColor: Colors.red,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Log Out'),
            ),
          ],
        ),
      ),
    );
  }
}
