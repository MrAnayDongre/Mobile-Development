import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../models/generated_itinerary.dart';
import '../models/itinerary_item.dart';
import '../models/trip.dart';

class TripService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _uuid = const Uuid();

  String? get userId => _auth.currentUser?.uid;

  String? get _userId => userId;

  CollectionReference<Map<String, dynamic>>? get _tripsRef {
    final uid = _userId;
    if (uid == null) return null;
    return _firestore.collection('users').doc(uid).collection('trips');
  }

  Stream<List<Trip>> getTripsStream() {
    final ref = _tripsRef;
    if (ref == null) return Stream.value([]);

    return ref.orderBy('startDate', descending: false).snapshots().map(
          (snapshot) =>
              snapshot.docs.map((doc) => Trip.fromFirestore(doc)).toList(),
        );
  }

  Future<String> createTrip({
    required String title,
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
    required String budget,
    required String notes,
    String? imageUrl,
    TripSource source = TripSource.manual,
  }) async {
    final ref = _tripsRef;
    if (ref == null) throw Exception('Not authenticated');

    final now = DateTime.now();
    final tripId = _uuid.v4();
    final trip = Trip(
      id: tripId,
      title: title,
      destination: destination,
      startDate: startDate,
      endDate: endDate,
      budget: budget,
      notes: notes,
      imageUrl: imageUrl,
      createdAt: now,
      updatedAt: now,
      source: source,
    );

    await ref.doc(tripId).set(trip.toFirestore());
    return tripId;
  }

  Future<void> updateTrip(Trip trip) async {
    final ref = _tripsRef;
    if (ref == null) throw Exception('Not authenticated');
    await ref.doc(trip.id).update(trip.toFirestore());
  }

  Future<void> deleteTrip(String tripId) async {
    final ref = _tripsRef;
    if (ref == null) throw Exception('Not authenticated');

    final itineraryRef = ref.doc(tripId).collection('itinerary');
    final items = await itineraryRef.get();
    final batch = _firestore.batch();
    for (final doc in items.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(ref.doc(tripId));
    await batch.commit();
  }

  Stream<List<ItineraryItem>> getItineraryStream(String tripId) {
    final ref = _tripsRef;
    if (ref == null) return Stream.value([]);

    return ref
        .doc(tripId)
        .collection('itinerary')
        .orderBy('day')
        .snapshots()
        .map(
          (snapshot) {
            final items = snapshot.docs
                .map((doc) => ItineraryItem.fromFirestore(doc))
                .toList();
            items.sort((a, b) {
              final dayCompare = a.day.compareTo(b.day);
              if (dayCompare != 0) return dayCompare;
              return a.time.compareTo(b.time);
            });
            return items;
          },
        );
  }

  Future<void> addItineraryItem({
    required String tripId,
    required int day,
    required String time,
    required String title,
    required String location,
    required String notes,
    ItineraryStatus status = ItineraryStatus.planned,
  }) async {
    final ref = _tripsRef;
    if (ref == null) throw Exception('Not authenticated');

    final now = DateTime.now();
    final itemId = _uuid.v4();
    final item = ItineraryItem(
      id: itemId,
      day: day,
      time: time,
      title: title,
      location: location,
      notes: notes,
      status: status,
      createdAt: now,
      updatedAt: now,
    );

    await ref.doc(tripId).collection('itinerary').doc(itemId).set(
          item.toFirestore(),
        );

    await ref.doc(tripId).update({
      'updatedAt': Timestamp.fromDate(now),
    });
  }

  Future<void> updateItineraryStatus({
    required String tripId,
    required ItineraryItem item,
    required ItineraryStatus status,
  }) async {
    final ref = _tripsRef;
    if (ref == null) throw Exception('Not authenticated');

    final updated = item.copyWith(
      status: status,
      updatedAt: DateTime.now(),
    );

    await ref.doc(tripId).collection('itinerary').doc(item.id).update(
          updated.toFirestore(),
        );
  }

  Future<void> deleteItineraryItem({
    required String tripId,
    required String itemId,
  }) async {
    final ref = _tripsRef;
    if (ref == null) throw Exception('Not authenticated');
    await ref.doc(tripId).collection('itinerary').doc(itemId).delete();
  }

  Future<String> createTripFromGeneratedItinerary({
    required GeneratedItinerary itinerary,
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
    required String budget,
    String? notes,
  }) async {
    final ref = _tripsRef;
    if (ref == null) throw Exception('Not authenticated');

    final now = DateTime.now();
    final tripId = _uuid.v4();

    final summaryNotes = StringBuffer(itinerary.summary);
    if (itinerary.packingTips.isNotEmpty) {
      summaryNotes.writeln('\n\nPacking tips:');
      for (final tip in itinerary.packingTips) {
        summaryNotes.writeln('• $tip');
      }
    }
    if (itinerary.budgetTips.isNotEmpty) {
      summaryNotes.writeln('\nBudget tips:');
      for (final tip in itinerary.budgetTips) {
        summaryNotes.writeln('• $tip');
      }
    }
    if (notes != null && notes.isNotEmpty) {
      summaryNotes.writeln('\n\nNotes: $notes');
    }

    final trip = Trip(
      id: tripId,
      title: itinerary.tripTitle,
      destination: destination,
      startDate: startDate,
      endDate: endDate,
      budget: budget,
      notes: summaryNotes.toString(),
      createdAt: now,
      updatedAt: now,
      source: TripSource.ai,
    );

    final batch = _firestore.batch();
    batch.set(ref.doc(tripId), trip.toFirestore());

    for (final day in itinerary.days) {
      for (final dayItem in day.items) {
        final itemId = _uuid.v4();
        final item = ItineraryItem(
          id: itemId,
          day: day.day,
          time: dayItem.time,
          title: dayItem.title,
          location: dayItem.location,
          notes: dayItem.notes.isNotEmpty
              ? dayItem.notes
              : 'Theme: ${day.theme}',
          status: ItineraryStatus.planned,
          createdAt: now,
          updatedAt: now,
        );
        batch.set(
          ref.doc(tripId).collection('itinerary').doc(itemId),
          item.toFirestore(),
        );
      }
    }

    await batch.commit();
    return tripId;
  }
}
