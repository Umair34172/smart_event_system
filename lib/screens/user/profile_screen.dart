import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../services/user_service.dart';
import '../../services/event_service.dart';
import '../../services/certificate_service.dart';
import '../../utils/app_colors.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserService _userService = UserService();
  final EventService _eventService = EventService();
  final CertificateService _certificateService = CertificateService();

  // ==================== SECTION TITLE ====================
  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ==================== HEADER ====================
  Widget _buildHeader(Map<String, dynamic> data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(
        top: 45,
        bottom: 35,
        left: 20,
        right: 20,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            Color(0xff8B5CF6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(35),
          bottomRight: Radius.circular(35),
        ),
      ),
      child: Column(
        children: [
          //  Profile Avatar - Without Camera Icon
          CircleAvatar(
            radius: 52,
            backgroundColor: Colors.white,
            child: CircleAvatar(
              radius: 48,
              backgroundColor: AppColors.primary,
              child: Text(
                (data["fullName"] ?? "U")[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            data["fullName"] ?? "",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            data["email"] ?? "",
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditProfileScreen(
                    userData: data,
                  ),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            icon: const Icon(Icons.edit),
            label: const Text("Edit Profile"),
          ),
        ],
      ),
    );
  }

  // ==================== STAT CARD ====================
  Widget _statCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(18),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withAlpha(30),
            child: Icon(
              icon,
              color: color,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
            ),
          )
        ],
      ),
    );
  }

  // ==================== STATISTICS ====================
  Widget _buildStatistics(String uid) {
    return Row(
      children: [
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _eventService.getRegisteredEvents(uid),
            builder: (_, snapshot) {
              int total = 0;
              if (snapshot.hasData) {
                total = snapshot.data!.docs.length;
              }
              return _statCard(
                icon: Icons.event,
                title: "My Events",
                value: total.toString(),
                color: Colors.blue,
              );
            },
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _certificateService.getUserCertificates(uid),
            builder: (_, snapshot) {
              int total = 0;
              if (snapshot.hasData) {
                total = snapshot.data!.docs.length;
              }
              return _statCard(
                icon: Icons.workspace_premium,
                title: "Certificates",
                value: total.toString(),
                color: Colors.orange,
              );
            },
          ),
        )
      ],
    );
  }

  // ==================== INFO CARD ====================
  Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 8,
        ),
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withAlpha(30),
          child: Icon(
            icon,
            color: AppColors.primary,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 13,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  // ==================== ACTION TILE ====================
  Widget _actionTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color iconColor = AppColors.primary,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: iconColor.withAlpha(30),
          child: Icon(
            icon,
            color: iconColor,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 18),
        onTap: onTap,
      ),
    );
  }

  // ==================== LOGOUT DIALOG ====================
  Future<void> _showLogoutDialog(BuildContext context) async {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.logout, color: Colors.red),
              SizedBox(width: 10),
              Text("Logout"),
            ],
          ),
          content: const Text(
            "Are you sure you want to logout?",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () async {
                await _userService.logout();
                if (context.mounted) {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    "/login",
                        (route) => false,
                  );
                }
              },
              child: const Text(
                "Logout",
                style: TextStyle(color: Colors.white),
              ),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: StreamBuilder(
        stream: _userService.getUserData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 60,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 10),
                  Text("Error: ${snapshot.error}"),
                ],
              ),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Text("User data not found"),
            );
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final uid = FirebaseAuth.instance.currentUser!.uid;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // ==================== HEADER ====================
              _buildHeader(data),

              const SizedBox(height: 22),

              // ==================== STATISTICS ====================
              _buildStatistics(uid),

              const SizedBox(height: 25),

              // ==================== PERSONAL INFORMATION ====================
              _sectionTitle("Personal Information"),

              _infoCard(
                icon: Icons.person,
                title: "Full Name",
                value: data["fullName"] ?? "Not Set",
              ),

              _infoCard(
                icon: Icons.email,
                title: "Email",
                value: data["email"] ?? "Not Set",
              ),

              _infoCard(
                icon: Icons.phone,
                title: "Phone",
                value: data["phone"] ?? "Not Set",
              ),

              const SizedBox(height: 25),

              // ==================== QUICK ACTIONS ====================
              _sectionTitle("Quick Actions"),

              _actionTile(
                context: context,
                icon: Icons.event,
                title: "My Events",
                onTap: () {
                  Navigator.pushNamed(context, "/my_registered_events");
                },
              ),

              _actionTile(
                context: context,
                icon: Icons.workspace_premium,
                title: "My Certificates",
                onTap: () {
                  Navigator.popUntil(context, (route) => route.isFirst);

                  Navigator.pushReplacementNamed(
                    context,
                    '/home',
                    arguments: 2,
                  );
                },
              ),

              _actionTile(
                context: context,
                icon: Icons.lock_reset,
                title: "Change Password",
                onTap: () {
                  Navigator.pushNamed(context, "/change_password");
                },
              ),

              _actionTile(
                context: context,
                icon: Icons.info_outline,
                title: "About App",
                onTap: () {
                  Navigator.pushNamed(context, "/about_app");
                },
              ),

              // const SizedBox(height: 25),

              // ==================== SETTINGS ====================
              // _sectionTitle("Settings"),
              //
              // _actionTile(
              //   context: context,
              //   icon: Icons.notifications,
              //   title: "Notifications",
              //   onTap: () {},
              // ),
              //
              // _actionTile(
              //   context: context,
              //   icon: Icons.dark_mode,
              //   title: "Dark Mode",
              //   onTap: () {},
              // ),


              const SizedBox(height: 30),

              // ==================== LOGOUT BUTTON ====================
              SizedBox(
                height: 55,
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: () {
                    _showLogoutDialog(context);
                  },
                  icon: const Icon(
                    Icons.logout,
                    color: Colors.white,
                  ),
                  label: const Text(
                    "Logout",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}