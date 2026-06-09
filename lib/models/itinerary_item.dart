import 'package:cloud_firestore/cloud_firestore.dart';

enum ItineraryStatus { planned, completed }

class ItineraryItem {
  final String id;
  final int day;
  final String time;
  final String title;
  final String location;
  final String notes;
  final ItineraryStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ItineraryItem({
    required this.id,
    required this.day,
    required this.time,
    required this.title,
    required this.location,
    required this.notes,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ItineraryItem.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return ItineraryItem(
      id: doc.id,
      day: data['day'] as int? ?? 1,
      time: data['time'] as String? ?? '',
      title: data['title'] as String? ?? '',
      location: data['location'] as String? ?? '',
      notes: data['notes'] as String? ?? '',
      status: (data['status'] as String?) == 'completed'
          ? ItineraryStatus.completed
          : ItineraryStatus.planned,
      createdAt: _parseDate(data['createdAt']),
      updatedAt: _parseDate(data['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'day': day,
      'time': time,
      'title': title,
      'location': location,
      'notes': notes,
      'status': status == ItineraryStatus.completed ? 'completed' : 'planned',
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  ItineraryItem copyWith({
    int? day,
    String? time,
    String? title,
    String? location,
    String? notes,
    ItineraryStatus? status,
    DateTime? updatedAt,
  }) {
    return ItineraryItem(
      id: id,
      day: day ?? this.day,
      time: time ?? this.time,
      title: title ?? this.title,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.now();
  }
}
