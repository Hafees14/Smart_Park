import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../data/models/parking_space_model.dart';
import '../../../data/repositories/parking_repository.dart';
import '../../widgets/app_button.dart';

class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key});
  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  List<ParkingSpaceModel> _listings = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final listings = await parkingRepository.myListings();
    setState(() {
      _listings = listings;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My listings'),
        actions: [
          IconButton(icon: const Icon(Icons.payments_outlined), onPressed: () => context.push('/owner/earnings')),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  AppButton(label: '+ Add a parking space', onPressed: () => context.push('/owner/create-listing')),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _listings.length,
                      itemBuilder: (context, i) {
                        final l = _listings[i];
                        return Card(
                          child: ListTile(
                            title: Text(l.title),
                            subtitle: Text(l.address),
                            trailing: Text('Rs.${l.pricePerHour.toStringAsFixed(0)}/hr'),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
