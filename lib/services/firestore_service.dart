import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/service_model.dart';
import '../models/deal_model.dart';
import '../models/appointment_model.dart';
import '../utils/constants.dart';

/// All reads/writes to Firestore go through this class so the UI layer
/// never talks to `cloud_firestore` directly.
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ---------------- SERVICES ----------------

  Stream<List<ServiceModel>> streamServices({bool activeOnly = true}) {
    Query q = _db.collection(AppConstants.servicesCollection);
    if (activeOnly) q = q.where('isActive', isEqualTo: true);
    return q.orderBy('name').snapshots().map(
          (snap) => snap.docs.map((d) => ServiceModel.fromSnapshot(d)).toList(),
        );
  }

  Future<void> addService(ServiceModel service) {
    return _db.collection(AppConstants.servicesCollection).add(service.toMap());
  }

  Future<void> updateService(String id, Map<String, dynamic> data) {
    return _db.collection(AppConstants.servicesCollection).doc(id).update(data);
  }

  Future<void> deleteService(String id) {
    return _db.collection(AppConstants.servicesCollection).doc(id).delete();
  }

  // ---------------- DEALS ----------------

  Stream<List<DealModel>> streamDeals({bool activeOnly = true}) {
    Query q = _db.collection(AppConstants.dealsCollection);
    if (activeOnly) q = q.where('isActive', isEqualTo: true);
    return q.orderBy('name').snapshots().map(
          (snap) => snap.docs.map((d) => DealModel.fromSnapshot(d)).toList(),
        );
  }

  Future<void> addDeal(DealModel deal) {
    return _db.collection(AppConstants.dealsCollection).add(deal.toMap());
  }

  Future<void> updateDeal(String id, Map<String, dynamic> data) {
    return _db.collection(AppConstants.dealsCollection).doc(id).update(data);
  }

  Future<void> deleteDeal(String id) {
    return _db.collection(AppConstants.dealsCollection).doc(id).delete();
  }

  // ---------------- APPOINTMENTS ----------------

  Future<String> createAppointment(AppointmentModel appt) async {
    final ref = await _db
        .collection(AppConstants.appointmentsCollection)
        .add(appt.toMap());
    return ref.id;
  }

  /// Appointments belonging to one customer, newest first.
  Stream<List<AppointmentModel>> streamCustomerAppointments(String customerId) {
    return _db
        .collection(AppConstants.appointmentsCollection)
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => AppointmentModel.fromSnapshot(d)).toList());
  }

  /// All appointments, optionally filtered by status, for the admin/staff view.
  Stream<List<AppointmentModel>> streamAllAppointments({String? status}) {
    Query q = _db.collection(AppConstants.appointmentsCollection);
    if (status != null) {
      q = q.where('status', isEqualTo: status);
    }
    return q.orderBy('appointmentDate').snapshots().map(
          (snap) => snap.docs.map((d) => AppointmentModel.fromSnapshot(d)).toList(),
        );
  }

  /// Already-booked time slots for a given date, used to stop double booking.
  Future<List<String>> getBookedSlots(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    final snap = await _db
        .collection(AppConstants.appointmentsCollection)
        .where('appointmentDate', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('appointmentDate', isLessThan: Timestamp.fromDate(end))
        .where('status', whereIn: [
      AppConstants.statusPending,
      AppConstants.statusConfirmed,
    ]).get();
    return snap.docs.map((d) => d['appointmentTime'] as String).toList();
  }

  /// Staff confirms an appointment -> this write is what the Cloud Function
  /// (see /functions/index.js) listens to in order to send the SMS.
  Future<void> confirmAppointment(String id) {
    return _db.collection(AppConstants.appointmentsCollection).doc(id).update({
      'status': AppConstants.statusConfirmed,
      'confirmedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> cancelAppointment(String id, {String? reason}) {
    return _db.collection(AppConstants.appointmentsCollection).doc(id).update({
      'status': AppConstants.statusCancelled,
      if (reason != null) 'notes': reason,
    });
  }

  Future<void> completeAppointment(String id) {
    return _db.collection(AppConstants.appointmentsCollection).doc(id).update({
      'status': AppConstants.statusCompleted,
    });
  }

  Future<void> rescheduleAppointment(
    String id,
    DateTime newDate,
    String newTime,
  ) {
    return _db.collection(AppConstants.appointmentsCollection).doc(id).update({
      'appointmentDate': Timestamp.fromDate(newDate),
      'appointmentTime': newTime,
    });
  }
}
