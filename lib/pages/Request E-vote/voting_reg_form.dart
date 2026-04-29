import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp_project/pages/Request%20E-vote/preview_dialogue.dart';
import 'package:image_picker/image_picker.dart'; 
import 'dart:io'; 
import 'dart:async';
import 'package:intl/intl.dart'; 

class GeneralInformationPage extends StatefulWidget {
  final void Function(Map<String, dynamic>)? onNext;

  const GeneralInformationPage({Key? key, this.onNext}) : super(key: key);

  @override
  _GeneralInformationPageState createState() => _GeneralInformationPageState();
}

class _GeneralInformationPageState extends State<GeneralInformationPage> {
  final _formKey = GlobalKey<FormState>();

  File? _profileImage;
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _cnicController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  DateTime? _selectedDate;
  String? _gender;
  bool _showMessage = false;
  bool _dobError = false;
 

  @override
  void initState() {
    super.initState();
    _fetchUserEmail();
  }

  Future<void> _fetchUserEmail() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        setState(() {
          _emailController.text = user.email ?? '';
        });
      }
    } catch (e) {
      print('Error fetching user email: $e');
    }
  }

  Future<void> _pickImage(bool isChange) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
        _showMessage = true;
      });
      Future.delayed(const Duration(seconds: 5), () {
        setState(() {
          _showMessage = false;
        });
      });
    }
  }

  void _showPhotoOptionsDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Profile Photo'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo),
                title: const Text('View Photo'),
                onTap: () {
                  Navigator.of(context).pop();
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return Dialog(
                        child: Image.file(_profileImage!),
                      );
                    },
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Change Photo'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(true);
                },
              ),
            ],
          ),
        );
      },
    );
  }


  bool _is18YearsOld(DateTime dob) {
    final today = DateTime.now();
    final age = today.year - dob.year;
    if (today.month < dob.month || (today.month == dob.month && today.day < dob.day)) {
      return age - 1 >= 18;
    }
    return age >= 18;
  }
void _showUnderageDialog() {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              color: Color.fromARGB(255, 0, 0, 81),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: const [
                  Icon(Icons.warning, color: Colors.white, size: 50),
                  SizedBox(height: 8),
                  Text(
                    'Age Restriction',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            // Lower half with message and button
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'You must be at least 18 years old to register for voting.',
                    style: TextStyle(fontSize: 14, color: Colors.black),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromARGB(255, 0, 0, 81),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: const Text(
                      'OK',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

void _showProfileImageRequiredDialog() {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              color: Color.fromARGB(255, 0, 0, 81),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: const [
                  Icon(Icons.warning, color: Colors.white, size: 50),
                  SizedBox(height: 8),
                  Text(
                    'Profile Picture Required',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            // Lower half with message and button
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'Please upload your profile picture before proceeding.',
                    style: TextStyle(fontSize: 14, color: Colors.black),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:Color.fromARGB(255, 0, 0, 81),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: const Text(
                      'OK',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

Widget _buildProgressBar() {
    return Row(
      children: [
        _buildProgressStep('1', 'General Info', true),
        _buildProgressStep('2', 'CNIC Details', false),
        _buildProgressStep('3', 'Address', false),
      ],
    );
  }

  Widget _buildProgressStep(String step, String label, bool isActive) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 10.0,
            color: isActive ? Colors.blue : Colors.grey[300],
          ),
          const SizedBox(height: 4),
          Text(
            '$step. $label',
            style: TextStyle(
              color: isActive ? Colors.blue : Colors.grey,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildTextField(String label, TextEditingController controller, IconData icon,
      {FormFieldValidator<String>? validator, bool readOnly = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7.0),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon , size:24),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
        ),
        validator: validator,
      ),
    );
  }

  Widget _buildDatePicker() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                setState(() {
                  _selectedDate = picked;
                  _dobError = false;
                  if (!_is18YearsOld(picked)) {
                    _showUnderageDialog();
                    _selectedDate = null;
                  }
                });
              }
            },
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Date of Birth',
                prefixIcon: const Icon(Icons.calendar_today),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              child: Text(
                _selectedDate == null
                    ? 'Select your date of birth'
                    : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
              ),
            ),
          ),
          if (_dobError)
            const Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Text(
                'Date of Birth is required.',
                style: TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar:PreferredSize(
        preferredSize: const Size.fromHeight(190.0),
        child: AppBar(
          backgroundColor: const Color.fromARGB(255, 52, 0, 148),
          flexibleSpace: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'New Voter Registration',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lightbulb_outline, color: Colors.yellow[700], size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Things you should know!',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.yellow[700],
                      ),
                    ),
                  ],
                ),
                const Divider(color: Colors.white, thickness: 1),
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Ensure all your personal details are accurate before proceeding to the next step.',
                              style: TextStyle(fontSize: 11, color: Colors.white),
                              textAlign: TextAlign.justify,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Make sure your CNIC and contact information is up-to-date.',
                              style: TextStyle(fontSize: 11, color: Colors.white),
                              textAlign: TextAlign.justify,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  
                ),
              ],
            ),
            
          ),
           automaticallyImplyLeading: false,
        ),
      ),
      body: Column(
  children: [
    Padding(
      padding: const EdgeInsets.all(6.0),
      child: _buildProgressBar(),
    ),
    Expanded(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(8.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: () {
                  if (_profileImage == null) {
                    _pickImage(false);
                  } else {
                    _showPhotoOptionsDialog();
                  }
                },
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black, width: 2),
                        borderRadius: BorderRadius.circular(16),
                        color: Colors.grey[300],
                      ),
                      child: _profileImage != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.file(_profileImage!, fit: BoxFit.cover),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.add_a_photo, color: Colors.red, size:24 ),
                                SizedBox(height: 6),
                                Text(
                                  'Tap to upload your photo',
                                  style: TextStyle(color: Colors.black, fontSize: 12),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                    ),
                    if (_profileImage != null)
                      Positioned(
                        bottom: 5,
                        right: 5,
                        child: GestureDetector(
                          onTap: () => _pickImage(true),
                          child: const CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.white,
                            child: Icon(Icons.camera_alt, size: 12, color: Colors.black),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (_showMessage)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 2.0),
                  child: Text(
                    'Profile photo updated successfully!',
                    style: TextStyle(color: Colors.green),
                  ),
                ),
                
              const SizedBox(height: 6),
              _buildTextField(
                'First Name',
                _firstNameController,
                Icons.person,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'First name is required.';
                  } else if (!RegExp(r'^[A-Za-z\s]+$').hasMatch(value)) {
                    return 'First name can only contain alphabets and spaces.';
                  } else if (value.replaceAll(' ', '').length < 3) {
                    return 'Last name must contain at least 3 alphabets.';
                  }
                  return null;
                },
              ),
              _buildTextField(
                'Last Name',
                _lastNameController,
                Icons.person,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Last name is required.';
                  } else if (!RegExp(r'^[A-Za-z\s]+$').hasMatch(value)) {
                    return 'Last name can only contain alphabets and spaces.';
                  } else if (value.replaceAll(' ', '').length < 3) {
                    return 'Last name must contain at least 3 alphabets.';
                  }
                  return null;
                },
              ),
              _buildTextField(
                'CNIC',
                _cnicController,
                Icons.credit_card,
                validator: (value) {
                  if (value == null || value.length != 13 || !RegExp(r'^[0-9]+$').hasMatch(value)) {
                    return 'CNIC must be 13 digits long and numeric.';
                  }
                  return null;
                },
              ),
              _buildTextField(
                'Contact Number',
                _phoneController,
                Icons.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Contact number is required.';
                  } else if (value.length < 11 || !RegExp(r'^[0-9]+$').hasMatch(value)) {
                    return 'Contact number must be at least 11 digits and numeric.';
                  }
                  return null;
                },
              ),
              _buildTextField(
                'Email',
                _emailController,
                Icons.email,
                readOnly: true,
              ),
              _buildDatePicker(),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Select Gender',
                  prefixIcon: const Icon(Icons.transgender),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
                ),
                value: _gender,
                items: ['Male', 'Female'].map((String gender) {
                  return DropdownMenuItem<String>(
                    value: gender,
                    child: Text(gender),
                  );
                }).toList(),
                onChanged: (String? value) {
                  setState(() {
                    _gender = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Gender is required.';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
    ),
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: screenWidth * 0.2,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: const EdgeInsets.all(18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            ),
          ),
          SizedBox(
            width: screenWidth * 0.7,
            child: ElevatedButton(
              onPressed: () {
                if (_profileImage == null) {
                  _showProfileImageRequiredDialog();
                  return;
                }
                final pageData = {
                  'profileImage': _profileImage,
                  'firstName': _firstNameController.text,
                  'lastName': _lastNameController.text,
                  'cnic': _cnicController.text,
                  'phone': _phoneController.text,
                  'email': _emailController.text,
                  'dateOfBirth': _selectedDate,
                  'gender': _gender,
                };
                if (_formKey.currentState!.validate() && _selectedDate != null) {
                  if (widget.onNext != null) {
                    widget.onNext!(pageData);
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CnicDetailsPage(generalInfo: pageData),
                    ),
                  );
                } else {
                  if (_selectedDate == null) {
                    setState(() {
                      _dobError = true;
                    });
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 52, 0, 148),
                padding: const EdgeInsets.all(18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Next',
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          )
        ],
      ),
    ),
  ],
      ),
    );
  }
}



class CnicDetailsPage extends StatefulWidget {
  final Map<String, dynamic> generalInfo;

  const CnicDetailsPage({Key? key, required this.generalInfo}) : super(key: key);

  @override
  _CnicDetailsPageState createState() => _CnicDetailsPageState();
}

class _CnicDetailsPageState extends State<CnicDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  File? _cnicFrontImage;
  File? _cnicBackImage;
  DateTime? _cnicIssueDate;
  DateTime? _cnicExpiryDate;

  Future<void> _pickImage(String type) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        if (type == 'cnicFront') {
          _cnicFrontImage = File(pickedFile.path);
        } else if (type == 'cnicBack') {
          _cnicBackImage = File(pickedFile.path);
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$type image selected!')),
        );
      });
    }
  }

 void _showMissingDialog(String message) {
  showDialog(
    context: context,
    builder: (context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Upper half with background color
            Container(
              width: double.infinity,
              color: Color.fromARGB(255, 0, 0, 81),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: const [
                  Icon(Icons.warning, color: Colors.white, size: 50),
                  SizedBox(height: 8),
                  Text(
                    'Incomplete Details',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            // Lower half with message and button
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    message,
                    style: const TextStyle(fontSize: 14, color: Colors.black),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromARGB(255, 0, 0, 81),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: const Text(
                      'OK',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

void _showInvalidCnicGapDialog() {
  showDialog(
    context: context,
    builder: (context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Upper half with background color
            Container(
              width: double.infinity,
              color: Color.fromARGB(255, 0, 0, 81),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: const [
                  Icon(Icons.warning, color: Colors.white, size: 50),
                  SizedBox(height: 8),
                  Text(
                    'Incorrect Details',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            // Lower half with message and button
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'CNIC Issue Date and Expiry Date must have a gap of around 10 years. Please insert correct details.',
                    style: TextStyle(fontSize: 14, color: Colors.black),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromARGB(255, 0, 0, 81),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: const Text(
                      'OK',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}


  Widget _buildProgressBar() {
    return Row(
      children: [
        _buildProgressStep('1', 'General Info', true),
        _buildProgressStep('2', 'CNIC Details', true),
        _buildProgressStep('3', 'Address', false),
      ],
    );
  }

  Widget _buildProgressStep(String step, String label, bool isActive) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 10.0,
            color: isActive ? Colors.blue : Colors.grey[300],
          ),
          const SizedBox(height: 4),
          Text(
            '$step. $label',
            style: TextStyle(
              color: isActive ? Colors.blue : Colors.grey,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageUploadSection(String label, String type, File? imageFile) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Stack(
            children: [
              GestureDetector(
                onTap: () {
                  if (imageFile == null) {
                    _pickImage(type); // Directly upload if no image
                  } else {
                    // Show options if the image is uploaded
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                leading: const Icon(Icons.remove_red_eye, color: Colors.blue),
                                title: const Text('View Photo'),
                                onTap: () {
                                  Navigator.pop(context);
                                  showDialog(
                                    context: context,
                                    builder: (_) => Dialog(
                                      child: Image.file(imageFile),
                                    ),
                                  );
                                },
                              ),
                              ListTile(
                                leading: const Icon(Icons.camera_alt, color: Colors.green),
                                title: const Text('Change Photo'),
                                onTap: () {
                                  Navigator.pop(context);
                                  _pickImage(type); // Allow selecting a new image
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  }
                },
                child: Container(
                  width: 400,
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black, width: 1),
                    borderRadius: BorderRadius.circular(4),
                    color: Colors.grey[300],
                  ),
                  child: imageFile != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Image.file(imageFile, fit: BoxFit.cover),
                        )
                      : const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo, color: Colors.red),
                              Text('Tap to upload', style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        ),
                ),
              ),
              if (imageFile != null)
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () {
                      _pickImage(type); // Directly change photo
                    },
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt, color: Colors.blue, size: 24),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker(String label, DateTime? selectedDate, ValueChanged<DateTime?> onDateSelected,
      {bool isError = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: InkWell(
            onTap: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(1900),
                lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
              );
              if (picked != null) {
                onDateSelected(picked);
              }
            },
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: label,
                prefixIcon: const Icon(Icons.calendar_today),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              child: Text(
                selectedDate == null
                    ? 'Select $label'
                    : '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
              ),
            ),
          ),
        ),
        if (isError)
          const Padding(
            padding: EdgeInsets.only(top: 4.0),
            child: Text(
              'This field is required',
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }

  bool _validateCnicDates() {
    if (_cnicIssueDate == null || _cnicExpiryDate == null) return false;
    final difference = _cnicExpiryDate!.difference(_cnicIssueDate!).inDays / 365;
    return difference >= 9.5;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(190.0),
        child: AppBar(
          backgroundColor: const Color.fromARGB(255, 52, 0, 148),
          flexibleSpace: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'New Voter Registration',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lightbulb_outline, color: Colors.yellow[700], size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Things you should know!',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.yellow[700],
                      ),
                    ),
                  ],
                ),
                const Divider(color: Colors.white, thickness: 1),
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Ensure all your personal details are accurate before proceeding to the next step.',
                              style: TextStyle(fontSize: 11, color: Colors.white),
                              textAlign: TextAlign.justify,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Make sure your CNIC and contact information is up-to-date.',
                              style: TextStyle(fontSize: 11, color: Colors.white),
                              textAlign: TextAlign.justify,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  
                ),
              ],
            ),
            
          ),
           automaticallyImplyLeading: false,
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(6.0),
            child: _buildProgressBar(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildImageUploadSection('Upload CNIC Front', 'cnicFront', _cnicFrontImage),
                    const Divider(color: Colors.black, thickness: 1),
                    _buildImageUploadSection('Upload CNIC Back', 'cnicBack', _cnicBackImage),
                    const Divider(color: Colors.black, thickness: 1),
                    _buildDatePicker(
                      'CNIC Issue Date',
                      _cnicIssueDate,
                      (date) {
                        setState(() {
                          _cnicIssueDate = date;
                        });
                      },
                      isError: _cnicIssueDate == null,
                    ),
                    const Divider(color: Colors.black, thickness: 1),
                    _buildDatePicker(
                      'CNIC Expiry Date',
                      _cnicExpiryDate,
                      (date) {
                        setState(() {
                          _cnicExpiryDate = date;
                        });
                      },
                      isError: _cnicExpiryDate == null,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: screenWidth * 0.2,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.all(18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                  ),
                ),
                SizedBox(
                  width: screenWidth * 0.7,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        if (_cnicFrontImage == null || _cnicBackImage == null) {
                          _showMissingDialog('Please upload both CNIC images.');
                          return;
                        }
                        if (_cnicIssueDate == null || _cnicExpiryDate == null) {
                          _showMissingDialog('Please select both CNIC issue and expiry dates.');
                          return;
                        }
                        if (!_validateCnicDates()) {
                          _showInvalidCnicGapDialog();
                          return;
                        }

                        final cnicDetails = {
                          'cnicFrontImage': _cnicFrontImage,
                          'cnicBackImage': _cnicBackImage,
                          'cnicIssueDate': _cnicIssueDate,
                          'cnicExpiryDate': _cnicExpiryDate,
                        };
                        final completeData = {...widget.generalInfo, ...cnicDetails};

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddressDetailsPage(data: completeData),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 52, 0, 148),
                      padding: const EdgeInsets.all(18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Next',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}



class AddressDetailsPage extends StatefulWidget {
  final Map<String, dynamic> data;

  const AddressDetailsPage({Key? key, required this.data}) : super(key: key);

  @override
  _AddressDetailsPageState createState() => _AddressDetailsPageState();
}

class _AddressDetailsPageState extends State<AddressDetailsPage> {
  final _formKey = GlobalKey<FormState>();

  String? _selectedProvince;
  String? _selectedDistrict;
  String? _selectedCity;
  String? _selectedCountry = 'Pakistan';
  bool _sameAsAbove = false;

  bool _isPermanentSelected = false;
  bool _isTemporarySelected = false;

  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _permanentAddressController = TextEditingController();
  final TextEditingController _customInputController = TextEditingController();

  final Map<String, List<String>> _districts = {
    'Punjab': ['Lahore', 'Faisalabad', 'Multan', 'Rawalpindi'],
    'Sindh': ['Karachi', 'Hyderabad', 'Sukkur', 'Larkana'],
    'KPK': ['Peshawar', 'Abbottabad', 'Mardan', 'Swat'],
    'Balochistan': ['Quetta', 'Gwadar', 'Khuzdar', 'Sibi'],
    'Islamabad (Capital)': ['Islamabad'],
  };

  Widget _buildProgressBar() {
    return Row(
      children: [
        _buildProgressStep('1', 'General Info', true),
        _buildProgressStep('2', 'CNIC Details', true),
        _buildProgressStep('3', 'Address', true),
      ],
    );
  }

  Widget _buildProgressStep(String step, String label, bool isActive) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 10.0,
            color: isActive ? Colors.blue : Colors.grey[300],
          ),
          const SizedBox(height: 4),
          Text(
            '$step. $label',
            style: TextStyle(
              color: isActive ? Colors.blue : Colors.grey,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? selectedValue,
    required List<String> options,
    required ValueChanged<String?> onChanged,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),
        value: selectedValue,
        items: [
          DropdownMenuItem(value: null, child: Text('Select $label')),
          ...options.map((String option) {
            return DropdownMenuItem<String>(
              value: option,
              child: Text(option),
            );
          }).toList(),
          DropdownMenuItem(
            value: 'add',
            child: Row(
              children: [
                const Icon(Icons.add, color: Colors.blue),
                const SizedBox(width: 5),
                const Text('Add Another'),
              ],
            ),
          ),
        ],
        onChanged: (value) {
          if (value == 'add') {
            _showAddAnotherDialog(label, options, onChanged);
          } else {
            onChanged(value);
          }
        },
        validator: (value) => value == null ? 'Please select $label' : null,
      ),
    );
  }

  void _showAddAnotherDialog(String label, List<String> options, ValueChanged<String?> onChanged) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Add Another $label'),
          content: TextFormField(
            controller: _customInputController,
            decoration: InputDecoration(
              labelText: 'Enter $label',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final customInput = _customInputController.text.trim();
                if (customInput.isNotEmpty && !options.contains(customInput)) {
                  setState(() {
                    options.add(customInput); // Add new option to the list
                  });
                  onChanged(customInput); // Automatically select the new option
                }
                _customInputController.clear();
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSameAsAboveCheckbox() {
    return Row(
      children: [
        Checkbox(
          value: _sameAsAbove,
          onChanged: (value) {
            setState(() {
              _sameAsAbove = value!;
              if (_sameAsAbove) {
                _permanentAddressController.text = _addressController.text;
              } else {
                _permanentAddressController.clear();
              }
            });
          },
        ),
        const Text("Same as current address"),
      ],
    );
  }

  Widget _buildVotingAddressSelection() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey, width: 1),
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Checkbox(
                  value: _isPermanentSelected,
                  onChanged: (value) {
                    setState(() {
                      _isPermanentSelected = value!;
                      if (_isPermanentSelected) _isTemporarySelected = false;
                    });
                  },
                ),
                const Expanded(
                  child: Text("I want to cast vote from Permanent Address"),
                ),
              ],
            ),
            Row(
              children: [
                Checkbox(
                  value: _isTemporarySelected,
                  onChanged: (value) {
                    setState(() {
                      _isTemporarySelected = value!;
                      if (_isTemporarySelected) _isPermanentSelected = false;
                    });
                  },
                ),
                const Expanded(
                  child: Text("I want to cast vote from Temporary Address"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar:PreferredSize(
        preferredSize: const Size.fromHeight(180.0),
        child: AppBar(
          backgroundColor: const Color.fromARGB(255, 52, 0, 148),
          flexibleSpace: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'New Voter Registration',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lightbulb_outline, color: Colors.yellow[700], size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Things you should know!',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.yellow[700],
                      ),
                    ),
                  ],
                ),
                const Divider(color: Colors.white, thickness: 1),
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Ensure all your personal details are accurate before proceeding to the next step.',
                              style: TextStyle(fontSize: 11, color: Colors.white),
                              textAlign: TextAlign.justify,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Make sure your Address Information is up-to-date as it is crucial for Halqa Number Allotment.',
                              style: TextStyle(fontSize: 11, color: Colors.white),
                              textAlign: TextAlign.justify,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  
                ),
              ],
            ),
            
          ),
           automaticallyImplyLeading: false,
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(6.0),
            child: _buildProgressBar(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(8.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _addressController,
                      decoration: const InputDecoration(
                        labelText: 'Current Address',
                        prefixIcon: Icon(Icons.home),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty || value.length < 10) {
                          return 'Please provide at least 10 characters.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildSameAsAboveCheckbox(),
                    TextFormField(
                      controller: _permanentAddressController,
                      decoration: const InputDecoration(
                        labelText: 'Permanent Address',
                        prefixIcon: Icon(Icons.location_city),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty || value.length < 10) {
                          return 'Please provide at least 10 characters.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildDropdown(
                      label: 'Province',
                      selectedValue: _selectedProvince,
                      options: _districts.keys.toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedProvince = value;
                          _selectedDistrict = null;
                          _selectedCity = null;
                        });
                      },
                      icon: Icons.map,
                    ),
                    const SizedBox(height: 0),
                    if (_selectedProvince != null)
                      _buildDropdown(
                        label: 'District',
                        selectedValue: _selectedDistrict,
                        options: _districts[_selectedProvince!]!,
                        onChanged: (value) {
                          setState(() {
                            _selectedDistrict = value;
                            _selectedCity = null;
                          });
                        },
                        icon: Icons.location_city,
                      ),
                    const SizedBox(height: 0),
                    if (_selectedDistrict != null)
                      _buildDropdown(
                        label: 'City',
                        selectedValue: _selectedCity,
                        options: _districts[_selectedProvince!]!,
                        onChanged: (value) {
                          setState(() {
                            _selectedCity = value;
                          });
                        },
                        icon: Icons.place,
                      ),
                    const SizedBox(height: 8),
                    _buildVotingAddressSelection(),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: screenWidth * 0.2,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.all(18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                  ),
                ),
                SizedBox(
                  width: screenWidth * 0.7,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        final Map<String, dynamic> combinedData = {
                          ...widget.data,
                          'currentAddress': _addressController.text,
                          'permanentAddress': _permanentAddressController.text,
                          'province': _selectedProvince,
                          'district': _selectedDistrict,
                          'city': _selectedCity,
                          'votingPreference': _isPermanentSelected
                              ? 'Permanent Address'
                              : _isTemporarySelected
                                  ? 'Temporary Address'
                                  : null,
                        };

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DeclarationPage(collectedData: combinedData),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 52, 0, 148),
                      padding: const EdgeInsets.all(18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Next',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}




class DeclarationPage extends StatelessWidget {
  final Map<String, dynamic> collectedData; // Collected data from previous pages

  const DeclarationPage({Key? key, required this.collectedData}) : super(key: key);

  /// Format DateTime to String for Display
  String _calculate18YearDate(DateTime? dateOfBirth) {
    if (dateOfBirth == null) return 'N/A';
    DateTime turning18Date = DateTime(
      dateOfBirth.year + 18,
      dateOfBirth.month,
      dateOfBirth.day,
    );
    final DateFormat formatter = DateFormat('dd/MM/yyyy');
    return formatter.format(turning18Date); // Format the turning 18 date
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70.0),
        child: AppBar(
          automaticallyImplyLeading: false, // Removed Back Icon
          backgroundColor: const Color.fromARGB(255, 52, 0, 148),
          flexibleSpace: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'New Voter Registration',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Declaration',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 255, 249, 226),
                        border: Border.all(color: Colors.grey, width: 1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'I, hereby declare to the best of\n my Knowledge and belief -',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.justify,
                          ),
                          const SizedBox(height: 16),
                          _buildDeclarationPoint(
                              'I am a citizen of Pakistan *', Colors.green),
                          const SizedBox(height: 12),
                          _buildDeclarationPoint(
                              'I am an ordinary resident at the given address',
                              Colors.green),
                          const SizedBox(height: 16),
                          const Text(
                            'Since *',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          TextFormField(
                            readOnly: true,
                            decoration: InputDecoration(
                              labelText: '',
                              prefixIcon: const Icon(Icons.eighteen_up_rating ,
                                  size:50,
                                  color: Color.fromARGB(255, 18, 5, 117)),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(0.0),
                              ),
                            ),
                            initialValue:
                                _calculate18YearDate(collectedData['dateOfBirth']),
                          ),
                          const SizedBox(height: 12),
                          _buildDeclarationPoint(
                              'I have not applied for the inclusion of my name in the electoral roll for any other constituency.',
                              Colors.green),
                          const SizedBox(height: 8),
                          _buildDeclarationPoint(
                              'My name has not already been included in the electoral roll for this or any other Assembly/Parliamentary constituency.',
                              Colors.green),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'General Declaration',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'All information given in the application is true and I am aware that making a statement or declaration which is false and which I know or believe to be false or do not believe to be true, is punishable under Section 31 of Representation of the People Act, 1950 (43 of 1950).',
                      style: TextStyle(fontSize: 14,  fontWeight:FontWeight.w400,),
                      textAlign: TextAlign.justify,
                    ),
                    const SizedBox(height: 18),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: screenWidth * 0.20,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.all(18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                    ),
                  ),
                  SizedBox(
                    width: screenWidth * 0.70,
                    child: ElevatedButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (BuildContext context) {
                            return Dialog(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4.0),
                              ),
                              insetPadding: const EdgeInsets.symmetric(
                                  horizontal: 30.0, vertical: 24.0),
                              child: PreviewPage(collectedData: collectedData),
                            );
                          },
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 52, 0, 148),
                        padding: const EdgeInsets.all(18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Next',
                        style: TextStyle(fontSize: 16, color: Colors.white),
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
  }

  /// Helper method to create declaration points with an icon
  Widget _buildDeclarationPoint(String text, Color iconColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.check_circle, color: iconColor, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14),
            textAlign: TextAlign.justify,
          ),
        ),
      ],
    );
  }
}
