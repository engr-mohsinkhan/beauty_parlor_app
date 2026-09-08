import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../models/deal_model.dart';
import '../../widgets/deal_card.dart';
import '../../utils/constants.dart';
import 'add_edit_deal_screen.dart';

class ManageDealsScreen extends StatelessWidget {
  const ManageDealsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();
    return Scaffold(
      body: StreamBuilder<List<DealModel>>(
        stream: firestore.streamDeals(activeOnly: false),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final deals = snapshot.data ?? [];
          if (deals.isEmpty) {
            return const Center(child: Text('No deals added yet. Tap + to add one.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: deals.length,
            itemBuilder: (context, i) {
              final d = deals[i];
              return DealCard(
                deal: d,
                onEdit: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AddEditDealScreen(deal: d)),
                ),
                onDelete: () => firestore.deleteDeal(d.id),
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
          MaterialPageRoute(builder: (_) => const AddEditDealScreen()),
        ),
      ),
    );
  }
}
