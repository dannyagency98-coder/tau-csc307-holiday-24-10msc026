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
    final saved = await _storage.load();
    _saved
      ..clear()
      ..addAll(saved);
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

  Future<void> restore(SavedConversion conversion, int index) async {
    if (contains(conversion)) return;
    _saved.insert(index.clamp(0, _saved.length), conversion);
    notifyListeners();
    await _storage.save(_saved);
  }
}
