import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../storage_service.dart';
import '../../models/service_model.dart';
import '../../utils/constants.dart';

class AddEditServiceScreen extends StatefulWidget {
  final ServiceModel? service;
  const AddEditServiceScreen({super.key, this.service});

  @override
  State<AddEditServiceScreen> createState() => _AddEditServiceScreenState();
}

class _AddEditServiceScreenState extends State<AddEditServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestore = FirestoreService();
  final _storage = StorageService();
  late TextEditingController _nameCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _durationCtrl;
  late TextEditingController _descCtrl;
  late String _category;
  bool _isActive = true;
  bool _saving = false;

  // Image state: _pickedImage is the newly chosen image's raw bytes
  // (not yet uploaded). Using bytes instead of File makes this work
  // on Flutter Web as well as Android/iOS.
  // _existingImageUrl is the image already stored in Firestore (edit mode).
  Uint8List? _pickedImage;
  String? _existingImageUrl;

  bool get _isEdit => widget.service != null;

  @override
  void initState() {
    super.initState();
    final s = widget.service;
    _nameCtrl = TextEditingController(text: s?.name ?? '');
    _priceCtrl = TextEditingController(text: s?.price.toStringAsFixed(0) ?? '');
    _durationCtrl = TextEditingController(text: s?.durationMinutes.toString() ?? '30');
    _descCtrl = TextEditingController(text: s?.description ?? '');
    _category = s?.category ?? AppConstants.serviceCategories.first;
    _isActive = s?.isActive ?? true;
    _existingImageUrl = s?.imageUrl;
  }

  Future<void> _pickImage() async {
    final bytes = await _storage.pickImage();
    if (bytes != null) {
      setState(() => _pickedImage = bytes);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      // Only upload if the admin actually picked a new photo. Otherwise
      // keep whatever URL was already there (or '' for a brand-new service).
      String imageUrl = _existingImageUrl ?? '';
      if (_pickedImage != null) {
        imageUrl = await _storage.uploadImage(_pickedImage!, 'services');
      }

      if (_isEdit) {
        await _firestore.updateService(widget.service!.id, {
          'name': _nameCtrl.text.trim(),
          'category': _category,
          'price': double.parse(_priceCtrl.text),
          'durationMinutes': int.parse(_durationCtrl.text),
          'description': _descCtrl.text.trim(),
          'isActive': _isActive,
          'imageUrl': imageUrl,
        });
      } else {
        await _firestore.addService(ServiceModel(
          id: '',
          name: _nameCtrl.text.trim(),
          category: _category,
          price: double.parse(_priceCtrl.text),
          durationMinutes: int.parse(_durationCtrl.text),
          description: _descCtrl.text.trim(),
          isActive: _isActive,
          imageUrl: imageUrl,
        ));
      }
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _imagePicker() {
    Widget preview;
    if (_pickedImage != null) {
      // Newly picked image, shown from memory (works on Web + mobile).
      preview = Image.memory(_pickedImage!, fit: BoxFit.cover);
    } else if ((_existingImageUrl ?? '').isNotEmpty) {
      preview = Image.network(
        _existingImageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Center(
          child: Icon(Icons.broken_image, color: AppColors.textLight, size: 40),
        ),
      );
    } else {
      preview = const Center(
        child: Icon(Icons.add_a_photo, color: AppColors.textLight, size: 40),
      );
    }

    return InkWell(
      onTap: _pickImage,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 160,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.textLight.withOpacity(0.4)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            preview,
            Positioned(
              right: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.edit, color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Service' : 'Add Service'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Photo', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _imagePicker(),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Service Name', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
              items: AppConstants.serviceCategories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Price (Rs.)', border: OutlineInputBorder()),
              validator: (v) => (v == null || double.tryParse(v) == null) ? 'Enter a valid price' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _durationCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Duration (minutes)', border: OutlineInputBorder()),
              validator: (v) => (v == null || int.tryParse(v) == null) ? 'Enter valid minutes' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description (optional)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text('Active (visible to customers)'),
              value: _isActive,
              activeColor: AppColors.primary,
              onChanged: (v) => setState(() => _isActive = v),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(_isEdit ? 'Save Changes' : 'Add Service'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}