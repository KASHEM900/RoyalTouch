import 'dart:io';
import 'package:flutter/material.dart';
import 'package:royal_next_app/services/biometric_service.dart';
import 'package:royal_next_app/widgets/backgrounds/bg_animated_no_blur.dart';
import 'package:royal_next_app/widgets/biometric_icon.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:local_auth/local_auth.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final BiometricService _biometricService = BiometricService();
  bool isBiometricAvailable = false;
  bool isBiometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _checkBiometricStatus();
  }

  Future<void> _checkBiometricStatus() async {
    bool isAvailable = await _biometricService.isBiometricAvailable();
    bool isEnabled = await _biometricService.isBiometricEnabled();

    setState(() {
      isBiometricAvailable = isAvailable;
      isBiometricEnabled = isEnabled;
    });
  }

  Future<void> _toggleBiometricAuthentication(bool value) async {
    if (value) {
      // Enable biometric authentication
      await _registerBiometric();
    } else {
      // Disable biometric authentication
      await _biometricService.disableBiometric();
      setState(() {
        isBiometricEnabled = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Biometric authentication disabled'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _registerBiometric() async {
    // Get current credentials
    final prefs = await SharedPreferences.getInstance();
    final mobileNo = prefs.getString('mobileNo') ?? '';

    if (mobileNo.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('Please log in first to set up biometric authentication'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
      return;
    }

    // Get available biometric types
    List<BiometricType> availableBiometrics =
        await _biometricService.getAvailableBiometrics();

    // Check if this is an Android device
    bool isAndroid = Platform.isAndroid;

    // On Android, we'll be more lenient with face recognition
    // Many Android devices don't properly report face biometrics even if they support it
    bool hasFace =
        isAndroid || availableBiometrics.contains(BiometricType.face);
    bool hasFingerprint =
        availableBiometrics.contains(BiometricType.fingerprint);

    String biometricType = 'biometric';
    BiometricType? preferredBiometricType;

    // For all Android devices, use a universal approach
    if (isAndroid) {
      // Use reported biometrics if available, otherwise assume face is available
      // This works for all Android devices regardless of manufacturer
      hasFace = availableBiometrics.contains(BiometricType.face) ||
          (await _biometricService.isBiometricAvailable());
    }

    // Set the biometric type based on what's available
    if (hasFace) {
      biometricType = 'face';
      preferredBiometricType = BiometricType.face;
    } else if (hasFingerprint) {
      biometricType = 'fingerprint';
      preferredBiometricType = BiometricType.fingerprint;
    }

    // Show instructions dialog
    if (mounted) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('$biometricType Setup'),
            content: SingleChildScrollView(
              child: ListBody(
                children: [
                  BiometricIcon(
                    size: 50,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 20),
                  Text('Use your biometric to register.'),
                  const SizedBox(height: 10),
                  Text(
                    'You will need to scan your $biometricType to complete the setup.',
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                child: const Text('Cancel'),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
              TextButton(
                child: const Text('Continue'),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
    }

    // Authenticate with biometrics to confirm registration
    bool authenticated = await _biometricService.authenticateWithBiometrics(
        preferredBiometricType: preferredBiometricType);
    if (authenticated) {
      // Get password from secure storage
      final password = prefs.getString('password') ?? '';

      if (password.isEmpty) {
        // If password is not stored, show error
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  'Unable to set up biometric authentication. Please log in again.'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
        return;
      }

      // Save credentials for biometric login
      await _biometricService.saveBiometricCredentials(mobileNo, password);

      setState(() {
        isBiometricEnabled = true;
      });

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Biometric authentication enabled successfully!'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } else {
      // Show failure message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Biometric authentication failed. Please try again.'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          BGAnimatedNotBlured(
            background: Theme.of(context).colorScheme.secondary,
            alignment: Alignment.topLeft,
          ),
          SingleChildScrollView(
            child: Container(
              margin:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(217),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(26),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Security',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const BiometricIcon(color: Colors.white),
                          title: const Text(
                            'Biometric Authentication',
                            style: TextStyle(color: Colors.white),
                          ),
                          subtitle: Text(
                            isBiometricAvailable
                                ? 'Use your biometrics to log in'
                                : 'Not available on this device',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          trailing: Switch(
                            value: isBiometricEnabled,
                            onChanged: isBiometricAvailable
                                ? _toggleBiometricAuthentication
                                : null,
                          ),
                        ),
                        if (isBiometricEnabled) ...[
                          const Divider(color: Colors.white54),
                          ListTile(
                            leading:
                                const Icon(Icons.refresh, color: Colors.white),
                            title: const Text(
                              'Re-register Biometric',
                              style: TextStyle(color: Colors.white),
                            ),
                            onTap: () => _registerBiometric(),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'About',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const ListTile(
                          leading:
                              Icon(Icons.info_outline, color: Colors.white),
                          title: Text('App Version',
                              style: TextStyle(color: Colors.white)),
                          subtitle: Text('2.1.0',
                              style: TextStyle(color: Colors.white70)),
                        ),
                        const Divider(color: Colors.white54),
                        ListTile(
                          leading: const Icon(Icons.privacy_tip_outlined,
                              color: Colors.white),
                          title: const Text('Privacy Policy',
                              style: TextStyle(color: Colors.white)),
                          onTap: () {
                            // Navigate to privacy policy
                          },
                        ),
                        const Divider(color: Colors.white54),
                        ListTile(
                          leading: const Icon(Icons.description_outlined,
                              color: Colors.white),
                          title: const Text('Terms of Service',
                              style: TextStyle(color: Colors.white)),
                          onTap: () {
                            // Navigate to terms of service
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
