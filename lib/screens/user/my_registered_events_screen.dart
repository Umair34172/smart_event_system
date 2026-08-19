import 'package:flutter/material.dart';
import '../../models/event_model.dart';
import '../../services/registration_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/event_card.dart';
import '../../widgets/custom_search_bar.dart';
import '../../widgets/empty_event_widget.dart';
import 'event_details_screen.dart';

class MyRegisteredEventsScreen extends StatefulWidget {
  const MyRegisteredEventsScreen({super.key});

  @override
  State<MyRegisteredEventsScreen> createState() =>
      _MyRegisteredEventsScreenState();
}

class _MyRegisteredEventsScreenState
    extends State<MyRegisteredEventsScreen> {
  final RegistrationService _registrationService =
  RegistrationService();

  final TextEditingController _searchController =
  TextEditingController();

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<EventModel> _filterEvents(List<EventModel> events) {
    if (_searchQuery.isEmpty) return events;

    return events.where((event) {
      return event.title
          .toLowerCase()
          .contains(_searchQuery.toLowerCase()) ||
          event.venue
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
    }).toList();
  }

  Future<void> _refresh() async {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text(
          "My Registered Events",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),

      body: Column(
        children: [

          Padding(
            padding: const EdgeInsets.all(16),
            child: CustomSearchBar(
              controller: _searchController,
              onSearchChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),

          Expanded(
            child: StreamBuilder<List<EventModel>>(
              stream:
              _registrationService.getRegisteredEvents(),
              builder: (context, snapshot) {

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return EmptyEventWidget(
                    title: "Something went wrong",
                    subtitle: snapshot.error.toString(),
                    onRetry: _refresh,
                  );
                }

                if (!snapshot.hasData ||
                    snapshot.data!.isEmpty) {
                  return const EmptyEventWidget(
                    title: "No Registered Events",
                    subtitle:
                    "Register for an event to see it here.",
                  );
                }

                final events =
                _filterEvents(snapshot.data!);

                if (events.isEmpty) {
                  return const EmptyEventWidget(
                    title: "No Matching Event",
                    subtitle:
                    "Try another search keyword.",
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: events.length,
                    itemBuilder: (context, index) {

                      final event = events[index];

                      // Dismissible with InkWell
                      return Dismissible(
                        key: Key(event.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 25),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        confirmDismiss: (_) async {
                          return await showDialog<bool>(
                            context: context,
                            builder: (_) {
                              return AlertDialog(
                                title: const Text("Cancel Registration"),
                                content: const Text(
                                  "Are you sure you want to cancel your registration?",
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context, false);
                                    },
                                    child: const Text("No"),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(context, true);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                    ),
                                    child: const Text("Yes"),
                                  ),
                                ],
                              );
                            },
                          ) ??
                              false;
                        },
                        onDismissed: (_) async {
                          await _registrationService.cancelRegistration(event.id);

                          if (!mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Registration Cancelled"),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EventDetailsScreen(
                                  event: event,
                                ),
                              ),
                            );
                          },
                          child: EventCard(
                            event: event,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}