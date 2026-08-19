import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../utils/app_colors.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState
    extends State<AdminDashboardScreen> {

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  // ---------------- NAVIGATION ----------------

  void _goToCreateEvent() {
    Navigator.pushNamed(context, '/admin_create_event');
  }

  void _goToManageEvents() {
    Navigator.pushNamed(context, '/admin_manage_events');
  }

  void _goToRegistrations() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Registrations module coming soon!"),
      ),
    );
  }

  // Admin QR Scanner
  void _goToAdminQRScanner() {
    Navigator.pushNamed(context, '/admin_qr_scanner');
  }

  //  Certificates
  void _goToCertificates() {
    Navigator.pushNamed(context, '/admin_certificates');
  }

  // Attendance Events
  void _goToAttendance() {
    Navigator.pushNamed(context, '/attendance_events');
  }

  // Generate Certificate
  void _goToGenerateCertificate() {
    // Pehle events list open karo
    Navigator.pushNamed(context, '/attendance_events');
  }
  void _logout() async {
    await _auth.signOut();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
          (route) => false,
    );
  }

  // ---------------- HEADER ----------------

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [

          Text(
            "Welcome Admin 👋",
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 8),

          Text(
            "Manage Events, Registrations and QR Attendance",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- STAT CARD ----------------

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String collection,
    Color color = Colors.blue,
  }) {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection(collection).snapshots(),
      builder: (context, snapshot) {

        int count = 0;

        if (snapshot.hasData) {
          count = snapshot.data!.docs.length;
        }

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                blurRadius: 6,
                color: Colors.black.withOpacity(.05),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              CircleAvatar(
                radius: 22,
                backgroundColor: color.withOpacity(.15),
                child: Icon(
                  icon,
                  color: color,
                  size: 22,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                "$count",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------- TODAY'S EVENTS ----------------

  Widget _buildTodayEventsCard() {
    final today = DateTime.now();
    final todayStr = "${today.day}/${today.month}/${today.year}";

    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection("events").snapshots(),
      builder: (context, snapshot) {
        int count = 0;
        if (snapshot.hasData) {
          final docs = snapshot.data!.docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return data["date"] == todayStr;
          }).toList();
          count = docs.length;
        }

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                blurRadius: 6,
                color: Colors.black.withOpacity(.05),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.purple.withOpacity(.15),
                child: const Icon(
                  Icons.today,
                  color: Colors.purple,
                  size: 22,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "$count",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Today's Events",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------- DASHBOARD TILE ----------------

  Widget _dashboardTile({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              blurRadius: 6,
              color: Colors.black.withOpacity(.05),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            CircleAvatar(
              radius: 24,
              backgroundColor: color.withOpacity(.15),
              child: Icon(
                icon,
                size: 24,
                color: color,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- BUILD ----------------

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xffF7F8FC),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text(
          "Admin Dashboard",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      drawer: Drawer(
        child: ListView(
          children: [

            const DrawerHeader(
              decoration: BoxDecoration(
                color: AppColors.primary,
              ),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  "Admin Panel",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text("Dashboard"),
              onTap: () {
                Navigator.pop(context);
              },
            ),

            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Logout"),
              onTap: _logout,
            ),
          ],
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [

            _buildHeader(),

            const SizedBox(height: 20),

            //  STATS CARDS
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.1,
              children: [

                _buildStatCard(
                  icon: Icons.event,
                  title: "Events",
                  collection: "events",
                  color: Colors.blue,
                ),

                _buildStatCard(
                  icon: Icons.people,
                  title: "Users",
                  collection: "users",
                  color: Colors.green,
                ),

                _buildTodayEventsCard(),

                // FIXED: Registrations count using 'collectionGroup' for actual registrations
                StreamBuilder<QuerySnapshot>(
                  stream: _firestore.collectionGroup("my_events").snapshots(),
                  builder: (context, snapshot) {
                    int count = 0;
                    if (snapshot.hasData) {
                      count = snapshot.data!.docs.length;
                    }
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 6,
                            color: Colors.black.withOpacity(.05),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: Colors.orange.withOpacity(.15),
                            child: const Icon(
                              Icons.assignment_turned_in,
                              color: Colors.orange,
                              size: 22,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "$count",
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            "Registrations",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

              ],
            ),

            const SizedBox(height: 25),

            const Text(
              "Quick Actions",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            // 2x3 Grid (6 items)
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.0,
              children: [

                // 1️⃣ Create Event
                _dashboardTile(
                  icon: Icons.add_circle,
                  title: "Create Event",
                  color: Colors.blue,
                  onTap: _goToCreateEvent,
                ),

                // 2️⃣ Manage Events
                _dashboardTile(
                  icon: Icons.event_note,
                  title: "Manage Events",
                  color: Colors.green,
                  onTap: _goToManageEvents,
                ),

                // 3️⃣ QR Scanner
                _dashboardTile(
                  icon: Icons.qr_code_scanner,
                  title: "QR Scanner",
                  color: Colors.teal,
                  onTap: _goToAdminQRScanner,
                ),

                // 4️⃣ Attendance
                _dashboardTile(
                  icon: Icons.analytics,
                  title: "Attendance",
                  color: Colors.purple,
                  onTap: _goToAttendance,
                ),

                // 5️⃣ Certificates
                _dashboardTile(
                  icon: Icons.workspace_premium,
                  title: "Certificates",
                  color: Colors.red,
                  onTap: _goToCertificates,
                ),

                // 6️⃣ Generate Certificate
                _dashboardTile(
                  icon: Icons.add,
                  title: "Generate Certificate",
                  color: Colors.orange,
                  onTap: _goToGenerateCertificate,
                ),

              ],
            ),

            const SizedBox(height: 25),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 6,
                    color: Colors.black.withOpacity(.05),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [

                  Row(
                    children: [

                      Icon(
                        Icons.info,
                        color: Colors.blue,
                        size: 20,
                      ),

                      SizedBox(width: 8),

                      Text(
                        "Admin Information",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),

                    ],
                  ),

                  SizedBox(height: 12),

                  Text(
                    "• Create and manage university events\n"
                        "• View all registrations\n"
                        "• Scan QR Codes for attendance\n"
                        "• Generate certificates\n"
                        "• Monitor event statistics",
                    style: TextStyle(
                      height: 1.6,
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),

                ],
              ),
            ),

            const SizedBox(height: 20),

          ],
        ),
      ),
    );
  }
}