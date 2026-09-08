import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../models/appointment_model.dart';
import '../../widgets/appointment_card.dart';
import '../../utils/constants.dart';
import 'appointment_detail_screen.dart';

class AppointmentsManagementScreen extends StatefulWidget {
  const AppointmentsManagementScreen({super.key});

  @override
  State<AppointmentsManagementScreen> createState() =>
      _AppointmentsManagementScreenState();
}

class _AppointmentsManagementScreenState
    extends State<AppointmentsManagementScreen> with SingleTickerProviderStateMixin {
  final FirestoreService _firestore = FirestoreService();
  late TabController _tabController;

  final _statuses = [
    AppConstants.statusPending,
    AppConstants.statusConfirmed,
    AppConstants.statusCompleted,
    AppConstants.statusCancelled,
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _statuses.length, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textLight,
          indicatorColor: AppColors.primary,
          tabs: _statuses.map((s) => Tab(text: s.toUpperCase())).toList(),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: _statuses.map((status) {
              return StreamBuilder<List<AppointmentModel>>(
                stream: _firestore.streamAllAppointments(status: status),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final appts = snapshot.data ?? [];
                  if (appts.isEmpty) {
                    return Center(child: Text('No $status appointments.'));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: appts.length,
                    itemBuilder: (context, i) => AppointmentCard(
                      appointment: appts[i],
                      showCustomerInfo: true,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AppointmentDetailScreen(appointment: appts[i]),
                        ),
                      ),
                    ),
                  );
                },
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
