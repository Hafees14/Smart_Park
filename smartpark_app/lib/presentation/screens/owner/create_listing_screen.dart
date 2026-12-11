import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/validators.dart';
import '../../../data/repositories/parking_repository.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_textfield.dart';

/// FR-3: Parking Space Creation. Image upload is stubbed here — in
/// production, images should be uploaded directly to object storage
/// (S3/GCS) via a short-lived, server-issued pre-signed URL, never
/// proxied through the API with broad credentials embedded client-side.
class CreateListingScreen extends StatefulWidget {
  const CreateListingScreen({super.key});
  @override
  State<CreateListingScreen> createState() => _CreateListingScreenState();
}

class _CreateListingScreenState extends State<CreateListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  bool _loading = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      // TODO: replace lat/lng with values from a map picker / geocoding.
      await parkingRepository.create(
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        latitude: 6.9271,
        longitude: 79.8612,
        pricePerHour: double.parse(_priceCtrl.text.trim()),
      );
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New parking space')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              AppTextField(label: 'Title', controller: _titleCtrl, validator: (v) => Validators.required(v, fieldName: 'Title')),
              const SizedBox(height: 16),
              AppTextField(label: 'Description', controller: _descCtrl),
              const SizedBox(height: 16),
              AppTextField(label: 'Address', controller: _addressCtrl, validator: (v) => Validators.required(v, fieldName: 'Address')),
              const SizedBox(height: 16),
              AppTextField(label: 'Price per hour (Rs.)', controller: _priceCtrl, keyboardType: TextInputType.number),
              const SizedBox(height: 24),
              AppButton(label: 'Create listing', isLoading: _loading, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
