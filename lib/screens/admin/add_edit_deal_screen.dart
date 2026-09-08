import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../storage_service.dart';
import '../../models/deal_model.dart';
import '../../models/service_model.dart';
import '../../utils/constants.dart';

class AddEditDealScreen extends StatefulWidget {
  final DealModel? deal;
  const AddEditDealScreen({super.key, this.deal});

  @override
  State<AddEditDealScreen> createState() => _AddEditDealScreenState();
}

class _AddEditDealScreenState extends State<AddEditDealScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestore = FirestoreService();
  final _storage = StorageService();
  late TextEditingController _nameCtrl;
  late TextEditingController _dealPriceCtrl;
  late TextEditingController _descCtrl;
  final Set<String> _selectedServiceIds = {};
  bool _isActive = true;
  bool _saving = false;

  // Using raw bytes (Uint8List) instead of File so image preview works
  // correctly on Flutter Web as well as Android/iOS.
  Uint8List? _pickedImage;
  String? _existingImageUrl;

  bool get _isEdit => widget.deal != null;

  @override
  void initState() {
    super.initState();
    final d = widget.deal;
    _nameCtrl = TextEditingController(text: d?.name ?? '');
    _dealPriceCtrl = TextEditingController(text: d?.dealPrice.toStringAsFixed(0) ?? '');
    _descCtrl = TextEditingController(text: d?.description ?? '');
    _isActive = d?.isActive ?? true;
    _existingImageUrl = d?.imageUrl;
    if (d != null) _selectedServiceIds.addAll(d.serviceIds);
  }

  Future<void> _pickImage() async {
    final bytes = await _storage.pickImage();
    if (bytes != null) {
      setState(() => _pickedImage = bytes);
    }
  }

  Future<void> _save(List<ServiceModel> allServices) async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedServiceIds.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Select at least one service')));
      return;
    }
    setState(() => _saving = true);
    final chosen = allServices.where((s) => _selectedServiceIds.contains(s.id)).toList();
    final originalPrice = chosen.fold<double>(0, (sum, s) => sum + s.price);
    final serviceNames = chosen.map((s) => s.name).toList();

    try {
      String imageUrl = _existingImageUrl ?? '';
      if (_pickedImage != null) {
        imageUrl = await _storage.uploadImage(_pickedImage!, 'deals');
      }

      if (_isEdit) {
        await _firestore.updateDeal(widget.deal!.id, {
          'name': _nameCtrl.text.trim(),
          'serviceIds': _selectedServiceIds.toList(),
          'serviceNames': serviceNames,
          'originalPrice': originalPrice,
          'dealPrice': double.parse(_dealPriceCtrl.text),
          'description': _descCtrl.text.trim(),
          'isActive': _isActive,
          'imageUrl': imageUrl,
        });
      } else {
        await _firestore.addDeal(DealModel(
          id: '',
          name: _nameCtrl.text.trim(),
          serviceIds: _selectedServiceIds.toList(),
          serviceNames: serviceNames,
          originalPrice: originalPrice,
          dealPrice: double.parse(_dealPriceCtrl.text),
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
        title: Text(_isEdit ? 'Edit Deal' : 'Add Deal'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<ServiceModel>>(
        stream: _firestore.streamServices(activeOnly: false),
        builder: (context, snapshot) {
          final allServices = snapshot.data ?? [];
          return Form(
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
                  decoration: const InputDecoration(labelText: 'Deal Name', border: OutlineInputBorder()),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                const Text('Included Services', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (allServices.isEmpty)
                  const Text('Add services first before creating a deal.',
                      style: TextStyle(color: AppColors.textLight))
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: allServices.map((s) {
                      final selected = _selectedServiceIds.contains(s.id);
                      return FilterChip(
                        label: Text('${s.name} (Rs.${s.price.toStringAsFixed(0)})'),
                        selected: selected,
                        selectedColor: AppColors.primary.withOpacity(0.2),
                        onSelected: (_) => setState(() {
                          if (selected) {
                            _selectedServiceIds.remove(s.id);
                          } else {
                            _selectedServiceIds.add(s.id);
                          }
                        }),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _dealPriceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Deal Price (Rs.)',
                    helperText: 'The discounted price for the whole package',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || double.tryParse(v) == null) ? 'Enter a valid price' : null,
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
                    onPressed: _saving ? null : () => _save(allServices),
                    child: _saving
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(_isEdit ? 'Save Changes' : 'Add Deal'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}