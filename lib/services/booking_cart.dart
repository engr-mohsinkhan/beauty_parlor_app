import 'package:flutter/foundation.dart';
import '../models/appointment_model.dart';

/// Holds the items the customer has picked (single services and/or deals)
/// while they build up a booking, before it's submitted as an appointment.
class BookingCart extends ChangeNotifier {
  final List<BookedItem> _items = [];

  List<BookedItem> get items => List.unmodifiable(_items);

  double get total => _items.fold(0, (sum, item) => sum + item.price);

  bool contains(String itemId) => _items.any((i) => i.itemId == itemId);

  void toggle(BookedItem item) {
    if (contains(item.itemId)) {
      _items.removeWhere((i) => i.itemId == item.itemId);
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
