import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../data/models/parking_space_model.dart';
import '../../../data/repositories/parking_repository.dart';

/// FR-4: Parking Search and Discovery. In production this would use
/// the device's actual GPS location (with runtime permission requested
/// just-in-time, never pre-emptively) — coordinates here are a
/// placeholder default.
class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});
  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  List<ParkingSpaceModel> _results = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _search();
  }

  Future<void> _search() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // TODO: replace with geolocator's current position after
      // requesting ACCESS_FINE_LOCATION at the point of use.
      final results = await parkingRepository.search(lat: 6.9271, lng: 79.8612);
      setState(() => _results = results);
    } catch (e) {
      setState(() => _error = 'Could not load nearby parking. Pull to refresh.');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find parking'),
        actions: [
          IconButton(icon: const Icon(Icons.person_outline), onPressed: () => context.push('/profile')),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _search,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!))
                : ListView.builder(
                    itemCount: _results.length,
                    itemBuilder: (context, i) {
                      final space = _results[i];
                      return ListTile(
                        leading: const Icon(Icons.local_parking, size: 32),
                        title: Text(space.title),
                        subtitle: Text('${space.address} · Rs.${space.pricePerHour.toStringAsFixed(0)}/hr'),
                        trailing: space.distanceMeters != null
                            ? Text('${(space.distanceMeters! / 1000).toStringAsFixed(1)} km')
                            : null,
                        onTap: () => context.push('/parking/${space.id}'),
                      );
                    },
                  ),
      ),
    );
  }
}
