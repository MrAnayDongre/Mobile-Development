import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/itinerary_item.dart';
import '../models/trip.dart';
import '../services/trip_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../widgets/empty_state.dart';
import '../widgets/itinerary_card.dart';
import '../widgets/loading_view.dart';
import 'add_itinerary_item_screen.dart';

class TripDetailScreen extends StatelessWidget {
  final String tripId;

  const TripDetailScreen({super.key, required this.tripId});

  @override
  Widget build(BuildContext context) {
    final tripService = TripService();

    return StreamBuilder<List<Trip>>(
      stream: tripService.getTripsStream(),
      builder: (context, tripSnapshot) {
        if (tripSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: LoadingView(message: 'Loading trip...'),
          );
        }

        final trips = tripSnapshot.data ?? [];
        final trip = trips.where((t) => t.id == tripId).firstOrNull;

        if (trip == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(
              icon: Icons.error_outline,
              title: 'Trip not found',
              message: 'This trip may have been deleted.',
            ),
          );
        }

        return _TripDetailBody(trip: trip, tripService: tripService);
      },
    );
  }
}

class _TripDetailBody extends StatelessWidget {
  final Trip trip;
  final TripService tripService;

  const _TripDetailBody({
    required this.trip,
    required this.tripService,
  });

  Future<void> _confirmDeleteTrip(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete trip?'),
        content: Text('Delete "${trip.title}" and all itinerary items?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppTheme.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await tripService.deleteTrip(trip.id);
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Trip deleted')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDeleteTrip(context),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                trip.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  shadows: [Shadow(blurRadius: 8, color: Colors.black45)],
                ),
              ),
              background: _buildCover(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: AppTheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          trip.destination,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 16,
                        color: AppTheme.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        DateHelpers.formatDateRange(
                          trip.startDate,
                          trip.endDate,
                        ),
                        style: const TextStyle(color: AppTheme.textSecondary),
                      ),
                      const SizedBox(width: 16),
                      if (trip.budget.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            trip.budget,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (trip.notes.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      trip.notes,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Itinerary',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          final totalDays = DateHelpers.tripDurationDays(
                            trip.startDate,
                            trip.endDate,
                          );
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddItineraryItemScreen(
                                tripId: trip.id,
                                maxDays: totalDays,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add item'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          StreamBuilder<List<ItineraryItem>>(
            stream: tripService.getItineraryStream(trip.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverFillRemaining(
                  child: LoadingView(message: 'Loading itinerary...'),
                );
              }

              final items = snapshot.data ?? [];
              if (items.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.event_note_outlined,
                    title: 'No itinerary yet',
                    message: 'Add activities to plan your days.',
                    actionLabel: 'Add Item',
                    onAction: () {
                      final totalDays = DateHelpers.tripDurationDays(
                        trip.startDate,
                        trip.endDate,
                      );
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddItineraryItemScreen(
                            tripId: trip.id,
                            maxDays: totalDays,
                          ),
                        ),
                      );
                    },
                  ),
                );
              }

              final grouped = <int, List<ItineraryItem>>{};
              for (final item in items) {
                grouped.putIfAbsent(item.day, () => []).add(item);
              }
              final sortedDays = grouped.keys.toList()..sort();

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final day = sortedDays[index];
                      final dayItems = grouped[day]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8, top: 8),
                            child: Text(
                              'Day $day',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primary,
                              ),
                            ),
                          ),
                          ...dayItems.map(
                            (item) => ItineraryCard(
                              item: item,
                              onToggleStatus: () async {
                                final newStatus =
                                    item.status == ItineraryStatus.completed
                                        ? ItineraryStatus.planned
                                        : ItineraryStatus.completed;
                                await tripService.updateItineraryStatus(
                                  tripId: trip.id,
                                  item: item,
                                  status: newStatus,
                                );
                              },
                              onDelete: () async {
                                await tripService.deleteItineraryItem(
                                  tripId: trip.id,
                                  itemId: item.id,
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Item removed'),
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                        ],
                      );
                    },
                    childCount: sortedDays.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final totalDays = DateHelpers.tripDurationDays(
            trip.startDate,
            trip.endDate,
          );
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddItineraryItemScreen(
                tripId: trip.id,
                maxDays: totalDays,
              ),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
    );
  }

  Widget _buildCover() {
    if (trip.imageUrl != null && trip.imageUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: trip.imageUrl!,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.placeholderGradient,
          ),
        ),
        errorWidget: (_, __, ___) => _placeholderCover(),
      );
    }
    return _placeholderCover();
  }

  Widget _placeholderCover() {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppTheme.placeholderGradient,
      ),
      child: Center(
        child: Icon(
          Icons.explore_outlined,
          size: 64,
          color: Colors.white.withValues(alpha: 0.4),
        ),
      ),
    );
  }
}
