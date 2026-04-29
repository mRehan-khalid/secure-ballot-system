// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'dart:async';
// import 'Info_page.dart'; // Import your Info page

// class EmailVerificationDialog extends StatefulWidget {
//   final VoidCallback onVerified;

//   EmailVerificationDialog({required this.onVerified});

//   @override
//   _EmailVerificationDialogState createState() => _EmailVerificationDialogState();
// }

// class _EmailVerificationDialogState extends State<EmailVerificationDialog> {
//   final _emailController = TextEditingController();
//   final _verificationController = TextEditingController();
//   bool _verificationSent = false;
//   int _remainingTime = 60;
//   Timer? _timer;
//   bool _isEmailValid = false;
//   late User _user;

//   @override
//   void dispose() {
//     _emailController.dispose();
//     _verificationController.dispose();
//     _timer?.cancel();
//     super.dispose();
//   }

//   void _startTimer() {
//     _timer?.cancel();
//     _remainingTime = 60;
//     _timer = Timer.periodic(Duration(seconds: 1), (timer) {
//       setState(() {
//         if (_remainingTime > 0) {
//           _remainingTime--;
//         } else {
//           timer.cancel();
//         }
//       });
//     });
//   }

//   Future<void> _sendEmailVerification() async {
//     try {
//       // Sign in anonymously just to send verification email
//       UserCredential userCredential = await FirebaseAuth.instance.signInAnonymously();
//       _user = userCredential.user!;

//       await _user.updateEmail(_emailController.text.trim());
//       await _user.sendEmailVerification();

//       setState(() {
//         _verificationSent = true;
//         _startTimer();
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Verification email sent! Please check your email.')),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to send verification email: $e')),
//       );
//     }
//   }

//   Future<void> _checkVerificationStatus() async {
//     await _user.reload();
//     if (_user.emailVerified) {
//       widget.onVerified();
//       Navigator.push(
//         context,
//         MaterialPageRoute(builder: (context) => VoterRegistrationInfoPage()),
//       );
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Email not verified yet. Please check your email.')),
//       );
//     }
//   }

//   void _validateEmail(String value) {
//     setState(() {
//       _isEmailValid = RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9]+\.[a-zA-Z]+").hasMatch(value);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
//       backgroundColor: Color.fromARGB(255, 48, 1, 142),
//       child: SingleChildScrollView(
//         child: Container(
//           constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Align(
//                 alignment: Alignment.topRight,
//                 child: IconButton(
//                   icon: Icon(Icons.close, color: Colors.white),
//                   onPressed: () {
//                     Navigator.of(context).pop();
//                   },
//                 ),
//               ),
//               Text(
//                 _verificationSent
//                     ? 'Please check your email for the verification link'
//                     : 'Please enter your email',
//                 style: TextStyle(fontSize: 14, color: Colors.white),
//                 textAlign: TextAlign.center,
//               ),
//               SizedBox(height: 10),
//               if (!_verificationSent) ...[
//                 _buildTextField(
//                   _emailController,
//                   'Enter your email',
//                   Icons.email,
//                   fontSize: 12,
//                   onChanged: _validateEmail,
//                 ),
//                 SizedBox(height: 16),
//                 _buildButton(
//                   'SEND VERIFICATION EMAIL',
//                   _sendEmailVerification,
//                   enabled: _isEmailValid,
//                   fontSize: 14,
//                 ),
//               ] else ...[
//                 SizedBox(height: 16),
//                 _buildButton(
//                   'VERIFY EMAIL (${_remainingTime}s)',
//                   _checkVerificationStatus,
//                   fontSize: 12,
//                 ),
//                 SizedBox(height: 8),
//                 if (_remainingTime == 0)
//                   TextButton(
//                     onPressed: _sendEmailVerification,
//                     child: Text(
//                       'RESEND VERIFICATION EMAIL',
//                       style: TextStyle(fontSize: 12, color: const Color.fromARGB(255, 255, 255, 255)),
//                     ),
//                   ),
//               ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField(
//     TextEditingController controller,
//     String hintText,
//     IconData icon, {
//     bool obscureText = false,
//     void Function(String)? onChanged,
//     double fontSize = 16,
//   }) {
//     return TextField(
//       controller: controller,
//       keyboardType: TextInputType.emailAddress,
//       decoration: InputDecoration(
//         hintText: hintText,
//         hintStyle: TextStyle(color: Colors.white70),
//         prefixIcon: Icon(icon, color: Colors.white),
//         filled: true,
//         fillColor: Color.fromARGB(255, 72, 72, 174),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12.0),
//           borderSide: BorderSide.none,
//         ),
//       ),
//       style: TextStyle(color: Colors.white, fontSize: fontSize),
//       onChanged: onChanged,
//     );
//   }

//   Widget _buildButton(
//     String text,
//     VoidCallback onPressed, {
//     bool enabled = true,
//     double fontSize = 16,
//   }) {
//     return ElevatedButton(
//       onPressed: enabled ? onPressed : null,
//       style: ElevatedButton.styleFrom(
//         backgroundColor: enabled ? Color.fromARGB(179, 103, 103, 103) : Colors.grey,
//         padding: EdgeInsets.symmetric(horizontal: 28, vertical: 14),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//         shadowColor: Colors.black,
//         elevation: enabled ? 10 : 0,
//       ),
//       child: Text(
//         text,
//         style: TextStyle(
//           fontSize: fontSize,
//           fontWeight: FontWeight.bold,
//           color: Colors.white,
//         ),
//       ),
//     );
//   }
// }
