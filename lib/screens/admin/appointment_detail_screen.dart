import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../models/appointment_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';
import '../../utils/date_time_helper.dart';

class AppointmentDetailScreen extends StatefulWidget {
  final AppointmentModel appointment;
  const AppointmentDetailScreen({super.key, required this.appointment});

  @override
  State<AppointmentDetailScreen> createState() => _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  final FirestoreService _firestore = FirestoreService();
  bool _loading = false;

  Future<void> _confirm() async {
    setState(() => _loading = true);
    try {
      // Writing status = 'confirmed' triggers the Cloud Function in
      // /functions/index.js which sends the confirmation SMS to
      // appointment.customerPhone.
      await _firestore.confirmAppointment(widget.appointment.id);
      if (!mounted) return;
      Fluttertoast.showToast(msg: 'Appointment confirmed. SMS will be sent to the customer.');
      Navigator.pop(context);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Failed: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _cancel() async {
    final reason = await showDialog<String>(
      context: context,
      builder: (context) {
        final ctrl = TextEditingController();
        return AlertDialog(
          title: const Text('Cancel Appointment'),
          content: TextField(
            controller: ctrl,
            decoration: const InputDecoration(hintText: 'Reason (optional)'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Back')),
            TextButton(
              onPressed: () => Navigator.pop(context, ctrl.text),
              child: const Text('Cancel Appointment'),
            ),
          ],
        );
      },
    );
    if (reason == null) return;
    setState(() => _loading = true);
    await _firestore.cancelAppointment(widget.appointment.id, reason: reason);
    if (!mounted) return;
    Fluttertoast.showToast(msg: 'Appointment cancelled.');
    Navigator.pop(context);
  }

  Future<void> _complete() async {
    setState(() => _loading = true);
    await _firestore.completeAppointment(widget.appointment.id);
    if (!mounted) return;
    Fluttertoast.showToast(msg: 'Marked as completed.');
    Navigator.pop(context);
  }

  Future<void> _reschedule() async {
    DateTime date = widget.appointment.appointmentDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked == null) return;

    final slots = DateTimeHelper.generateTimeSlots();
    final time = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => ListView(
        children: slots
            .map((s) => ListTile(title: Text(s), onTap: () => Navigator.pop(context, s)))
            .toList(),
      ),
    );
    if (time == null) return;

    setState(() => _loading = true);
    await _firestore.rescheduleAppointment(widget.appointment.id, picked, time);
    if (!mounted) return;
    Fluttertoast.showToast(msg: 'Appointment rescheduled.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final appt = widget.appointment;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Appointment Details'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _section('Customer', [
                  _row('Name', appt.customerName),
                  _row('Phone', appt.customerPhone),
                ]),
                _section('Schedule', [
                  _row('Date', DateTimeHelper.formatDate(appt.appointmentDate)),
                  _row('Time', appt.appointmentTime),
                  _row('Status', appt.status.toUpperCase()),
                ]),
                _section('Items', [
                  for (final item in appt.items)
                    _row(item.name, 'Rs. ${item.price.toStringAsFixed(0)}'),
                ]),
                _section('Total', [
                  _row('Amount', 'Rs. ${appt.totalPrice.toStringAsFixed(0)}'),
                ]),
                if (appt.notes.isNotEmpty) _section('Notes', [Text(appt.notes)]),
                const SizedBox(height: 24),
                if (appt.status == AppConstants.statusPending) ...[
                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.check),
                      label: const Text('Confirm Appointment'),
                      onPressed: _confirm,
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.edit_calendar),
                    label: const Text('Reschedule'),
                    onPressed: _reschedule,
                  ),
                ],
                if (appt.status == AppConstants.statusConfirmed) ...[
                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.done_all),
                      label: const Text('Mark Completed'),
                      onPressed: _complete,
                    ),
                  ),
                ],
                if (appt.status == AppConstants.statusPending ||
                    appt.status == AppConstants.statusConfirmed) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.cancelled),
                    icon: const Icon(Icons.close),
                    label: const Text('Cancel Appointment'),
                    onPressed: _cancel,
                  ),
                ],
              ],
            ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryDark)),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textLight)),
          Flexible(child: Text(value, textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}
