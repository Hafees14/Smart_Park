import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../data/models/parking_space_model.dart';
import '../../../data/repositories/parking_repository.dart';
import '../../widgets/app_button.dart';

class ParkingDetailScreen extends StatefulWidget {
  const ParkingDetailScreen({super.key, required this.id});
  final String id;

  @override
  State<ParkingDetailScreen> createState() => _ParkingDetailScreenState();
}

class _ParkingDetailScreenState extends State<ParkingDetailScreen> {
  ParkingSpaceModel? _space;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final space = await parkingRepository.getById(widget.id);
    setState(() {
      _space = space;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final space = _space!;
    return Scaffold(
      appBar: AppBar(title: Text(space.title)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(space.address, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            Text(space.description),
            const SizedBox(height: 16),
            Text('Rs.${space.pricePerHour.toStringAsFixed(0)} / hour',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const Spacer(),
            AppButton(label: 'Book this spot', onPressed: () => context.push('/booking/${space.id}')),
          ],
        ),
      ),
    );
  }
}
