import 'package:cloud_firestore/cloud_firestore.dart';

enum TripSource { manual, ai }

class Trip {
  final String id;
  final String title;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final String budget;
  final String notes;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final TripSource source;

  const Trip({
    required this.id,
    required this.title,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.notes,
    this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
    this.source = TripSource.manual,
  });

  factory Trip.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Trip(
      id: doc.id,
      title: data['title'] as String? ?? '',
      destination: data['destination'] as String? ?? '',
      startDate: _parseDate(data['startDate']),
      endDate: _parseDate(data['endDate']),
      budget: data['budget'] as String? ?? '',
      notes: data['notes'] as String? ?? '',
      imageUrl: data['imageUrl'] as String?,
      createdAt: _parseDate(data['createdAt']),
      updatedAt: _parseDate(data['updatedAt']),
      source: (data['source'] as String?) == 'ai'
          ? TripSource.ai
          : TripSource.manual,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'destination': destination,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'budget': budget,
      'notes': notes,
      'imageUrl': imageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'source': source == TripSource.ai ? 'ai' : 'manual',
    };
  }

  Trip copyWith({
    String? title,
    String? destination,
    DateTime? startDate,
    DateTime? endDate,
    String? budget,
    String? notes,
    String? imageUrl,
    DateTime? updatedAt,
    TripSource? source,
  }) {
    return Trip(
      id: id,
      title: title ?? this.title,
      destination: destination ?? this.destination,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      budget: budget ?? this.budget,
      notes: notes ?? this.notes,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      source: source ?? this.source,
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.now();
  }
}
