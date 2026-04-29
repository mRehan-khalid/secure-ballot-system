import 'package:flutter/material.dart';
import 'dart:async';
import 'Info_page.dart'; // Import the VoterRegistrationInfoPage

class OTPVerificationDialog extends StatefulWidget {
  final VoidCallback onVerified;

  OTPVerificationDialog({required this.onVerified});

  @override
  _OTPVerificationDialogState createState() => _OTPVerificationDialogState();
}

class _OTPVerificationDialogState extends State<OTPVerificationDialog> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _otpSent = false;
  int _remainingTime = 10;
  Timer? _timer;
  bool _isPhoneNumberValid = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _remainingTime = 10;
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingTime > 0) {
          _remainingTime--;
        } else {
          timer.cancel();
        }
      });
    });
  }

  void _sendOTP() {
    setState(() {
      _otpSent = true;
      _startTimer();
    });
  }

  void _verifyOTP() {
    if (_otpController.text == '0000') {
      Navigator.of(context).pop(); // Close the dialog
      widget.onVerified(); // Call the callback to navigate to the next page
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => VoterRegistrationInfoPage()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid OTP. Please try again.')),
      );
    }
  }

  void _validatePhoneNumber(String value) {
    setState(() {
      _isPhoneNumberValid = value.length == 11;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      backgroundColor: Color.fromARGB(255, 48, 1, 142), // Custom background color
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: constraints.maxHeight,
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                        icon: Icon(Icons.close, color: Colors.white),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                    Text(
                      _otpSent ? 'Please enter the OTP sent to your mobile number' : 'Please enter your mobile number',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16),
                    if (!_otpSent) ...[
                      _buildTextField(_phoneController, 'Enter your mobile number', Icons.phone, onChanged: _validatePhoneNumber),
                      SizedBox(height: 16),
                      _buildButton('SEND OTP', _sendOTP, enabled: _isPhoneNumberValid),
                    ] else ...[
                      _buildTextField(_otpController, 'Enter OTP', Icons.vpn_key, obscureText: true),
                      SizedBox(height: 16),
                      _buildButton('VERIFY ( ${_remainingTime} s )', _verifyOTP),
                      SizedBox(height: 8),
                      if (_remainingTime == 0)
                        TextButton(
                          onPressed: _sendOTP,
                          child: Text(
                            'RESEND OTP',
                            style: TextStyle(fontSize: 16, color: Colors.blue),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hintText, IconData icon, {bool obscureText = false, void Function(String)? onChanged}) {
    return TextField(
      controller: controller,
      keyboardType: hintText == 'Enter your mobile number' ? TextInputType.phone : TextInputType.number,
      obscureText: obscureText,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.white70),
        prefixIcon: Icon(icon, color: Colors.white),
        filled: true,
        fillColor: Color.fromARGB(255, 72, 72, 174),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: BorderSide.none,
        ),
      ),
      style: TextStyle(color: Colors.white),
      onChanged: onChanged,
    );
  }

  Widget _buildButton(String text, VoidCallback onPressed, {bool enabled = true}) {
    return ElevatedButton(
      onPressed: enabled ? onPressed : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: enabled ? Colors.orange : Colors.grey, // Button color
        padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        shadowColor: Colors.black,
        elevation: enabled ? 10 : 0,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}
