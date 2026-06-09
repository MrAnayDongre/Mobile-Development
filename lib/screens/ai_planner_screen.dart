import 'package:flutter/material.dart';
import '../models/generated_itinerary.dart';
import '../services/auth_service.dart';
import '../services/groq_service.dart';
import '../services/trip_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/loading_view.dart';
import '../widgets/primary_button.dart';
import 'trip_detail_screen.dart';

class AiPlannerScreen extends StatefulWidget {
  const AiPlannerScreen({super.key});

  @override
  State<AiPlannerScreen> createState() => _AiPlannerScreenState();
}

class _AiPlannerScreenState extends State<AiPlannerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _destinationController = TextEditingController();
  final _budgetController = TextEditingController(text: 'Medium');
  final _notesController = TextEditingController();
  final _groqService = GroqService();
  final _tripService = TripService();

  DateTime? _startDate;
  DateTime? _endDate;
  String _travelStyle = 'balanced';
  final Set<String> _interests = {'food', 'culture'};

  GeneratedItinerary? _generated;
  bool _isGenerating = false;
  bool _isSaving = false;
  String? _errorMessage;

  static const _travelStyles = ['relaxed', 'balanced', 'packed'];
  static const _interestOptions = [
    'food',
    'culture',
    'museums',
    'nature',
    'nightlife',
    'shopping',
    'adventure',
  ];

  @override
  void dispose() {
    _destinationController.dispose();
    _budgetController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart
        ? (_startDate ?? DateTime.now())
        : (_endDate ??
            _startDate ??
            DateTime.now().add(const Duration(days: 2)));

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate != null && _endDate!.isBefore(picked)) {
            _endDate = picked.add(const Duration(days: 2));
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _generate() async {
    debugPrint('TripMuse/AI: Generate Itinerary tapped');

    if (!_groqService.isConfigured) {
      debugPrint('TripMuse/AI: Groq not configured');
      setState(() {
        _errorMessage = _groqService.setupMessage;
        _generated = null;
      });
      return;
    }

    debugPrint('TripMuse/AI: running form validation');
    if (!_formKey.currentState!.validate()) {
      debugPrint('TripMuse/AI: form validation failed');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please fix the highlighted fields before generating.'),
          ),
        );
      }
      return;
    }

    final dateError = Validators.tripDates(_startDate, _endDate);
    if (dateError != null) {
      debugPrint('TripMuse/AI: date validation failed: $dateError');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(dateError)),
        );
      }
      return;
    }

    if (_interests.isEmpty) {
      debugPrint('TripMuse/AI: no interests selected');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Select at least one interest')),
        );
      }
      return;
    }

    debugPrint('TripMuse/AI: validation passed, calling Groq');

    setState(() {
      _isGenerating = true;
      _errorMessage = null;
      _generated = null;
    });

    try {
      final result = await _groqService.generateItinerary(
        destination: _destinationController.text.trim(),
        startDate: _startDate!,
        endDate: _endDate!,
        budget: _budgetController.text.trim(),
        travelStyle: _travelStyle,
        interests: _interests.toList(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      debugPrint(
        'TripMuse/AI: Groq success title="${result.tripTitle}" days=${result.days.length}',
      );

      if (mounted) {
        setState(() => _generated = result);
      }
    } on GroqServiceException catch (e) {
      debugPrint('TripMuse/AI: GroqServiceException: ${e.message}');
      if (mounted) {
        setState(() => _errorMessage = e.message);
      }
    } catch (e, stack) {
      debugPrint('TripMuse/AI: unexpected error: $e');
      debugPrint('TripMuse/AI: stack: $stack');
      if (mounted) {
        setState(() {
          _errorMessage = 'Something went wrong. Please try again.';
        });
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _saveToTrip() async {
    if (_generated == null || _startDate == null || _endDate == null) return;

    setState(() => _isSaving = true);
    try {
      final tripId = await _tripService.createTripFromGeneratedItinerary(
        itinerary: _generated!,
        destination: _destinationController.text.trim(),
        startDate: _startDate!,
        endDate: _endDate!,
        budget: _budgetController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Trip saved successfully')),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => TripDetailScreen(tripId: tripId),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save trip: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Trip Planner'),
      ),
      body: _isGenerating
          ? const LoadingView(
              message: 'Crafting your personalized itinerary...',
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!_groqService.isConfigured)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: AppTheme.accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.accent.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, color: AppTheme.accent),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _groqService.setupMessage,
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppTextField(
                          controller: _destinationController,
                          label: 'Destination',
                          hint: 'Tokyo, Japan',
                          validator: (v) =>
                              Validators.requiredField(v, 'Destination'),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: _DatePickerTile(
                                label: 'Start',
                                date: _startDate,
                                onTap: () => _pickDate(isStart: true),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _DatePickerTile(
                                label: 'End',
                                date: _endDate,
                                onTap: () => _pickDate(isStart: false),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        AppTextField(
                          controller: _budgetController,
                          label: 'Budget',
                          hint: 'Low, Medium, High',
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Travel style',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: _travelStyles.map((style) {
                            final selected = _travelStyle == style;
                            return ChoiceChip(
                              label: Text(
                                style[0].toUpperCase() + style.substring(1),
                              ),
                              selected: selected,
                              onSelected: (_) =>
                                  setState(() => _travelStyle = style),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Interests',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _interestOptions.map((interest) {
                            final selected = _interests.contains(interest);
                            return FilterChip(
                              label: Text(
                                interest[0].toUpperCase() +
                                    interest.substring(1),
                              ),
                              selected: selected,
                              onSelected: (val) {
                                setState(() {
                                  if (val) {
                                    _interests.add(interest);
                                  } else {
                                    _interests.remove(interest);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        AppTextField(
                          controller: _notesController,
                          label: 'Additional notes (optional)',
                          hint: 'Must-see spots, dietary needs...',
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Generate Itinerary',
                    icon: Icons.auto_awesome,
                    isLoading: _isGenerating,
                    onPressed: _generate,
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.error.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: AppTheme.error),
                      ),
                    ),
                  ],
                  if (_generated != null) ...[
                    const SizedBox(height: 32),
                    _GeneratedItineraryView(itinerary: _generated!),
                    const SizedBox(height: 16),
                    PrimaryButton(
                      label: 'Save to Trip',
                      icon: Icons.save_outlined,
                      isLoading: _isSaving,
                      onPressed: _saveToTrip,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Signed in as ${authService.currentUser?.email ?? "user"}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  final String label;
  final DateTime? date;
  final VoidCallback onTap;

  const _DatePickerTile({
    required this.label,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Text(
              date != null
                  ? DateHelpers.formatDate(date!)
                  : 'Select date',
              style: TextStyle(
                color: date != null
                    ? AppTheme.textPrimary
                    : AppTheme.textSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GeneratedItineraryView extends StatelessWidget {
  final GeneratedItinerary itinerary;

  const _GeneratedItineraryView({required this.itinerary});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          itinerary.tripTitle,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          itinerary.summary,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        ...itinerary.days.map((day) {
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.cardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Day ${day.day}: ${day.theme}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                ...day.items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (item.time.isNotEmpty)
                          Container(
                            width: 72,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            child: Text(
                              item.time,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.accent,
                              ),
                            ),
                          ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (item.location.isNotEmpty)
                                Text(
                                  item.location,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              if (item.notes.isNotEmpty)
                                Text(
                                  item.notes,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        if (itinerary.packingTips.isNotEmpty) ...[
          const Text(
            'Packing Tips',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 8),
          ...itinerary.packingTips.map(
            (tip) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('• $tip'),
            ),
          ),
        ],
        if (itinerary.budgetTips.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text(
            'Budget Tips',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 8),
          ...itinerary.budgetTips.map(
            (tip) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('• $tip'),
            ),
          ),
        ],
      ],
    );
  }
}
