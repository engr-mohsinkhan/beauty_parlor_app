import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../models/service_model.dart';
import '../../widgets/service_card.dart';
import '../../utils/constants.dart';
import 'add_edit_service_screen.dart';

class ManageServicesScreen extends StatelessWidget {
  const ManageServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();
    return Scaffold(
      body: StreamBuilder<List<ServiceModel>>(
        stream: firestore.streamServices(activeOnly: false),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final services = snapshot.data ?? [];
          if (services.isEmpty) {
            return const Center(child: Text('No services added yet. Tap + to add one.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
            itemCount: services.length,
            itemBuilder: (context, i) {
              final s = services[i];
              return ServiceCard(
                service: s,
                onEdit: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AddEditServiceScreen(service: s)),
                ),
                onDelete: () => firestore.deleteService(s.id),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditServiceScreen()),
        ),
      ),
    );
  }
}
