import 'package:flutter/material.dart';

/// FR-13 / FR-14: Owner earnings + withdrawal requests.
class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Earnings')),
      body: const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Today', style: TextStyle(color: Colors.grey)),
            Text('Rs. 0.00', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            Text('This connects to GET /owners/earnings on the backend — wire up real data once the API is live.'),
          ],
        ),
      ),
    );
  }
}
