import 'package:flutter/material.dart';
import '../models/appointment_model.dart';
import '../utils/constants.dart';
import '../utils/date_time_helper.dart';

class AppointmentCard extends StatelessWidget {
  final AppointmentModel appointment;
  final VoidCallback? onTap;
  final bool showCustomerInfo;

  const AppointmentCard({
    super.key,
    required this.appointment,
    this.onTap,
    this.showCustomerInfo = false,
  });

  Color _statusColor() {
    switch (appointment.status) {
      case AppConstants.statusConfirmed:
        return AppColors.success;
      case AppConstants.statusCancelled:
        return AppColors.cancelled;
      case AppConstants.statusCompleted:
        return AppColors.textLight;
      default:
        return AppColors.pending;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor();
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (showCustomerInfo)
                    Expanded(
                      child: Text(
                        appointment.customerName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      appointment.status.toUpperCase(),
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: AppColors.textLight),
                  const SizedBox(width: 6),
                  Text(DateTimeHelper.formatDate(appointment.appointmentDate)),
                  const SizedBox(width: 16),
                  const Icon(Icons.access_time, size: 16, color: AppColors.textLight),
                  const SizedBox(width: 6),
                  Text(appointment.appointmentTime),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                appointment.items.map((e) => e.name).join(', '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textLight),
              ),
              if (showCustomerInfo) ...[
                const SizedBox(height: 4),
                Text(
                  appointment.customerPhone,
                  style: const TextStyle(color: AppColors.textLight, fontSize: 13),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                'Total: Rs. ${appointment.totalPrice.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
