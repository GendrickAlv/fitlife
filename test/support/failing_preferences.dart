import 'package:shared_preferences/shared_preferences.dart';
// The platform interface is pinned transitively by shared_preferences.
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

/// Falla debajo de SharedPreferences, conservando su comportamiento de caché.
class FailingPreferences extends InMemorySharedPreferencesStore {
  FailingPreferences.install(Map<String, Object> initialValues)
    : super.withData({
        for (final entry in initialValues.entries)
          'flutter.${entry.key}': entry.value,
      }) {
    final previous = SharedPreferencesStorePlatform.instance;
    SharedPreferences.resetStatic();
    SharedPreferencesStorePlatform.instance = this;
    restore = () {
      SharedPreferences.resetStatic();
      SharedPreferencesStorePlatform.instance = previous;
    };
  }

  late final void Function() restore;
  final rejectedKeys = <String>{};
  Future<void>? delayNextWrite;
  int writes = 0;

  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    writes++;
    final delay = delayNextWrite;
    delayNextWrite = null;
    await delay;
    if (rejectedKeys.contains(key)) return false;
    return super.setValue(valueType, key, value);
  }
}
