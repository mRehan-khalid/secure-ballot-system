import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:fyp_project/pages/User_home_page.dart';
import 'package:lottie/lottie.dart';

class PreviewPage extends StatefulWidget {
  final Map<String, dynamic> collectedData;
  

  const PreviewPage({Key? key, required this.collectedData}) : super(key: key);

  @override
  _PreviewPageState createState() => _PreviewPageState();
}

class _PreviewPageState extends State<PreviewPage> {
  static const int initialCountdown = 300; // 5 minutes
  late int _countdown;
  Timer? _timer;
  bool _showDownArrow = true;

  bool _isHoveringDownArrow = false; // Hover state for down arrow
  bool _isHoveringCrossButton = false; // Hover state for cross button

  late String submissionDate;
  late String submissionTime;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _countdown = initialCountdown;
    _fetchVoterRegistrationData(); 
    _initializeSubmissionTime();
    _startCountdown();

    // Hide the down arrow when scrolled to the end
    _scrollController.addListener(() {
      setState(() {
        _showDownArrow = !_scrollController.position.atEdge ||
            _scrollController.position.pixels == 0;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _initializeSubmissionTime() {
    final now = DateTime.now();
    submissionDate =
        "${now.day.toString().padLeft(2, '0')}-${_getMonthName(now.month)}-${now.year}";
    submissionTime =
        "${now.hour % 12 == 0 ? 12 : now.hour % 12}:${now.minute.toString().padLeft(2, '0')} ${now.hour >= 12 ? 'PM' : 'AM'}";
  }

Map<String, dynamic>? voterRegistrationData; 


final Map<String, String> fieldNameMapping = {
  'citizen_status': 'Citizen Status',
  'first_voter': 'First Voter',
};

Future<void> _fetchVoterRegistrationData() async {
  try {
    DocumentSnapshot snapshot = await FirebaseFirestore.instance
        .collection('voter_registration')
        .doc(widget.collectedData['email'])
        .get();

    if (snapshot.exists) {
      setState(() {
        voterRegistrationData = snapshot.data() as Map<String, dynamic>?;
      });
    } else {
      debugPrint("No voter registration data found for this email.");
    }
  } catch (e) {
    debugPrint("Error fetching voter registration data: $e");
  }
}


  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() {
          _countdown--;
        });
      } else {
        timer.cancel();
        _submitData(); // Automatically submit when the countdown finishes
      }
    });
  }

Future<void> _submitData() async {
  // Cancel the timer when the user clicks submit
  _timer?.cancel();

  try {
    showLoadingDialog(context); // Show loading dialog

    // Verify email and CNIC
    bool exists = await _checkIfExists(
      email: widget.collectedData['email'],
      cnic: widget.collectedData['cnic'],
    );

    if (exists) {
      Navigator.pop(context); // Close loading dialog
      _showErrorDialog('The email or CNIC already exists in our system.');
      return;
    }

    // Format dates
    final formattedDOB = _formatDate(widget.collectedData['dateOfBirth']);
    final formattedCNICIssueDate =
        _formatDate(widget.collectedData['cnicIssueDate']);
    final formattedCNICExpiryDate =
        _formatDate(widget.collectedData['cnicExpiryDate']);

    // Upload images to Firebase Storage
    final profileImageUrl = await _uploadImageToStorage(
      widget.collectedData['profileImage'],
      'profile_photos',
    );
    final cnicFrontUrl = await _uploadImageToStorage(
      widget.collectedData['cnicFrontImage'],
      'cnic_photos',
    );
    final cnicBackUrl = await _uploadImageToStorage(
      widget.collectedData['cnicBackImage'],
      'cnic_photos',
    );

    // Prepare data to save
    final Map<String, dynamic> dataToSave = {
      ...widget.collectedData,
      'dateOfBirth': formattedDOB,
      'cnicIssueDate': formattedCNICIssueDate,
      'cnicExpiryDate': formattedCNICExpiryDate,
      'profileImage': profileImageUrl,
      'cnicFrontImage': cnicFrontUrl,
      'cnicBackImage': cnicBackUrl,
      'submissionDate': submissionDate,
      'submissionTime': submissionTime,
      'citizenStatus': widget.collectedData['citizen_status'] ?? 'Not Provided',
    };

    // Submit data to Firestore
    await FirebaseFirestore.instance
        .collection('pending_voters')
        .doc(widget.collectedData['email'])
        .set(dataToSave);

    Navigator.pop(context); // Close the loading dialog
    showSuccessDialog(context, () {
      Navigator.of(context).pushNamedAndRemoveUntil('InfoPage', (route) => false);
    });
  } catch (e) {
    Navigator.pop(context); // Close the loading dialog
    _showErrorDialog('Failed to submit the application: $e');
  }
}


  Future<bool> _checkIfExists({required String email, required String cnic}) async {
    try {
      // Check in approved_voters collection
      QuerySnapshot approvedSnapshot = await FirebaseFirestore.instance
          .collection('approved_voters')
          .where('email', isEqualTo: email)
          .get();

      QuerySnapshot approvedCNICSnapshot = await FirebaseFirestore.instance
          .collection('approved_voters')
          .where('cnic', isEqualTo: cnic)
          .get();

      // Check in pending_voters collection
      QuerySnapshot pendingSnapshot = await FirebaseFirestore.instance
          .collection('pending_voters')
          .where('email', isEqualTo: email)
          .get();

      QuerySnapshot pendingCNICSnapshot = await FirebaseFirestore.instance
          .collection('pending_voters')
          .where('cnic', isEqualTo: cnic)
          .get();

 // Return true if any record exists
    return approvedSnapshot.docs.isNotEmpty ||
        approvedCNICSnapshot.docs.isNotEmpty ||
        pendingSnapshot.docs.isNotEmpty ||
        pendingCNICSnapshot.docs.isNotEmpty;
  } catch (e) {
    debugPrint('Error checking existence: $e');
    return false;
  }
  }

  Future<String> _uploadImageToStorage(dynamic image, String folder) async {
    if (image is File) {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${image.uri.pathSegments.last}';
      final ref = FirebaseStorage.instance.ref('$folder/$fileName');
      final uploadTask = ref.putFile(image);

      final snapshot = await uploadTask.whenComplete(() => {});
      return await snapshot.ref.getDownloadURL();
    } else if (image is String) {
      return image; // If it's already a URL, return as is
    } else {
      throw 'Invalid image format';
    }
  }

void _showErrorDialog(String message) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 0),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 250), 
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch, 
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Colors.red, 
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                ),
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: Icon(
                    Icons.sentiment_dissatisfied, 
                    size: 100,
                    color: Colors.white, 
                  ),
                ),
              ),
        
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                child: Column(
                  children: [
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Close the dialog
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red, // Red button
                        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                      child: const Text(
                        'OK',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white, // White text on button
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}


  String _formatDate(dynamic date) {
    if (date is DateTime) {
      return '${date.day.toString().padLeft(2, '0')}-${_getMonthName(date.month)}-${date.year}';
    }
    return 'N/A';
  }

  void _scrollToBottom() {
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(), // Close dialog on outside tap
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        insetPadding: const EdgeInsets.all(0),
        child: Stack(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTopBar(),
                Expanded(child: _buildContent()),
              ],
            ),
            if (_showDownArrow)
              Positioned(
                bottom: 10,
                left: MediaQuery.of(context).size.width / 2 - 10,
                child: MouseRegion(
                  onEnter: (_) {
                    setState(() {
                      _isHoveringDownArrow = true;
                    });
                  },
                  onExit: (_) {
                    setState(() {
                      _isHoveringDownArrow = false;
                    });
                  },
                  child: GestureDetector(
                    onTap: _scrollToBottom,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: _isHoveringDownArrow
                            ? const Color.fromARGB(255, 0, 0, 81)
                            : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color.fromARGB(255, 0, 0, 81),
                        ),
                      ),
                      child: Icon(
                        Icons.arrow_downward,
                        color: _isHoveringDownArrow
                            ? Colors.white
                            : const Color.fromARGB(255, 0, 0, 81),
                        size: 18,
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

  Widget _buildTopBar() {
    return Container(
      height: 50,
      decoration: const BoxDecoration(
        color: Color.fromARGB(255, 39, 39, 115), // Original purple background
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(0),
          topRight: Radius.circular(0),
        ),
      ),
      child: Stack(
        children: [
          Center(
            child: Text(
              'Voter Preview',
              style: const TextStyle(
                color: Colors.white, // Original white text
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
          ),
          Positioned(
            top: 1,
            left: 1,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${_countdown ~/ 60}:${(_countdown % 60).toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    color: Color.fromARGB(255, 0, 0, 81), // Countdown text color
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 1,
            right: 1,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _isHoveringCrossButton
                        ? const Color.fromARGB(255, 0, 0, 81)
                        : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color.fromARGB(255, 0, 0, 81)),
                  ),
                  child: Icon(
                    Icons.close,
                    color: _isHoveringCrossButton
                        ? Colors.white
                        : const Color.fromARGB(255, 0, 0, 81),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      controller: _scrollController,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPreviewRow('Full Name',
                '${widget.collectedData['firstName']} ${widget.collectedData['lastName']}'),
            _buildPreviewRow('Email', widget.collectedData['email']),
            _buildPreviewRow('Date of Birth',
                _formatDate(widget.collectedData['dateOfBirth'])),
            _buildPreviewRow('CNIC', widget.collectedData['cnic']),
            _buildPreviewRow('Contact Number', widget.collectedData['phone']),
            _buildPreviewRow('CNIC Issue Date',
                _formatDate(widget.collectedData['cnicIssueDate'])),
            _buildPreviewRow('CNIC Expiry Date',
                _formatDate(widget.collectedData['cnicExpiryDate'])),
            _buildPreviewRow('Gender', widget.collectedData['gender']),
            _buildPreviewRow('Province', widget.collectedData['province']),
            _buildPreviewRow('District', widget.collectedData['district']),
            _buildPreviewRow('City', widget.collectedData['city']),
            _buildPreviewRow('Current Address',
                widget.collectedData['currentAddress']),
            _buildPreviewRow('Permanent Address',
                widget.collectedData['permanentAddress']),
            _buildImageRow('Profile Photo', widget.collectedData['profileImage'],
                height: 120, width: 120),
            _buildImageRow('CNIC Front', widget.collectedData['cnicFrontImage'],
                height: 120, width: 250),
            _buildImageRow('CNIC Back', widget.collectedData['cnicBackImage'],
                height: 120, width: 250),

          // Show voter_registration data with custom names
          if (voterRegistrationData != null) ...[
            const SizedBox(height: 10),
            const Divider(thickness: 1),
            const Text('Voter Registration Details',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const Divider(thickness: 1),
            // Dynamically display fields with mapped labels
            for (var entry in voterRegistrationData!.entries)
              if (fieldNameMapping.containsKey(entry.key)) // Only mapped fields
                _buildPreviewRow(
                  fieldNameMapping[entry.key] ?? entry.key,
                  entry.value.toString(),
                ),
          ],

          // Add votingPreference below images
          _buildPreviewRow('Voting Preference', widget.collectedData['votingPreference']),
            _buildPreviewRow('Submission Date', submissionDate),
            _buildPreviewRow('Submission Time', submissionTime),
            const SizedBox(height: 10),
            Center(
              child: ElevatedButton(
                onPressed: _submitData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 0, 0, 81),
                  padding: const EdgeInsets.symmetric(
                      vertical: 12, horizontal: 80),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
                child: const Text(
                  'Submit',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10.0),
                  child: Text(
                    '$label:',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500, // Less boldness
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10), // Space between label and value
              Expanded(
                flex: 7,
                child: Text(
                  value?.toString() ?? 'N/A',
                  style: const TextStyle(
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const Divider(thickness: 0.5),
        ],
      ),
    );
  }

  Widget _buildImageRow(String label, dynamic imageFile,
      {required double height, required double width}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 10.0),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Container(
            height: height,
            width: width,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.black),
            ),
            child: imageFile != null
                ? (imageFile is File
                    ? Image.file(imageFile, fit: BoxFit.cover)
                    : Image.network(imageFile, fit: BoxFit.cover))
                : Container(
                    color: Colors.grey[300],
                    child: const Icon(Icons.image_not_supported, size: 40),
                  ),
          ),
          const Divider(thickness: 0.5),
        ],
      ),
    );
  }
}



// Loading Animation
void showLoadingDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset('assets/animations/loading.json', height: 100),
            const SizedBox(height: 10),
            const Text('Processing... Please wait.'),
          ],
        ),
      );
    },
  );
}

void showSuccessDialog(BuildContext context, VoidCallback onConfirm) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
         insetPadding: const EdgeInsets.symmetric(horizontal: 0),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 250), 
          child: Column(
            mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Colors.green, 
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                ),
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: Icon(
                    Icons.sentiment_satisfied, 
                    size: 100,
                    color: Colors.white, 
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
                child: Column(
                  children: [
                    const Text(
                      'Your application has been submitted successfully!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                    const Text(
                      'You can use your Email or Cnic as refrence id for tracking the Application',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: (){
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ElectionCommissionPage(),
                              ),
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green, // Green button
                        
                        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                      child: const Text(
                        'OK',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white, // White text on button
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showErrorDialog(BuildContext context, String message) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 0),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 250), 
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch, 
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                ),
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: Icon(
                    Icons.sentiment_dissatisfied, 
                    size: 100,
                    color: Colors.white, 
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
                child: Column(
                  children: [
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop(); 
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red, 
                        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                      child: const Text(
                        'OK',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white, // White text on button
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}


// Reusable Text Input Field
Widget buildTextField({
  required String label,
  required TextEditingController controller,
  required IconData icon,
  bool isReadOnly = false,
  bool isEnabled = true,
  String? Function(String?)? validator,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: TextFormField(
      controller: controller,
      readOnly: isReadOnly,
      enabled: isEnabled,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
      ),
      validator: validator,
    ),
  );
}

// Dropdown Field
Widget buildDropdown({
  required String label,
  required String? selectedValue,
  required List<String> options,
  required ValueChanged<String?> onChanged,
  String? Function(String?)? validator,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2.0),
    child: DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.arrow_drop_down),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
      ),
      value: selectedValue,
      items: options.map((String option) {
        return DropdownMenuItem<String>(
          value: option,
          child: Text(option),
        );
      }).toList(),
      onChanged: onChanged,
      validator: validator,
    ),
  );
}
bool validateCnic(String? value) {
  return value != null && value.isNotEmpty && value.length == 13 && RegExp(r'^[0-9]+$').hasMatch(value);
}

bool validatePhoneNumber(String? value) {
  return value != null && value.isNotEmpty && value.length == 11 && RegExp(r'^[0-9]+$').hasMatch(value);
}

bool validateEmail(String? email) {
  return email != null && email.isNotEmpty && RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
}

bool is18YearsOld(DateTime dob) {
  final today = DateTime.now();
  final age = today.year - dob.year;
  if (today.month < dob.month || (today.month == dob.month && today.day < dob.day)) {
    return age - 1 >= 18;
  }
  return age >= 18;
}
