import 'package:flutter/material.dart';
import 'package:fyp_project/components/text_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fyp_project/2_Choose_Profile.dart';
import 'package:fyp_project/pages/3_login_page.dart';

class RegisterPage extends StatefulWidget {
  final Function()? onTap;

  const RegisterPage({Key? key, required this.onTap});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final emailTextController = TextEditingController();
  final passwordTextController = TextEditingController();
  final confirmPasswordTextController = TextEditingController();
  final fullNameController = TextEditingController();

  String? nameError, emailError, passwordError, confirmPasswordError;
  bool isHovering = false;

  @override
  void dispose() {
    emailTextController.dispose();
    passwordTextController.dispose();
    confirmPasswordTextController.dispose();
    fullNameController.dispose();
    super.dispose();
  }

  bool validateName() {
    final fullName = fullNameController.text.trim();
    if (fullName.length < 3 || !RegExp(r'^[a-zA-Z ]+$').hasMatch(fullName)) {
      setState(() {
        nameError = "Name must be at least 3 characters and alphabetic";
      });
      return false;
    }
    setState(() {
      nameError = null;
    });
    return true;
  }

  bool validateEmail() {
    final email = emailTextController.text.trim();
    if (!email.contains('@')) {
      setState(() {
        emailError = "Invalid Email Format";
      });
      return false;
    }
    setState(() {
      emailError = null;
    });
    return true;
  }

  bool validatePassword() {
    final password = passwordTextController.text.trim();
    if (password.length < 6 ||
        !RegExp(r'^(?=.*[A-Za-z])(?=.*\d)(?=.*[!@#\$%\^&\*\(\)_\+\-=\[\]\{\};:\",<>\./?]).+$')
            .hasMatch(password)) {
      setState(() {
        passwordError =
            "Password must be at least 6 characters and contain 1 letter, 1 number, and 1 symbol";
      });
      return false;
    }
    setState(() {
      passwordError = null;
    });
    return true;
  }

  bool validateConfirmPassword() {
    final confirmPassword = confirmPasswordTextController.text.trim();
    if (confirmPassword != passwordTextController.text.trim()) {
      setState(() {
        confirmPasswordError = "Passwords don't match";
      });
      return false;
    }
    setState(() {
      confirmPasswordError = null;
    });
    return true;
  }

  Future<void> signUp() async {
    if (!validateName() || !validateEmail() || !validatePassword() || !validateConfirmPassword()) {
      return;
    }

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: true, // Allow dismissing the dialog by tapping on the screen
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      // Create user with email and password
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailTextController.text.trim(),
        password: passwordTextController.text.trim(),
      );

      // Extract user UID and email from userCredential
      final String userUID = userCredential.user!.uid;
      final String userEmail = userCredential.user!.email!;

      // Store user data in Firestore
      await FirebaseFirestore.instance.collection('Users').doc(userUID).set({
        'uid': userUID, // Store UID in Firestore
        'full_name': fullNameController.text.trim(),
        'email': userEmail, // Use email from userCredential
        'role': 'user',
      });

      Navigator.pop(context); // Close the loading dialog
      _showSuccessDialog(); // Show success dialog
    } on FirebaseAuthException catch (e) {
      Navigator.pop(context); // Close the loading dialog
      _showErrorDialog(e.message ?? "Sign-up failed!");
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: true, // Allow dismissing the success dialog by tapping outside
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: const Color.fromARGB(255, 52, 0, 148),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, size: 80, color: Colors.green),
            const SizedBox(height: 16),
            const Text(
              "Successfully Signed Up!",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () {
                Navigator.pop(context); // Close the success dialog
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => LoginPage(onTap: () {  },)),
                );
              },
              child: Container(
                width: 100,
                height: 45,
                decoration: BoxDecoration(
                  color: Colors.deepPurple,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text(
                    "OK",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color.fromARGB(255, 52, 0, 148),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );

    Future.delayed(const Duration(seconds: 20), () {
      if (context.mounted) Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 52, 0, 148),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => ChooseProfilePage()),
            );
          },
        ),
      ),
      backgroundColor: Colors.grey[300],
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 35.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),

                  const Icon(Icons.person_add_alt , size: 80, color: Colors.deepPurple),
                  const SizedBox(height: 16),

                  const Text(
                    'Hello There',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Let's create an account for you",
                    style: TextStyle(color: Colors.grey[700], fontSize: 12),
                  ),
                  const SizedBox(height: 25),

                  // Full Name Field
                  SizedBox(
                    width: 450,
                    height: 50,
                    child: MyTextField(
                      controller: fullNameController,
                      hintText: "Full Name",
                      obscureText: false,
                      decoration: InputDecoration(
                        hintStyle: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.white),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.deepPurple),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        fillColor: Colors.grey[200],
                        filled: true,
                      ),
                    ),
                  ),
                  if (nameError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        nameError!,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                  const SizedBox(height: 10),

                  // Email Field
                  SizedBox(
                    width: 450,
                    height: 50,
                    child: MyTextField(
                      controller: emailTextController,
                      hintText: "Email",
                      obscureText: false,
                      decoration: InputDecoration(
                        hintStyle: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.white),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.deepPurple),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        fillColor: Colors.grey[200],
                        filled: true,
                      ),
                    ),
                  ),
                  if (emailError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        emailError!,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                  const SizedBox(height: 10),

                  // Password Field
                  SizedBox(
                    width: 450,
                    height: 50,
                    child: MyTextField(
                      controller: passwordTextController,
                      hintText: "Password",
                      obscureText: true,
                      decoration: InputDecoration(
                        hintStyle: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.white),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.deepPurple),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        fillColor: Colors.grey[200],
                        filled: true,
                      ),
                    ),
                  ),
                  if (passwordError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        passwordError!,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                  const SizedBox(height: 10),

                  // Confirm Password Field
                  SizedBox(
                    width: 450,
                    height: 50,
                    child: MyTextField(
                      controller: confirmPasswordTextController,
                      hintText: "Confirm Password",
                      obscureText: true,
                      decoration: InputDecoration(
                        hintStyle: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.white),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.deepPurple),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        fillColor: Colors.grey[200],
                        filled: true,
                      ),
                    ),
                  ),
                  if (confirmPasswordError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        confirmPasswordError!,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                  const SizedBox(height: 20),

                  // Sign Up Button
                  MouseRegion(
                    onEnter: (_) => setState(() {
                      isHovering = true;
                    }),
                    onExit: (_) => setState(() {
                      isHovering = false;
                    }),
                    child: GestureDetector(
                      onTap: signUp,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 50,
                        width: 450,
                        decoration: BoxDecoration(
                          color: isHovering ? Colors.black : const Color.fromARGB(255, 52, 0, 148),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text(
                            "Sign Up",
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Already have an account?
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Already have an account?",
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                      const SizedBox(width: 4),
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: widget.onTap,
                          child: const Text(
                            "Login Here",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
