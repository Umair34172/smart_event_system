import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../screens/user/favorite_screen.dart';

class CustomDrawer extends StatelessWidget {
  final Function(int)? onTabChange;

  const CustomDrawer({
    super.key,
    this.onTabChange,
  });

  String _getUserName() {
    final user = FirebaseAuth.instance.currentUser;
    return user?.displayName ?? user?.email?.split('@')[0] ?? 'User';
  }

  String _getUserEmail() {
    final user = FirebaseAuth.instance.currentUser;
    return user?.email ?? 'user@gmail.com';
  }

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Logout"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(_getUserName()),
            accountEmail: Text(_getUserEmail()),
            decoration: const BoxDecoration(
              color: AppColors.primary,
            ),
          ),

          ListTile(
            leading: const Icon(Icons.home),
            title: const Text("Home"),
            onTap: () {
              Navigator.pop(context);
              if (onTabChange != null) {
                onTabChange!(0);
              } else {
                Navigator.pushReplacementNamed(context, '/home');
              }
            },
          ),

          ListTile(
            leading: const Icon(Icons.event_available),
            title: const Text("My Events"),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/my_registered_events');
            },
          ),

          ListTile(
            leading: const Icon(Icons.favorite, color: Colors.red),
            title: const Text("My Favorites"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FavoriteScreen(),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.person, color: AppColors.primary),
            title: const Text("Profile"),
            onTap: () {
              Navigator.pop(context);

              if (onTabChange != null) {
                onTabChange!(3); // Bottom Navigation ka Profile tab
              } else {
                Navigator.pushNamed(context, '/profile');
              }
            },
          ),

          const Spacer(),

          ListTile(
            leading: const Icon(
              Icons.logout,
              color: Colors.red,
            ),
            title: const Text(
              "Logout",
              style: TextStyle(color: Colors.red),
            ),
            onTap: () => _logout(context),
          ),
        ],
      ),
    );
  }
}