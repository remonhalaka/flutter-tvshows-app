import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_model.dart';
import 'home.dart';
import 'favorites.dart';
import 'history.dart';
import 'login.dart';
import 'signup.dart';

class MainDrawer extends StatelessWidget {
  const MainDrawer({super.key});

  void _goTo(BuildContext context, Widget page) {
    Navigator.pop(context);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthModel>();

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(auth.name ?? ''),
            accountEmail: Text(auth.email ?? ''),
            currentAccountPicture: const CircleAvatar(
              child: Icon(Icons.person),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            onTap: () => _goTo(context, const Home()),
          ),
          if (!auth.isAuthenticated) ...[
            ListTile(
              leading: const Icon(Icons.login),
              title: const Text('Login'),
              onTap: () => _goTo(context, const Login()),
            ),
            ListTile(
              leading: const Icon(Icons.person_add),
              title: const Text('Signup'),
              onTap: () => _goTo(context, const Signup()),
            ),
          ] else ...[
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Favorites'),
              onTap: () => _goTo(context, const Favorites()),
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('History'),
              onTap: () => _goTo(context, const HistoryPage()),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                await auth.logout();
                if (context.mounted) {
                  _goTo(context, const Home());
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}
