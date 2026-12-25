import 'package:flutter/foundation.dart';

import '../models/saved_conversion.dart';
import '../services/conversion_storage.dart';

class ConversionStore extends ChangeNotifier {
  ConversionStore(this._storage);

  final ConversionStorage _storage;
  final List<SavedConversion> _saved = [];

  List<SavedConversion> get saved => List.unmodifiable(_saved);

  bool contains(SavedConversion conversion) => _saved.any(conversion.matches);

  Future<void> load() async {
    _saved.addAll(await _storage.load());
    notifyListeners();
  }

  Future<void> toggle(SavedConversion conversion) async {
    if (contains(conversion)) {
      _saved.removeWhere(conversion.matches);
    } else {
      _saved.insert(0, conversion);
    }
    notifyListeners();
    await _storage.save(_saved);
  }
}
