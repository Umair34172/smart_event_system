import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'event_details_admin_screen.dart';


import '../../utils/app_colors.dart';

class ManageEventsScreen extends StatefulWidget {
  const ManageEventsScreen({super.key});

  @override
  State<ManageEventsScreen> createState() =>
      _ManageEventsScreenState();
}

class _ManageEventsScreenState
    extends State<ManageEventsScreen> {

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final TextEditingController _searchController =
  TextEditingController();

  String _search = "";

  @override
  void dispose() {

    _searchController.dispose();

    super.dispose();

  }

  Future<void> _deleteEvent(String id) async {

    final confirm = await showDialog<bool>(

      context: context,

      builder: (_) {

        return AlertDialog(

          title: const Text("Delete Event"),

          content: const Text(
              "Are you sure you want to delete this event?"
          ),

          actions: [

            TextButton(

              onPressed: () {

                Navigator.pop(context, false);

              },

              child: const Text("Cancel"),

            ),

            ElevatedButton(

              style: ElevatedButton.styleFrom(

                backgroundColor: Colors.red,

              ),

              onPressed: () {

                Navigator.pop(context, true);

              },

              child: const Text("Delete"),

            ),

          ],

        );

      },

    );

    if (confirm != true) return;

    await _firestore
        .collection("events")
        .doc(id)
        .delete();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(

      const SnackBar(

        backgroundColor: Colors.red,

        content: Text(
            "Event Deleted Successfully"
        ),

      ),

    );

  }

  // Route name match karo main.dart ke saath
  void _editEvent(DocumentSnapshot doc) {

    Navigator.pushNamed(

      context,

      "/admin_edit_event",  // main.dart mein "/admin_edit_event" hai

      arguments: doc,

    );

  }

  void _viewEvent(DocumentSnapshot doc) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminEventDetailsScreen(
          event: doc,
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xffF7F8FC),

      appBar: AppBar(

        title: const Text(

          "Manage Events",

          style: TextStyle(

            fontWeight: FontWeight.bold,

          ),

        ),

        backgroundColor: Colors.white,

        foregroundColor: Colors.black,

        elevation: 0,

      ),

      body: Column(

        children: [

          Padding(

            padding: const EdgeInsets.all(16),

            child: TextField(

              controller: _searchController,

              onChanged: (value) {

                setState(() {

                  _search = value.toLowerCase();

                });

              },

              decoration: InputDecoration(

                hintText: "Search Events",

                prefixIcon:
                const Icon(Icons.search),

                filled: true,

                fillColor: Colors.white,

                border: OutlineInputBorder(

                  borderRadius:
                  BorderRadius.circular(15),

                  borderSide: BorderSide.none,

                ),

              ),

            ),

          ),

          Expanded(

            child: StreamBuilder<QuerySnapshot>(

              stream: _firestore
                  .collection("events")
                  .orderBy("createdAt",
                  descending: true)
                  .snapshots(),

              builder: (context, snapshot) {

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {

                  return const Center(

                    child:
                    CircularProgressIndicator(),

                  );

                }

                if (!snapshot.hasData ||
                    snapshot.data!.docs.isEmpty) {

                  return const Center(

                    child: Text(
                      "No Events Found",
                    ),

                  );

                }

                final docs = snapshot.data!.docs
                    .where((doc) {

                  final title = doc["title"]
                      .toString()
                      .toLowerCase();

                  return title.contains(_search);

                }).toList();

                if (docs.isEmpty) {

                  return const Center(

                    child: Text(
                      "No Matching Event",
                    ),

                  );

                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {

                    final event = docs[index];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(.05),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [

                          ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(18),
                              topRight: Radius.circular(18),
                            ),
                            child: Image.network(
                              event["imageUrl"] ?? "https://picsum.photos/200/150",
                              height: 180,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  height: 180,
                                  color: Colors.grey.shade300,
                                  child: const Center(
                                    child: Icon(
                                      Icons.image_not_supported,
                                      size: 50,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [

                                Text(
                                  event["title"] ?? "No Title",
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 12),

                                Row(
                                  children: [

                                    const Icon(
                                      Icons.calendar_today,
                                      size: 18,
                                      color: Colors.blue,
                                    ),

                                    const SizedBox(width: 8),

                                    Text(
                                      event["date"] ?? "No Date",
                                    ),

                                  ],
                                ),

                                const SizedBox(height: 8),

                                Row(
                                  children: [

                                    const Icon(
                                      Icons.access_time,
                                      size: 18,
                                      color: Colors.orange,
                                    ),

                                    const SizedBox(width: 8),

                                    Text(
                                      event.data().toString().contains("time")
                                          ? event["time"] ?? ""
                                          : "Not Available",
                                    ),

                                  ],
                                ),

                                const SizedBox(height: 8),

                                Row(
                                  children: [

                                    const Icon(
                                      Icons.location_on,
                                      size: 18,
                                      color: Colors.red,
                                    ),

                                    const SizedBox(width: 8),

                                    Expanded(
                                      child: Text(
                                        event["venue"] ?? "No Venue",
                                      ),
                                    ),

                                  ],
                                ),

                                const SizedBox(height: 18),
                                Row(
                                  children: [

                                    // View Button
                                    Expanded(
                                      flex: 1,
                                      child: ElevatedButton.icon(
                                        onPressed: () => _viewEvent(event),
                                        icon: const Icon(Icons.visibility, size: 16),
                                        label: const Text(
                                          "View",
                                          style: TextStyle(fontSize: 13),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.blue,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                          minimumSize: const Size(80, 44),  // Width 80, Height 44
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(20),  // Slightly rounded corners
                                          ),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(width: 8),

                                    // Edit Button
                                    Expanded(
                                      flex: 1,
                                      child: ElevatedButton.icon(
                                        onPressed: () => _editEvent(event),
                                        icon: const Icon(Icons.edit, size: 16),
                                        label: const Text(
                                          "Edit",
                                          style: TextStyle(fontSize: 13),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                          minimumSize: const Size(80, 44),  // width 80, Height 44
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(width: 8),

                                    // Delete Button
                                    Expanded(
                                      flex: 1,
                                      child: ElevatedButton.icon(
                                        onPressed: () => _deleteEvent(event.id),
                                        icon: const Icon(Icons.delete, size: 16),
                                        label: const Text(
                                          "Delete",
                                          style: TextStyle(fontSize: 13),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                          minimumSize: const Size(80, 44),  // Width 80, Height 44
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                        ),
                                      ),
                                    ),

                                  ],
                                ),
                              ],
                            ),
                          ),

                        ],
                      ),
                    );

                  },
                );

              },

            ),

          ),

        ],

      ),

    );

  }

}