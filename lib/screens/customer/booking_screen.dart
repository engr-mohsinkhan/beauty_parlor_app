import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../models/deal_model.dart';
import '../../models/service_model.dart';
import '../../models/appointment_model.dart';
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';
import '../../utils/constants.dart';
import '../../utils/date_time_helper.dart';

class BookingScreen extends StatefulWidget {
  final DealModel? preselectedDeal;
  final List<ServiceModel>? preselectedServices;

  const BookingScreen({super.key, this.preselectedDeal, this.preselectedServices});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final FirestoreService _firestore = FirestoreService();
  late List<BookedItem> _items;
  DateTime _selectedDate = DateTime.now();
  String? _selectedTime;
  List<String> _bookedSlots = [];
  bool _loadingSlots = false;
  bool _submitting = false;
  final _notesCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _items = [];
    if (widget.preselectedDeal != null) {
      _items.add(BookedItem(
        itemId: widget.preselectedDeal!.id,
        type: 'deal',
        name: widget.preselectedDeal!.name,
        price: widget.preselectedDeal!.dealPrice,
      ));
    }
    if (widget.preselectedServices != null) {
      for (final s in widget.preselectedServices!) {
        _items.add(BookedItem(itemId: s.id, type: 'service', name: s.name, price: s.price));
      }
    }
    _loadBookedSlots();
  }

  double get _total => _items.fold(0, (sum, i) => sum + i.price);

  Future<void> _loadBookedSlots() async {
    setState(() => _loadingSlots = true);
    final slots = await _firestore.getBookedSlots(_selectedDate);
    setState(() {
      _bookedSlots = slots;
      _loadingSlots = false;
      if (_selectedTime != null && _bookedSlots.contains(_selectedTime)) {
        _selectedTime = null;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      _loadBookedSlots();
    }
  }

  Future<void> _submit() async {
    if (_selectedTime == null) {
      Fluttertoast.showToast(msg: 'Please select a time slot');
      return;
    }
    final auth = context.read<AuthService>();
    final user = auth.appUser;
    if (user == null) return;

    setState(() => _submitting = true);
    final appt = AppointmentModel(
      id: '',
      customerId: user.uid,
      customerName: user.name,
      customerPhone: user.phone,
      items: _items,
      totalPrice: _total,
      appointmentDate: _selectedDate,
      appointmentTime: _selectedTime!,
      notes: _notesCtrl.text,
    );
    try {
      await _firestore.createAppointment(appt);
      if (!mounted) return;
      Fluttertoast.showToast(
        msg: 'Appointment requested! You will get a confirmation once approved.',
      );
      Navigator.popUntil(context, (r) => r.isFirst);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Failed to book: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final slots = DateTimeHelper.generateTimeSlots();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Confirm Booking'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Selected Items', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          ..._items.map((i) => Card(
                child: ListTile(
                  title: Text(i.name),
                  subtitle: Text(i.type == 'deal' ? 'Deal package' : 'Single service'),
                  trailing: Text('Rs. ${i.price.toStringAsFixed(0)}'),
                ),
              )),
          const Divider(height: 24),
          const Text('Select Date', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today),
            label: Text(DateTimeHelper.formatDate(_selectedDate)),
          ),
          const SizedBox(height: 20),
          const Text('Select Time', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          if (_loadingSlots)
            const Center(child: CircularProgressIndicator())
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: slots.map((slot) {
                final isBooked = _bookedSlots.contains(slot);
                final isSelected = _selectedTime == slot;
                return ChoiceChip(
                  label: Text(slot),
                  selected: isSelected,
                  onSelected: isBooked ? null : (_) => setState(() => _selectedTime = slot),
                  selectedColor: AppColors.primary,
                  disabledColor: Colors.grey.shade300,
                  labelStyle: TextStyle(
                    color: isBooked
                        ? Colors.grey
                        : (isSelected ? Colors.white : AppColors.textDark),
                    decoration: isBooked ? TextDecoration.lineThrough : null,
                  ),
                );
              }).toList(),
            ),
          const SizedBox(height: 20),
          TextField(
            controller: _notesCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Notes for the parlor (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Total: Rs. ${_total.toStringAsFixed(0)}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: (_items.isEmpty || _submitting) ? null : _submit,
              child: _submitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Request Appointment'),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your slot is not final until the parlor confirms it. '
            "You'll get an SMS on your registered number once confirmed.",
            style: TextStyle(color: AppColors.textLight, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
