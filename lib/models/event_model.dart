
import 'package:cloud_firestore/cloud_firestore.dart';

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

  // New fields for AI Recommendation System
  final List<String> tags;
  final String status;
  final DateTime? startAt;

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
    this.tags = const [],
    this.status = 'published',
    this.startAt,
  });

  factory EventModel.fromMap(String id, Map<String, dynamic> data) {
    final rawTags = data['tags'];
    final rawStartAt = data['startAt'];

    DateTime? parsedStartAt;

    if (rawStartAt is Timestamp) {
      parsedStartAt = rawStartAt.toDate();
    } else if (rawStartAt is DateTime) {
      parsedStartAt = rawStartAt;
    }

    return EventModel(
      id: id,
      title: data['title'] ?? 'No Title',
      date: data['date'] ?? 'No Date',
      imageUrl: data['imageUrl'] ??
          'https://picsum.photos/200/150',
      venue: data['venue'] ?? 'No Venue',
      description: data['description'] ?? '',
      capacity: data['capacity'] is int
          ? data['capacity']
          : 200,
      fee: data['fee'] is String
          ? data['fee']
          : 'FREE',
      category: data['category'] is String
          ? data['category']
          : null,

      // New fields with backward compatibility
      tags: rawTags is List
          ? rawTags.whereType<String>().toList()
          : [],

      status: data['status'] == 'draft'
          ? 'draft'
          : 'published',

      startAt: parsedStartAt,
    );
  }
}
