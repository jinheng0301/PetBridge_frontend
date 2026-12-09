import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Non-secret local preferences.
///
/// The install id, the push settings, the widget privacy mode and the usage
/// data switch belong to this installation, not to a user: [clear] (run on
/// logout) leaves them.
class PrefsStore {
  new([SharedPreferencesAsync? prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  static const _uiLocaleKey = 'ui_locale';
  static const _installIdKey = 'install_id';
  static const _pushEnabledKey = 'push_enabled';
  static const _pushPromptShownKey = 'push_prompt_shown';
  static const _widgetPrivacyKey = 'widget_privacy';
  static const _analyticsEnabledKey = 'analytics_enabled';
  static const _widgetInstalledSeenKey = 'widget_installed_seen';

  final SharedPreferencesAsync _prefs;

  /// The UI language the user picked, as a BCP-47 tag (e.g. `zh-Hant`).
  Future<String?> uiLocale() => _prefs.getString(_uiLocaleKey);

  Future<void> setUiLocale(String tag) => _prefs.setString(_uiLocaleKey, tag);

  /// This installation's id, sent as `X-Device-ID` and `install_id`.
  Future<String?> installId() => _prefs.getString(_installIdKey);

  Future<void> setInstallId(String id) => _prefs.setString(_installIdKey, id);

  /// The push switch in settings; on until the user turns it off.
  Future<bool> pushEnabled() async =>
      await _prefs.getBool(_pushEnabledKey) ?? true;

  Future<void> setPushEnabled(bool on) => _prefs.setBool(_pushEnabledKey, on);

  /// Whether the push explainer was shown (it is shown at most once).
  Future<bool> pushPromptShown() async =>
      await _prefs.getBool(_pushPromptShownKey) ?? false;

  Future<void> setPushPromptShown() =>
      _prefs.setBool(_pushPromptShownKey, true);

  /// Widget privacy mode: nicknames hidden on the home screen widget.
  Future<bool> widgetPrivacy() async =>
      await _prefs.getBool(_widgetPrivacyKey) ?? false;

  Future<void> setWidgetPrivacy(bool on) =>
      _prefs.setBool(_widgetPrivacyKey, on);

  /// The "share usage data" switch (F6); on until the user turns it off.
  Future<bool> analyticsEnabled() async =>
      await _prefs.getBool(_analyticsEnabledKey) ?? true;

  Future<void> setAnalyticsEnabled(bool on) =>
      _prefs.setBool(_analyticsEnabledKey, on);

  /// Whether a home screen widget was there at the last check; `null`
  /// before the first one (for `widget_added`, F6).
  Future<bool?> widgetInstalledSeen() =>
      _prefs.getBool(_widgetInstalledSeenKey);

  Future<void> setWidgetInstalledSeen(bool installed) =>
      _prefs.setBool(_widgetInstalledSeenKey, installed);

  Future<void> clear() => _prefs.remove(_uiLocaleKey);
}

final prefsStoreProvider = Provider<PrefsStore>((ref) => PrefsStore());
