import 'package:flutter/material.dart';
import '../models/service_model.dart';
import '../utils/constants.dart';

class ServiceCard extends StatelessWidget {
  final ServiceModel service;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ServiceCard({
    super.key,
    required this.service,
    this.selected = false,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: selected
            ? const BorderSide(color: AppColors.primary, width: 2)
            : BorderSide.none,
      ),
      elevation: 2,
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        onTap: onTap,
        leading:CircleAvatar(
        radius: 26,
        backgroundColor: AppColors.primary.withOpacity(0.1),
        backgroundImage: service.imageUrl.isNotEmpty
            ? NetworkImage(service.imageUrl)
            : null,
        child: service.imageUrl.isEmpty
            ? const Icon(Icons.spa, color: AppColors.primary)
            : null,
      ),
        title: Text(
          service.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${service.category} • ${service.durationMinutes} min',
          style: const TextStyle(color: AppColors.textLight),
        ),
        trailing: onEdit != null
            ? PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'edit') onEdit!();
                  if (v == 'delete') onDelete!();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Rs. ${service.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  if (onTap != null)
                    Icon(
                      selected ? Icons.check_circle : Icons.add_circle_outline,
                      color: selected ? AppColors.primary : AppColors.textLight,
                    ),
                ],
              ),
      ),
    );
  }
}
