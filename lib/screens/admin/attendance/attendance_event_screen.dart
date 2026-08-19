import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../services/attendance_service.dart';
import '../../../utils/app_colors.dart';

class AttendanceEventsScreen extends StatefulWidget {
  const AttendanceEventsScreen({super.key});

  @override
  State<AttendanceEventsScreen> createState() =>
      _AttendanceEventsScreenState();
}

class _AttendanceEventsScreenState
    extends State<AttendanceEventsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AttendanceService _attendanceService = AttendanceService();

  // ==================== STREAMS ====================

  Stream<QuerySnapshot> _eventsStream() {
    return _firestore
        .collection("events")
        .orderBy("date")
        .snapshots();
  }

  // ==================== EVENT STATISTICS ====================

  Widget _eventStatistics(String eventId) {
    return StreamBuilder<int>(
      stream: _attendanceService.getRegisteredCount(eventId),
      builder: (context, regSnapshot) {
        return StreamBuilder<int>(
          stream: _attendanceService.getPresentCount(eventId),
          builder: (context, preSnapshot) {
            final registered = regSnapshot.data ?? 0;
            final present = preSnapshot.data ?? 0;

            double percentage = 0;
            if (registered > 0) {
              percentage = (present / registered) * 100;
            }

            return Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _infoCard(
                        Icons.people,
                        "Registered",
                        registered.toString(),
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _infoCard(
                        Icons.check_circle,
                        "Present",
                        present.toString(),
                        Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                LinearProgressIndicator(
                  value: registered == 0 ? 0 : present / registered,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(20),
                  backgroundColor: Colors.grey.shade300,
                  color: percentage >= 70
                      ? Colors.green
                      : percentage >= 40
                      ? Colors.orange
                      : Colors.red,
                ),
                const SizedBox(height: 8),
                Text(
                  "${percentage.toStringAsFixed(0)}% Attendance",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ==================== BUILD ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F8FC),

      appBar: AppBar(
        title: const Text(
          "Attendance",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: _eventsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.event_busy,
                    size: 60,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 15),
                  Text(
                    "No Events Found",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Create an event to manage attendance",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          final events = snapshot.data!.docs;

          return RefreshIndicator(
            onRefresh: () async => setState(() {}),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: events.length,
              itemBuilder: (context, index) {
                final event = events[index];
                final data = event.data() as Map<String, dynamic>;

                return _eventCard(
                  event.id,
                  data,
                );
              },
            ),
          );
        },
      ),
    );
  }

  // ==================== EVENT CARD ====================

  Widget _eventCard(
      String eventId,
      Map<String, dynamic> event,
      ) {
    final String title = event["title"] ?? "Unknown Event";
    final String date = event["date"] ?? "No Date";

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          // ✅ Attendance Dashboard
          Navigator.pushNamed(
            context,
            "/admin_attendance",
            arguments: {
              "eventId": eventId,
              "eventTitle": title,
            },
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              // ===== HEADER =====
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary.withOpacity(0.15),
                    child: const Icon(
                      Icons.event,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          date,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 18,
                    color: Colors.grey,
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // ===== STATISTICS =====
              _eventStatistics(eventId),

              const SizedBox(height: 15),

              // ===== GENERATE CERTIFICATE BUTTON =====
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      '/admin_generate_certificate',
                      arguments: {
                        "eventId": eventId,
                        "eventTitle": title,
                      },
                    );
                  },
                  icon: const Icon(Icons.workspace_premium),
                  label: const Text("Generate Certificates"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== INFO CARD ====================

  Widget _infoCard(
      IconData icon,
      String title,
      String value,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 22,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}