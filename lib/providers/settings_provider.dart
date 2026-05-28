import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import '../core/database/database_helper.dart';

class SettingsProvider with ChangeNotifier {
  final LocalAuthentication _auth = LocalAuthentication();
  
  // Settings keys
  static const String _themeKey = 'theme_mode';
  static const String _biometricKey = 'biometric_enabled';
  static const String _userNameKey = 'user_name';
  static const String _userUsernameKey = 'user_username';
  static const String _avatarColorKey = 'avatar_color';
  static const String _profileEmojiKey = 'profile_emoji';
  static const String _profileImagePathKey = 'profile_image_path';
  static const String _defaultWalletIdKey = 'default_wallet_id';
  static const String _monthlySavingTargetKey = 'monthly_saving_target';
  static const String _isOnboardedKey = 'is_onboarded';

  String _themeMode = 'system'; // 'system' | 'light' | 'dark'
  bool _isBiometricEnabled = false;
  String _userName = 'Budiarti Ramlan';
  String _userUsername = '@budiarti12';
  int _avatarColor = 0xFFC4F232; // Default Neon Lime Green
  String _profileEmoji = '👨‍💻'; // Default coder emoji profile picture
  String? _profileImagePath;
  String _defaultWalletId = '';
  double _monthlySavingTarget = 0.0;
  bool _isOnboarded = false;

  String get themeMode => _themeMode;
  bool get isBiometricEnabled => _isBiometricEnabled;
  String get userName => _userName;
  String get userUsername => _userUsername;
  int get avatarColor => _avatarColor;
  String get profileEmoji => _profileEmoji;
  String? get profileImagePath => _profileImagePath;
  String get defaultWalletId => _defaultWalletId;
  double get monthlySavingTarget => _monthlySavingTarget;
  bool get isOnboarded => _isOnboarded;

  ThemeMode get activeThemeMode {
    switch (_themeMode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  // Load configuration from Hive
  void init() {
    final settingsBox = DatabaseHelper.getSettingsBox();
    _themeMode = settingsBox.get(_themeKey, defaultValue: 'system');
    _isBiometricEnabled = settingsBox.get(_biometricKey, defaultValue: false);
    _userName = settingsBox.get(_userNameKey, defaultValue: 'Budiarti Ramlan');
    _userUsername = settingsBox.get(_userUsernameKey, defaultValue: '@budiarti12');
    _avatarColor = settingsBox.get(_avatarColorKey, defaultValue: 0xFFC4F232);
    _profileEmoji = settingsBox.get(_profileEmojiKey, defaultValue: '👨‍💻');
    _profileImagePath = settingsBox.get(_profileImagePathKey);
    _defaultWalletId = settingsBox.get(_defaultWalletIdKey, defaultValue: '');
    _monthlySavingTarget = settingsBox.get(_monthlySavingTargetKey, defaultValue: 0.0);
    _isOnboarded = settingsBox.get(_isOnboardedKey, defaultValue: false);
    notifyListeners();
  }

  // Set Theme Mode
  Future<void> setThemeMode(String mode) async {
    if (mode == 'system' || mode == 'light' || mode == 'dark') {
      _themeMode = mode;
      final settingsBox = DatabaseHelper.getSettingsBox();
      await settingsBox.put(_themeKey, mode);
      notifyListeners();
    }
  }

  // Set Biometric Switch State
  Future<void> setBiometricEnabled(bool enabled) async {
    _isBiometricEnabled = enabled;
    final settingsBox = DatabaseHelper.getSettingsBox();
    await settingsBox.put(_biometricKey, enabled);
    notifyListeners();
  }

  // Check if biometric authentication is available on device
  Future<bool> get isBiometricSupported async {
    try {
      final isSupported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      return isSupported && canCheck;
    } catch (e) {
      debugPrint("Error checking biometric support: $e");
      return false;
    }
  }

  // Trigger local biometric authentication
  Future<bool> authenticate() async {
    try {
      final isSupported = await isBiometricSupported;
      if (!isSupported) return false;

      return await _auth.authenticate(
        localizedReason: 'Gunakan sidik jari atau Face ID Anda untuk masuk ke PocketUs.',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false, // Allows PIN/Pattern fallback if biometrics fail/absent
        ),
      );
    } catch (e) {
      debugPrint("Error authenticating: $e");
      return false;
    }
  }

  // Update Profile Information
  Future<void> updateProfile({
    required String name,
    required String username,
    required int colorValue,
    required String emoji,
  }) async {
    _userName = name;
    _userUsername = username;
    _avatarColor = colorValue;
    _profileEmoji = emoji;

    final settingsBox = DatabaseHelper.getSettingsBox();
    await settingsBox.put(_userNameKey, name);
    await settingsBox.put(_userUsernameKey, username);
    await settingsBox.put(_avatarColorKey, colorValue);
    await settingsBox.put(_profileEmojiKey, emoji);

    notifyListeners();
  }

  // Set Profile Image Path
  Future<void> setProfileImagePath(String? path) async {
    _profileImagePath = path;
    final settingsBox = DatabaseHelper.getSettingsBox();
    if (path == null) {
      await settingsBox.delete(_profileImagePathKey);
    } else {
      await settingsBox.put(_profileImagePathKey, path);
    }
    notifyListeners();
  }

  // Set Default Wallet
  Future<void> setDefaultWalletId(String walletId) async {
    _defaultWalletId = walletId;
    final settingsBox = DatabaseHelper.getSettingsBox();
    await settingsBox.put(_defaultWalletIdKey, walletId);
    notifyListeners();
  }

  // Set Monthly Saving Target
  Future<void> setMonthlySavingTarget(double target) async {
    _monthlySavingTarget = target;
    final settingsBox = DatabaseHelper.getSettingsBox();
    await settingsBox.put(_monthlySavingTargetKey, target);
    notifyListeners();
  }

  // Set Onboarded Status
  Future<void> setOnboarded(bool value) async {
    _isOnboarded = value;
    final settingsBox = DatabaseHelper.getSettingsBox();
    await settingsBox.put(_isOnboardedKey, value);
    notifyListeners();
  }
}
