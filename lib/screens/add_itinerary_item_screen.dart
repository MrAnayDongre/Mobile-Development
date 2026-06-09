import 'package:flutter/material.dart';
import '../services/trip_service.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';

class AddItineraryItemScreen extends StatefulWidget {
  final String tripId;
  final int maxDays;

  const AddItineraryItemScreen({
    super.key,
    required this.tripId,
    required this.maxDays,
  });

  @override
  State<AddItineraryItemScreen> createState() =>
      _AddItineraryItemScreenState();
}

class _AddItineraryItemScreenState extends State<AddItineraryItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _timeController = TextEditingController();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();
  final _tripService = TripService();

  int _selectedDay = 1;
  bool _isSaving = false;

  @override
  void dispose() {
    _timeController.dispose();
    _titleController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      final hour = picked.hourOfPeriod == 0 ? 12 : picked.hourOfPeriod;
      final period = picked.period == DayPeriod.am ? 'AM' : 'PM';
      _timeController.text =
          '${hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')} $period';
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await _tripService.addItineraryItem(
        tripId: widget.tripId,
        day: _selectedDay,
        time: _timeController.text.trim(),
        title: _titleController.text.trim(),
        location: _locationController.text.trim(),
        notes: _notesController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Itinerary item added')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add item: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Itinerary Item')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Day',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(widget.maxDays, (index) {
                  final day = index + 1;
                  final selected = _selectedDay == day;
                  return ChoiceChip(
                    label: Text('Day $day'),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedDay = day),
                    selectedColor: AppTheme.primary.withValues(alpha: 0.2),
                    labelStyle: TextStyle(
                      color: selected ? AppTheme.primary : AppTheme.textPrimary,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
              AppTextField(
                controller: _timeController,
                label: 'Time',
                hint: 'Tap to select time',
                readOnly: true,
                onTap: _pickTime,
              ),
              const SizedBox(height: 20),
              AppTextField(
                controller: _titleController,
                label: 'Activity title',
                hint: 'Visit Senso-ji Temple',
                validator: (v) => Validators.requiredField(v, 'Title'),
              ),
              const SizedBox(height: 20),
              AppTextField(
                controller: _locationController,
                label: 'Location',
                hint: 'Asakusa, Tokyo',
              ),
              const SizedBox(height: 20),
              AppTextField(
                controller: _notesController,
                label: 'Notes',
                hint: 'Optional details',
                maxLines: 3,
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Save Item',
                isLoading: _isSaving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
