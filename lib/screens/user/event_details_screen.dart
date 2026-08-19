import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/event_model.dart';
import '../../utils/app_colors.dart';
import '../../widgets/event_info_tile.dart';
import '../../widgets/event_stat_card.dart';
import '../../services/favorite_service.dart';
import '../../services/share_service.dart';
import '../../services/map_service.dart';
import '../../services/registration_service.dart';
import '../../services/event_statistics_service.dart';

class EventDetailsScreen extends StatefulWidget {
  final EventModel event;

  const EventDetailsScreen({
    super.key,
    required this.event,
  });

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  final FavoriteService _favoriteService = FavoriteService();
  final ShareService _shareService = ShareService();
  final MapService _mapService = MapService();
  final RegistrationService _registrationService = RegistrationService();
  final EventStatisticsService _statisticsService = EventStatisticsService();
  bool _isLoading = false;

  //  Keep this for backward compatibility (if needed)
  Stream<int> _registeredUsersCount() {
    return FirebaseFirestore.instance
        .collection('events')
        .doc(widget.event.id)
        .collection('registeredUsers')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  Future<void> _registerEvent() async {
    final event = widget.event;

    // Check if already registered
    final alreadyRegistered = await _registrationService.isAlreadyRegistered(
      event.id,
    );

    if (alreadyRegistered) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "You are already registered for this event.",
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Confirmation Dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text("Register Event"),
          content: Text(
            "Do you want to register for\n\n${event.title} ?",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: const Text("Register"),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    // Register the event
    await _registrationService.registerEvent(event);

    if (!mounted) return;

    // Success Dialog
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Column(
            children: const [
              Icon(
                Icons.check_circle,
                size: 70,
                color: Colors.green,
              ),
              SizedBox(height: 10),
              Text("Registration Successful"),
            ],
          ),
          content: const Text(
            "Congratulations!\n\nYour seat has been reserved.",
            textAlign: TextAlign.center,
          ),
          actions: [
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text("Continue"),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;

    return Scaffold(
      backgroundColor: const Color(0xffF7F8FC),

      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                blurRadius: 12,
                color: Colors.black12,
                offset: Offset(0, -3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ✅ Register / QR Button based on registration status
              StreamBuilder<bool>(
                stream: _registrationService.registrationStatus(event.id),
                builder: (context, snapshot) {
                  final isRegistered = snapshot.data ?? false;

                  if (isRegistered) {
                    // ✅ Show QR Code Button
                    return SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.qr_code),
                        label: const Text(
                          "Show QR Code",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            "/qr_code",
                            arguments: event,
                          );
                        },
                      ),
                    );
                  }

                  // Show Register Button
                  return SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _registerEvent,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Text(
                        "Register Now",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),

      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            elevation: 0,
            backgroundColor: AppColors.primary,

            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  color: Colors.black,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),

            actions: [
              // Share Button
              Container(
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.share,
                    color: Colors.black,
                  ),
                  onPressed: () async {
                    await _shareService.shareEvent(event);
                  },
                ),
              ),

              // Favorite Button
              StreamBuilder<bool>(
                stream: _favoriteService.isFavorite(event.id),
                builder: (context, snapshot) {
                  final isFavourite = snapshot.data ?? false;
                  return Container(
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: () async {
                        await _favoriteService.toggleFavorite(event);
                      },
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: Icon(
                          isFavourite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          key: ValueKey(isFavourite),
                          color: Colors.red,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],

            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: event.id,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      event.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey.shade300,
                          child: const Icon(
                            Icons.image_not_supported,
                            size: 60,
                            color: Colors.grey,
                          ),
                        );
                      },
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.75),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category & Rating
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: const Text(
                          "Technology",
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.star,
                        color: Colors.amber,
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        "4.9",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Title
                  Text(
                    event.title,
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Info Container with Reusable Widgets
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        EventInfoTile(
                          icon: Icons.calendar_month,
                          title: "Date",
                          value: event.date,
                        ),
                        const Divider(height: 28, indent: 60),
                        EventInfoTile(
                          icon: Icons.access_time,
                          title: "Time",
                          value: "10:00 AM - 04:00 PM",
                        ),
                        const Divider(height: 28, indent: 60),
                        EventInfoTile(
                          icon: Icons.location_on,
                          title: "Venue",
                          value: event.venue,
                        ),
                        const Divider(height: 28, indent: 60),
                        EventInfoTile(
                          icon: Icons.business,
                          title: "Organizer",
                          value: "Iqra University Islamabad",
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Quick Actions Section
                  const Text(
                    "Quick Actions",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 18),

                  Row(
                    children: [
                      // Open Maps Button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            await _mapService.openMap(event.venue);
                          },
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: Colors.green,
                            minimumSize: const Size(
                              double.infinity,
                              55,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: const Icon(
                            Icons.map,
                            color: Colors.white,
                          ),
                          label: const Text(
                            "Open Maps",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),

                      // Share Button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            await _shareService.shareEvent(event);
                          },
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: Colors.orange,
                            minimumSize: const Size(
                              double.infinity,
                              55,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: const Icon(
                            Icons.share,
                            color: Colors.white,
                          ),
                          label: const Text(
                            "Share",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // About Event
                  const Text(
                    "About Event",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    event.description ?? "Join us for an exciting event filled with learning, networking, and innovation.",
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey.shade700,
                      height: 1.7,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Statistics
                  const Text(
                    "Event Statistics",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Dynamic Stats Row using EventStatisticsService
                  Row(
                    children: [
                      // 📊 Registered Count - Dynamic
                      Expanded(
                        child: StreamBuilder<int>(
                          stream: _statisticsService.totalRegistrations(event.id),
                          builder: (context, snapshot) {
                            final count = snapshot.data ?? 0;
                            return EventStatCard(
                              icon: Icons.people,
                              title: "Registered",
                              value: count.toString(),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 14),

                      // 📊 Seats Left - Dynamic
                      Expanded(
                        child: StreamBuilder<int>(
                          stream: _statisticsService.totalRegistrations(event.id),
                          builder: (context, snapshot) {
                            final registered = snapshot.data ?? 0;
                            final totalSeats = event.capacity ?? 200;
                            final left = totalSeats - registered;
                            return EventStatCard(
                              icon: Icons.event_available,
                              title: "Seats Left",
                              value: left > 0 ? left.toString() : "0",
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 14),

                      // 💰 Fee - Dynamic from EventModel
                      Expanded(
                        child: EventStatCard(
                          icon: Icons.workspace_premium,
                          title: "Fee",
                          value: event.fee ?? "FREE",
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 35),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}