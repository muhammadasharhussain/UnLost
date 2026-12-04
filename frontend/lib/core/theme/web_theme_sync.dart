// lib/core/theme/web_theme_sync.dart
import 'package:flutter/services.dart';
import 'app_theme.dart';
import 'web_theme_sync_stub.dart'
    if (dart.library.js_interop) 'web_theme_sync_web.dart' as platform;

/// Synchronizes browser chrome (<meta name="theme-color">, HTML/body background)
/// and mobile system bars (status bar + navigation bar) with the active theme.
void syncPlatformThemeChrome(bool isDark) {
  final hex = isDark ? '#07122B' : '#F6EFE0';
  platform.syncWebThemeChrome(isDark: isDark, hexColor: hex);
  SystemChrome.setSystemUIOverlayStyle(AppTheme.systemOverlayStyleFor(isDark));
}
