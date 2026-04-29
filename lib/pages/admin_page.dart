import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fyp_project/2_Choose_Profile.dart';
import 'package:fyp_project/auth/login_or_register.dart';
import 'package:fyp_project/components/button.dart';
import 'package:fyp_project/components/text_field.dart';
import 'package:fyp_project/pages/admin/admin_home_page.dart'; // Import the ChooseProfilePage

class AuthPage2 extends StatelessWidget {
  const AuthPage2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // user is logged in
          if (snapshot.hasData) {
            return AdminHomePage();
          }

          // user is not logged in
          else {
            return const AdminPage();
          }
        },
      ),
    );
  }
}

class AdminPage extends StatefulWidget {
  final Function()? onTap;
  const AdminPage({super.key, this.onTap});

  @override
  State<AdminPage> createState() => _AdminPageStart();
}

class _AdminPageStart extends State<AdminPage> {
  // text editing controllers
  final emailTextController = TextEditingController();
  final passwordTextController = TextEditingController();

  // sign user in
  void signIn() async {
    showDialog(
      context: context,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      // Sign in the user
      UserCredential userCredential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailTextController.text,
        password: passwordTextController.text,
      );

      print("User signed in: ${userCredential.user!.uid}");

      // Check user role in Firestore
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('roles')
          .doc(userCredential.user!.uid)
          .get();

      if (userDoc.exists) {
        String role = userDoc['role'];
        print("User role: $role");

        // Navigate based on role
        if (role == 'admin') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) => AdminHomePage()), // Replace with your admin home page
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) => LoginOrRegister()), // Replace with your user home page
          );
        }
      } else {
        print("No role document found for this user.");
        displayMessage("No role assigned to this user.");
      }
    } on FirebaseAuthException catch (e) {
      // Pop the loading circle
      Navigator.pop(context);

      // Display error message
      displayMessage(e.code);
    } catch (e) {
      // Catch any other errors
      print("Error: $e");
      Navigator.pop(context);
      displayMessage("An error occurred. Please try again.");
    }
  }

  @override
  void dispose() {
    emailTextController.dispose();
    passwordTextController.dispose();
    super.dispose();
  }

  // Display a message
  void displayMessage(String message) {
    showDialog(
      context: context,
      builder: ((context) => AlertDialog(
            title: Text(message),
          )),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[300],
      appBar: AppBar(
        title: const Text("Admin Login", 
        style: TextStyle(color: Colors.white,
        fontSize: 18,
        ),
      ),
        backgroundColor: Color.fromARGB(255, 52, 0, 148),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => ChooseProfilePage(), // Navigate back to ChooseProfilePage
              ),
            );
          },
        ),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 35.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // logo
                const Icon(
                  Icons.admin_panel_settings,
                  size: 120,
                ),
                const SizedBox(height: 15),
                const Text(
                  'Welcome to Admin Panel!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                // welcome back message
                Text(
                  "Login with your Admin Credentials",
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 15),
                // email text
                SizedBox(
                  width: 450,
                  height: 50,
                  child: MyTextField(
                    controller: emailTextController,
                    hintText: 'Email',
                    obscureText: false,
                    decoration: InputDecoration(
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
                const SizedBox(height: 10),
                // password textfield
                SizedBox(
                  width: 450,
                  height: 50,
                  child: MyTextField(
                    controller: passwordTextController,
                    hintText: 'Password',
                    obscureText: true,
                    decoration: InputDecoration(
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.white),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Color.fromARGB(255, 52, 0, 148)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      fillColor: Colors.grey[200],
                      filled: true,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                  ),
                ),
                const SizedBox(height: 15),
                // sign in button
                MyButton(
                  onTap: signIn,
                  text: 'Sign In',
                    textStyle: TextStyle(
                    fontSize: 16,          // Set the desired font size here
                    color: Colors.white,   // Set the text color
                    fontWeight: FontWeight.bold, // Optional: set font weight
                  ),
                ),
                
              ],
            ),
          ),
        ),
      ),
    );
  }
}
