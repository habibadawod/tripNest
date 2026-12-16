// Lab 6 Task 2 - calibration
import 'package:shared_preferences/shared_preferences.dart';

// Lab 6 Task 2.1 - save / load 3 offsets
class CalibrationStore {
  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  static Future<void> save(List<double> offsets) async {
    await _prefs.setDouble('offset_x', offsets[0]);
    await _prefs.setDouble('offset_y', offsets[1]);
    await _prefs.setDouble('offset_z', offsets[2]);
  }

  static Future<List<double>> load() async {
    return [
      await _prefs.getDouble('offset_x') ?? 0,
      await _prefs.getDouble('offset_y') ?? 0,
      await _prefs.getDouble('offset_z') ?? 0,
    ];
  }
}
