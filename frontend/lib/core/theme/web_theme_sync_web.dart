// lib/core/theme/web_theme_sync_web.dart
import 'dart:js_interop';

@JS('unlostSyncTheme')
external void _unlostSyncTheme(JSBoolean isDark, JSString hexColor);

void syncWebThemeChrome({required bool isDark, required String hexColor}) {
  try {
    _unlostSyncTheme(isDark.toJS, hexColor.toJS);
  } catch (_) {
    // Safe fallback if JS helper is unavailable.
  }
}
