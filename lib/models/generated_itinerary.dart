class GeneratedItineraryDayItem {
  final String time;
  final String title;
  final String location;
  final String notes;

  const GeneratedItineraryDayItem({
    required this.time,
    required this.title,
    required this.location,
    required this.notes,
  });

  factory GeneratedItineraryDayItem.fromJson(Map<String, dynamic> json) {
    return GeneratedItineraryDayItem(
      time: json['time'] as String? ?? '',
      title: json['title'] as String? ?? '',
      location: json['location'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
    );
  }
}

class GeneratedItineraryDay {
  final int day;
  final String theme;
  final List<GeneratedItineraryDayItem> items;

  const GeneratedItineraryDay({
    required this.day,
    required this.theme,
    required this.items,
  });

  factory GeneratedItineraryDay.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = rawItems is List
        ? rawItems
            .whereType<Map<String, dynamic>>()
            .map(GeneratedItineraryDayItem.fromJson)
            .toList()
        : <GeneratedItineraryDayItem>[];

    return GeneratedItineraryDay(
      day: json['day'] as int? ?? 1,
      theme: json['theme'] as String? ?? '',
      items: items,
    );
  }
}

class GeneratedItinerary {
  final String tripTitle;
  final String summary;
  final List<GeneratedItineraryDay> days;
  final List<String> packingTips;
  final List<String> budgetTips;

  const GeneratedItinerary({
    required this.tripTitle,
    required this.summary,
    required this.days,
    required this.packingTips,
    required this.budgetTips,
  });

  factory GeneratedItinerary.fromJson(Map<String, dynamic> json) {
    final rawDays = json['days'];
    if (rawDays is! List) {
      throw const FormatException('Invalid itinerary: "days" must be a list.');
    }

    final days = rawDays
        .whereType<Map<String, dynamic>>()
        .map(GeneratedItineraryDay.fromJson)
        .toList();

    return GeneratedItinerary(
      tripTitle: json['tripTitle'] as String? ?? 'Untitled Trip',
      summary: json['summary'] as String? ?? '',
      days: days,
      packingTips: _parseStringList(json['packingTips']),
      budgetTips: _parseStringList(json['budgetTips']),
    );
  }

  static List<String> _parseStringList(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    return [];
  }
}
