import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

class FingerprintAuthDialog extends StatefulWidget {
  final Function(bool) onAuthenticated;

  const FingerprintAuthDialog({Key? key, required this.onAuthenticated})
      : super(key: key);

  @override
  State<FingerprintAuthDialog> createState() => _FingerprintAuthDialogState();
}

class _FingerprintAuthDialogState extends State<FingerprintAuthDialog> {
  final LocalAuthentication _localAuth = LocalAuthentication();
  bool _isAuthenticating = false;
  String _status = 'Not authenticated';

  @override
  void initState() {
    super.initState();
    _authenticate();
  }

  Future<void> _authenticate() async {
    setState(() {
      _isAuthenticating = true;
      _status = 'Authenticating...';
    });

    try {
      // First check if fingerprint is available
      bool canCheckBiometrics = await _localAuth.canCheckBiometrics;
      List<BiometricType> availableBiometrics = [];

      if (canCheckBiometrics) {
        availableBiometrics = await _localAuth.getAvailableBiometrics();
      }

      if (!canCheckBiometrics ||
          !availableBiometrics.contains(BiometricType.fingerprint)) {
        setState(() {
          _isAuthenticating = false;
          _status = 'Fingerprint not available on this device';
        });

        // Delay to show the error before closing
        await Future.delayed(const Duration(seconds: 2));

        if (mounted) {
          widget.onAuthenticated(false);
          Navigator.of(context).pop();
        }
        return;
      }

      bool authenticated = await _localAuth.authenticate(
        localizedReason: 'Scan your fingerprint to authenticate',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      setState(() {
        _isAuthenticating = false;
        _status = authenticated
            ? 'Authentication successful'
            : 'Authentication failed';
      });

      // Delay to show the status before closing
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        widget.onAuthenticated(authenticated);
        Navigator.of(context).pop();
      }
    } catch (e) {
      String errorMessage = 'Error during authentication';

      // Handle specific error messages
      if (e.toString().contains('NotAvailable')) {
        errorMessage = 'Fingerprint not available on this device';
      } else if (e.toString().contains('notEnrolled')) {
        errorMessage = 'No fingerprints are enrolled on this device';
      } else if (e.toString().contains('passcodeNotSet')) {
        errorMessage = 'Please set up screen lock on your device first';
      } else if (e.toString().contains('lockedOut')) {
        errorMessage = 'Too many attempts. Try again later';
      }

      setState(() {
        _isAuthenticating = false;
        _status = errorMessage;
      });

      // Delay to show the error before closing
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        widget.onAuthenticated(false);
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Fingerprint Authentication'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.fingerprint,
              size: 80,
              color: Colors.blue,
            ),
            const SizedBox(height: 20),
            const Text(
              'Place your finger on the fingerprint sensor to authenticate',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            _isAuthenticating
                ? const CircularProgressIndicator()
                : Text(
                    _status,
                    style: TextStyle(
                      color: _status.contains('successful')
                          ? Colors.green
                          : _status.contains('failed') ||
                                  _status.contains('Error')
                              ? Colors.red
                              : Colors.black,
                    ),
                  ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            widget.onAuthenticated(false);
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
