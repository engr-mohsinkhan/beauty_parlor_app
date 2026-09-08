import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../models/service_model.dart';
import '../../widgets/service_card.dart';
import '../../utils/constants.dart';
import 'booking_screen.dart';

class ServicesTab extends StatefulWidget {
  const ServicesTab({super.key});

  @override
  State<ServicesTab> createState() => _ServicesTabState();
}

class _ServicesTabState extends State<ServicesTab> {
  final FirestoreService _firestore = FirestoreService();
  final Set<String> _selectedIds = {};
  List<ServiceModel> _allServices = [];
  String _category = 'All';

  @override
  Widget build(BuildContext context) {
    final categories = ['All', ...AppConstants.serviceCategories];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Our Services'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              itemCount: categories.length,
              itemBuilder: (context, i) {
                final cat = categories[i];
                final selected = cat == _category;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(color: selected ? Colors.white : AppColors.textDark),
                    onSelected: (_) => setState(() => _category = cat),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ServiceModel>>(
              stream: _firestore.streamServices(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                _allServices = snapshot.data ?? [];
                final filtered = _category == 'All'
                    ? _allServices
                    : _allServices.where((s) => s.category == _category).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No services in this category.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80, top: 4),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final s = filtered[i];
                    return ServiceCard(
                      service: s,
                      selected: _selectedIds.contains(s.id),
                      onTap: () => setState(() {
                        if (_selectedIds.contains(s.id)) {
                          _selectedIds.remove(s.id);
                        } else {
                          _selectedIds.add(s.id);
                        }
                      }),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: _selectedIds.isEmpty
          ? null
          : FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.calendar_month),
        label: Text('Book ${_selectedIds.length} selected'),
        onPressed: () {
          final chosen =
          _allServices.where((s) => _selectedIds.contains(s.id)).toList();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BookingScreen(preselectedServices: chosen),
            ),
          ).then((_) => setState(() => _selectedIds.clear()));
        },
      ),
    );
  }
}