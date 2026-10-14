import 'dart:io';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:shared_preferences/shared_preferences.dart';

class BiometricService {
  final LocalAuthentication _localAuth = LocalAuthentication();

  // Check if biometric authentication is available (robust for all Androids)
  Future<bool> isBiometricAvailable() async {
    try {
      final bool canCheckBiometrics = await _localAuth.canCheckBiometrics;
      final bool isDeviceSupported = await _localAuth.isDeviceSupported();
      final List<BiometricType> availableBiometrics =
          await _localAuth.getAvailableBiometrics();
      // If device supports biometrics and can check, consider available even if list is empty (Samsung/other Androids)
      return (canCheckBiometrics ||
          isDeviceSupported ||
          availableBiometrics.isNotEmpty);
    } on PlatformException catch (e) {
      print("Error checking biometrics: $e");
      return false;
    }
  }

  // Get available biometric types (robust for all Androids)
  Future<List<BiometricType>> getAvailableBiometrics() async {
    List<BiometricType> availableBiometrics = [];
    try {
      availableBiometrics = await _localAuth.getAvailableBiometrics();
      print("Available biometrics: $availableBiometrics");
      // If empty but canCheckBiometrics is true, add generic type for Androids (Samsung, etc)
      if (availableBiometrics.isEmpty && await _localAuth.canCheckBiometrics) {
        if (Platform.isAndroid) {
          // Add fingerprint as fallback for Android
          availableBiometrics.add(BiometricType.fingerprint);
        }
      }
    } on PlatformException catch (e) {
      print("Error getting available biometrics: $e");
    }
    return availableBiometrics;
  }

  // Authenticate with biometrics
  Future<bool> authenticateWithBiometrics(
      {BiometricType? preferredBiometricType}) async {
    bool authenticated = false;
    try {
      // First check if biometrics are available
      bool canCheckBiometrics = await isBiometricAvailable();
      if (!canCheckBiometrics) {
        return false;
      }

      // Get available biometrics
      List<BiometricType> availableBiometrics = await getAvailableBiometrics();

      // Set the appropriate message based on the biometric type
      String authMessage;

      // If a specific biometric type is requested, check if it's available
      if (preferredBiometricType != null) {
        if (preferredBiometricType == BiometricType.face) {
          // For face recognition, we'll be more lenient
          // Some devices don't properly report face biometrics
          if (Platform.isAndroid) {
            authMessage = 'Scan your face to authenticate';
          } else if (availableBiometrics.contains(BiometricType.face)) {
            authMessage = 'Scan your face to authenticate';
          } else {
            // Fall back to generic message if face is requested but not available
            authMessage = 'Scan your biometric to authenticate';
          }
        } else if (preferredBiometricType == BiometricType.fingerprint &&
            availableBiometrics.contains(BiometricType.fingerprint)) {
          authMessage = 'Scan your fingerprint to authenticate';
        } else {
          // Fall back to generic message
          authMessage = 'Scan your biometric to authenticate';
        }
      } else {
        // No specific type requested, use generic message
        authMessage = 'Scan your biometric to authenticate';
      }

      // Try to authenticate
      authenticated = await _localAuth.authenticate(
        localizedReason: authMessage,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } on PlatformException catch (e) {
      print("Error using biometrics: $e");
      if (e.code == auth_error.notAvailable) {
        // Handle not available error
      } else if (e.code == auth_error.notEnrolled) {
        // Handle not enrolled error
      } else if (e.code == auth_error.passcodeNotSet) {
        // Handle passcode not set error
      } else if (e.code == auth_error.lockedOut) {
        // Handle locked out error
      } else if (e.code == auth_error.permanentlyLockedOut) {
        // Handle permanently locked out error
      }
    }
    return authenticated;
  }

  // Save user credentials for biometric login
  Future<void> saveBiometricCredentials(
      String mobileNo, String password) async {
    String rKey = 'royal';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('biometric_mobile', mobileNo);
    await prefs.setString('biometric_password', password);
    await prefs.setString('biometric_rKey', rKey);
    await prefs.setBool('biometric_enabled', true);

    // Set flag to indicate fingerprint has been registered
    await prefs.setBool('fingerprint_registered', true);
  }

  // Check if fingerprint has been registered before
  Future<bool> isFirstTimeFingerprint() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool('fingerprint_registered') ?? false);
  }

  // Check if biometric login is enabled
  Future<bool> isBiometricEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('biometric_enabled') ?? false;
  }

  // Get saved credentials
  Future<Map<String, String>> getSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final mobileNo = prefs.getString('biometric_mobile') ?? '';
    final password = prefs.getString('biometric_password') ?? '';
    final rKey = prefs.getString('biometric_rKey') ?? '';
    return {
      'mobileNo': mobileNo,
      'password': password,
      'rKey': rKey,
    };
  }

  // Disable biometric login
  Future<void> disableBiometric() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometric_enabled', false);
  }

  // Authenticate with fingerprint only
  Future<bool> authenticateWithFingerprintOnly() async {
    bool authenticated = false;
    try {
      // First check if device is capable of checking biometrics
      bool canCheckBiometrics = await _localAuth.canCheckBiometrics;
      if (!canCheckBiometrics) {
        return false;
      }

      // Check if fingerprint is available
      List<BiometricType> availableBiometrics = await getAvailableBiometrics();
      if (!availableBiometrics.contains(BiometricType.fingerprint)) {
        return false;
      }

      // Use a message that specifically mentions fingerprint
      String authMessage = 'Scan your fingerprint to authenticate';

      // Try to authenticate with fingerprint only
      authenticated = await _localAuth.authenticate(
        localizedReason: authMessage,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      return authenticated;
    } on PlatformException {
      // Just return false for any platform exception
      // The calling code will handle showing appropriate messages
      return false;
    } catch (_) {
      // Just return false for any other exception
      return false;
    }
  }
}
