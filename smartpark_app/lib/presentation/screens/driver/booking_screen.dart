import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../data/models/booking_model.dart';
import '../../../data/repositories/booking_repository.dart';
import '../../widgets/app_button.dart';

/// FR-5 / FR-7: create a booking, with a visible buffer-period notice.
/// The actual overlap + buffer validation is enforced server-side; this
/// screen just collects intent and surfaces the server's decision
/// (including 409 BookingConflict if the slot got taken in the
/// meantime).
class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.parkingId});
  final String parkingId;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime _start = DateTime.now().add(const Duration(minutes: 30));
  DateTime _end = DateTime.now().add(const Duration(hours: 2, minutes: 30));
  bool _loading = false;
  String? _error;

  Future<void> _pickTime({required bool isStart}) async {
    final date = await showDatePicker(
      context: context,
      initialDate: isStart ? _start : _end,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(isStart ? _start : _end),
    );
    if (time == null) return;
    final picked = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    setState(() => isStart ? _start = picked : _end = picked);
  }

  Future<void> _confirm() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final booking = await bookingRepository.create(
        BookingModel(
          id: '',
          driverId: '',
          parkingId: widget.parkingId,
          startTime: _start,
          endTime: _end,
          status: BookingStatus.pending,
        ),
      );
      if (mounted) context.push('/payment/${booking.id}');
    } on AppException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bufferEnd = _end.add(const Duration(hours: 1));
    return Scaffold(
      appBar: AppBar(title: const Text('Choose booking time')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              title: const Text('Start time'),
              subtitle: Text(_start.toString()),
              trailing: const Icon(Icons.edit_calendar),
              onTap: () => _pickTime(isStart: true),
            ),
            ListTile(
              title: const Text('End time'),
              subtitle: Text(_end.toString()),
              trailing: const Icon(Icons.edit_calendar),
              onTap: () => _pickTime(isStart: false),
            ),
            const SizedBox(height: 8),
            Card(
              color: Colors.amber.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'A 1-hour buffer applies after your booking ends (until ${bufferEnd.hour}:${bufferEnd.minute.toString().padLeft(2, '0')}). '
                  'Up to 30 minutes of that buffer can be used at double rate if you need a bit more time.',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const Spacer(),
            AppButton(label: 'Continue to payment', isLoading: _loading, onPressed: _confirm),
          ],
        ),
      ),
    );
  }
}
