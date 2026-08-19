class EventModel {
  final String id;
  final String title;
  final String date;
  final String imageUrl;
  final String venue;
  final String description;
  final int? capacity;
  final String? fee;
  final String? category;

  EventModel({
    required this.id,
    required this.title,
    required this.date,
    required this.imageUrl,
    required this.venue,
    required this.description,
    this.capacity,
    this.fee,
    this.category,
  });

  factory EventModel.fromMap(String id, Map<String, dynamic> data) {
    return EventModel(
      id: id,
      title: data['title'] ?? 'No Title',
      date: data['date'] ?? 'No Date',
      imageUrl: data['imageUrl'] ?? 'https://picsum.photos/200/150',
      venue: data['venue'] ?? 'No Venue',
      description: data['description'] ?? '',
      capacity: data['capacity'] is int ? data['capacity'] : 200,
      fee: data['fee'] is String ? data['fee'] : 'FREE',
      category: data['category'] is String ? data['category'] : null,
    );
  }
}