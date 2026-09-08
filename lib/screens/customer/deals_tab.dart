import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../models/deal_model.dart';
import '../../widgets/deal_card.dart';
import '../../utils/constants.dart';
import 'booking_screen.dart';

class DealsTab extends StatelessWidget {
  const DealsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Deals & Packages'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<DealModel>>(
        stream: firestore.streamDeals(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final deals = snapshot.data ?? [];
          if (deals.isEmpty) {
            return const Center(child: Text('No deals available right now.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: deals.length,
            itemBuilder: (context, i) {
              final deal = deals[i];
              return DealCard(
                deal: deal,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BookingScreen(preselectedDeal: deal),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
