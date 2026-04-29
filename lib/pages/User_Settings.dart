import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:fyp_project/pages/3_login_page.dart';
import 'package:fyp_project/pages/B_complaint_page.dart';
import 'package:fyp_project/pages/User_home_page.dart';
import 'package:fyp_project/pages/view_invoice.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class SettingsPage extends StatefulWidget {
  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  int _selectedIndex = 1;
  String fullName = "Not found";
  String email = "Not found";
  String profilePicUrl = "";
  File? profilePicFile;
  bool isPicUploading = false;
  bool isPicSaved = false;
  bool isPicChanged = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    try {
      final userEmail = FirebaseAuth.instance.currentUser?.email;
      if (userEmail == null) return;

      final userDoc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(userEmail)
          .get();

      if (userDoc.exists) {
        setState(() {
          fullName = userDoc.data()?['full_name'] ?? "Not found";
          email = userDoc.data()?['email'] ?? "Not found";
          profilePicUrl = userDoc.data()?['profile_pic'] ?? "";
        });
      } else {
        final querySnapshot = await FirebaseFirestore.instance
            .collection('Users')
            .where('email', isEqualTo: userEmail)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          final userData = querySnapshot.docs.first.data();
          setState(() {
            fullName = userData['full_name'] ?? "Not found";
            email = userData['email'] ?? "Not found";
            profilePicUrl = userData['profile_pic'] ?? "";
          });
        }
      }
    } catch (e) {
      setState(() {
        fullName = "Not found";
        email = "Not found";
      });
    }
  }

  Future<void> _uploadProfilePic() async {
    if (profilePicFile == null) return;

    setState(() {
      isPicUploading = true;
    });

    try {
      final userEmail = FirebaseAuth.instance.currentUser?.email;
      if (userEmail == null) return;

      final storageRef = FirebaseStorage.instance
          .ref()
          .child('profile_pics')
          .child('$userEmail.jpg');
      final uploadTask = storageRef.putFile(profilePicFile!);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      await FirebaseFirestore.instance
          .collection('Users')
          .doc(userEmail)
          .update({'profile_pic': downloadUrl});

      setState(() {
        profilePicUrl = downloadUrl;
        isPicUploading = false;
        isPicSaved = true;
        isPicChanged = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile picture saved successfully.")),
      );

      Future.delayed(const Duration(seconds: 5), () {
        setState(() {
          isPicSaved = false;
        });
      });
    } catch (e) {
      setState(() {
        isPicUploading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to save profile picture: $e")),
      );
    }
  }

  void _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        profilePicFile = File(pickedFile.path);
        isPicChanged = true;
      });
    }
  }

  void _viewOrChangePhoto() {
    if (profilePicUrl.isNotEmpty || profilePicFile != null) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text("Select an option"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.photo),
                  title: const Text("View Photo"),
                  onTap: () {
                    Navigator.pop(context);
                    _viewPhoto();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.edit),
                  title: const Text("Change Photo"),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete),
                  title: const Text("Delete Photo"),
                  onTap: () {
                    Navigator.pop(context);
                    _deleteProfilePic();
                  },
                ),
              ],
            ),
          );
        },
      );
    } else {
      _pickImage();
    }
  }

  Future<void> _deleteProfilePic() async {
    try {
      final userEmail = FirebaseAuth.instance.currentUser?.email;
      if (userEmail == null) return;

      final storageRef = FirebaseStorage.instance
          .ref()
          .child('profile_pics')
          .child('$userEmail.jpg');
      await storageRef.delete();

      await FirebaseFirestore.instance
          .collection('Users')
          .doc(userEmail)
          .update({'profile_pic': ""});

      setState(() {
        profilePicUrl = "";
        profilePicFile = null;
        isPicChanged = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile picture deleted successfully.")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to delete profile picture: $e")),
      );
    }
  }

  void _viewPhoto() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          child: Column(
            children: [
              Expanded(
                child: profilePicFile != null
                    ? Image.file(profilePicFile!, fit: BoxFit.cover)
                    : (profilePicUrl.isNotEmpty
                        ? Image.network(profilePicUrl, fit: BoxFit.cover)
                        : const Center(child: Text("No profile picture available"))),
              ),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text("Close"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    if (index == 0) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const ElectionCommissionPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeInOut;
            final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            final offsetAnimation = animation.drive(tween);

            return SlideTransition(
              position: offsetAnimation,
              child: child,
            );
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.05,
            vertical: screenHeight * 0.02,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: screenHeight * 0.03),
              GestureDetector(
                onTap: _viewOrChangePhoto,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: screenWidth * 0.15,
                      backgroundImage: profilePicFile != null
                          ? FileImage(profilePicFile!)
                          : (profilePicUrl.isNotEmpty ? NetworkImage(profilePicUrl) : null),
                      backgroundColor: profilePicFile == null && profilePicUrl.isEmpty
                          ? Colors.grey
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: CircleAvatar(
                          radius: screenWidth * 0.05,
                          backgroundColor: Colors.amber,
                          child: Icon(
                            profilePicFile == null && profilePicUrl.isEmpty
                                ? Icons.camera_alt
                                : Icons.edit,
                            color: Colors.black,
                            size: screenWidth * 0.05,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              Text(
                fullName,
                style: TextStyle(
                  fontSize: screenWidth * 0.05,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: screenHeight * 0.01),
              Text(
                email,
                style: TextStyle(
                  fontSize: screenWidth * 0.04,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: screenHeight * 0.03),
              if (isPicChanged)
                Column(
                  children: [
                    ElevatedButton(
                      onPressed: _uploadProfilePic,
                      child: isPicUploading
                          ? const SpinKitThreeBounce(color: Colors.white, size: 20)
                          : const Text("Save"),
                    ),
                  ],
                ),
              Divider(),
              ListTile(
                leading: Icon(Icons.privacy_tip_outlined, size: screenWidth * 0.07, color: Colors.black),
                title: Text(
                  'Privacy',
                  style: TextStyle(fontSize: screenWidth * 0.045),
                ),
                onTap: () {
                  // Privacy logic here
                },
              ),
              Divider(),
              ListTile(
                leading: Icon(Icons.announcement_outlined, size: screenWidth * 0.07, color: Colors.black),
                title: Text(
                  'Announcements',
                  style: TextStyle(fontSize: screenWidth * 0.045),
                ),
                onTap: () {
                  // Announcement logic here
                },
              ),
              Divider(),
              ListTile(
                leading: Icon(Icons.receipt_long, size: screenWidth * 0.07, color: Colors.black),
                title: Text(
                  'Vote Invoice',
                  style: TextStyle(fontSize: screenWidth * 0.045),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ViewInvoice()),
                  );
                },
              ),
              Divider(),
              ListTile(
                leading: Icon(Icons.help_outline, size: screenWidth * 0.07, color: Colors.black),
                title: Text(
                  'Help & Support',
                  style: TextStyle(fontSize: screenWidth * 0.045),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ComplaintScreen()),
                  );
                },
              ),
              Divider(),
              ListTile(
                leading: Icon(Icons.feedback_outlined, size: screenWidth * 0.07, color: Colors.black),
                title: Text(
                  'Complaints',
                  style: TextStyle(fontSize: screenWidth * 0.045),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ComplaintScreen()),
                  );
                },
              ),
              Divider(),
              Padding(
                padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                      backgroundColor: Colors.red,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () async {
                      await FirebaseAuth.instance.signOut();
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => LoginPage(onTap: () {})),
                      );
                    },
                    child: const Text(
                      "Logout",
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: const Color.fromARGB(255, 52, 0, 148),
        unselectedItemColor: const Color.fromARGB(255, 60, 60, 60),
        selectedIconTheme: const IconThemeData(size: 30),
        unselectedIconTheme: const IconThemeData(size: 24),
        onTap: _onItemTapped,
      ),
    );
  }
}
