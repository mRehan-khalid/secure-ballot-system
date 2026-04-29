import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class InsertCandidateDetailsPage extends StatefulWidget {
  @override
  _InsertCandidateDetailsPageState createState() =>
      _InsertCandidateDetailsPageState();
}

class _InsertCandidateDetailsPageState
    extends State<InsertCandidateDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController candidateNameController = TextEditingController();

  String? selectedSeatType = 'Select Seat Type';
  String? selectedProvince = 'Select Province';
  String? selectedHalqa = 'Select Halqa';
  String? selectedParty = 'Select Party';
  File? candidatePhoto;
  final picker = ImagePicker();

  List<String> seatTypes = ['Select Seat Type', 'National Assembly', 'Provincial Assembly'];
  List<String> provinces = [
    'Select Province',
    'Punjab',
    'Sindh',
    'Khyber Pakhtunkhwa',
    'Balochistan',
    'Islamabad (Federal Capital)'
  ];
  List<String> halqas = ['Select Halqa'];
  List<String> parties = [
    'Select Party',
    'Pakistan Tehreek-e-Insaf (PTI)',
    'Pakistan Muslim League-N (PML-N)',
    'Pakistan Peoples Party (PPP)',
    'Muttahida Qaumi Movement (MQM)',
    'Awami National Party (ANP)',
    'Jamiat Ulema-e-Islam (F)',
    'Tehreek-e-Labbaik Pakistan (TLP)',
    'Balochistan Awami Party (BAP)',
    'Jamaat-e-Islami (JI)',
  ];

  bool isSubmitting = false;
  String submissionError = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Insert Candidate Details'),
        backgroundColor: const Color.fromARGB(255, 0, 0, 81),
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDropdown('Select Seat Type', selectedSeatType, seatTypes,
                  (value) {
                setState(() {
                  selectedSeatType = value;
                  _resetDependentFields();
                });
              }),
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: _buildDropdown(
                      'Select Province',
                      selectedProvince,
                      provinces,
                      (value) {
                        setState(() {
                          selectedProvince = value;
                          _fetchHalqas(value!);
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    flex: 1,
                    child: _buildDropdown(
                      'Select Halqa',
                      selectedHalqa,
                      halqas,
                      (value) {
                        setState(() {
                          selectedHalqa = value;
                        });
                      },
                    ),
                  ),
                ],
              ),
              _buildDropdown('Select Party', selectedParty, parties, (value) {
                setState(() {
                  selectedParty = value;
                });
              }),
              _buildCandidateNameField(),
              _buildPhotoPicker(),
              const SizedBox(height: 20),
              if (isSubmitting)
                const LinearProgressIndicator(minHeight: 5)
              else
                _buildSubmitButton(),
              if (submissionError.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    submissionError,
                    style: const TextStyle(color: Colors.red, fontSize: 14),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(
      String label, String? currentValue, List<String> items, ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        value: currentValue,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        ),
        items: items.map((item) {
          return DropdownMenuItem(
            value: item,
            child: Text(item, style: const TextStyle(fontSize: 14)), // Reduced font size
          );
        }).toList(),
        onChanged: onChanged,
        validator: (value) =>
            value == null || value.startsWith('Select') ? 'Please select a valid $label' : null,
      ),
    );
  }

  Widget _buildCandidateNameField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: candidateNameController,
        decoration: const InputDecoration(
          labelText: 'Candidate Name',
          border: OutlineInputBorder(),
        ),
        validator: (value) => value == null || value.isEmpty ? 'Please enter the candidate name' : null,
      ),
    );
  }

  Widget _buildPhotoPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Candidate Photo', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            if (candidatePhoto == null) {
              _pickImageDirectly();
            } else {
              _showImageOptions();
            }
          },
          child: Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              image: candidatePhoto != null
                  ? DecorationImage(
                      image: FileImage(candidatePhoto!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: candidatePhoto == null
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt, size: 40, color: Colors.grey),
                        Text('Tap to upload Candidate Photo',
                            style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  )
                : Stack(
                    children: [
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: _pickImageDirectly,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.5),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  void _showImageOptions() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Candidate Photo Options'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.visibility),
                title: const Text('View Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _viewImage();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Change Photo'),
                onTap: () async {
                  Navigator.pop(context);
                  _pickImageDirectly();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _viewImage() {
    if (candidatePhoto != null) {
      showDialog(
        context: context,
        builder: (context) {
          return Dialog(
            child: Image.file(candidatePhoto!),
          );
        },
      );
    }
  }

  Future<void> _pickImageDirectly() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        candidatePhoto = File(pickedFile.path);
      });
    }
  }

  Widget _buildSubmitButton() {
    return ElevatedButton.icon(
      onPressed: _submitCandidate,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color.fromARGB(255, 0, 0, 81),
        minimumSize: const Size(double.infinity, 50),
      ),
      icon: const Icon(Icons.send, color: Colors.white),
      label: const Text('Submit Candidate Details', style: TextStyle(color: Colors.white)),
    );
  }

  Future<void> _submitCandidate() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isSubmitting = true;
      submissionError = '';
    });

    try {
      final collection = selectedSeatType == 'National Assembly'
          ? 'candidates_NA'
          : 'candidates_PA';

      final existingCandidates = await FirebaseFirestore.instance
          .collection(collection)
          .where('halqa', isEqualTo: selectedHalqa)
          .where('party', isEqualTo: selectedParty)
          .get();

      if (existingCandidates.docs.isNotEmpty) {
        throw Exception('Candidate for this party and halqa already exists.');
      }

      String? photoUrl;
      if (candidatePhoto != null) {
        photoUrl = await _uploadImage(candidatePhoto!, 'candidatePhoto');
      }

      await FirebaseFirestore.instance.collection(collection).add({
        'seatType': selectedSeatType,
        'province': selectedProvince,
        'halqa': selectedHalqa,
        'party': selectedParty,
        'candidateName': candidateNameController.text,
        'photoUrl': photoUrl,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Candidate details submitted successfully!')),
      );

      _resetForm();
    } catch (e) {
      setState(() {
        submissionError = e.toString();
      });
    } finally {
      setState(() {
        isSubmitting = false;
      });
    }
  }

  Future<String> _uploadImage(File image, String type) async {
    final storageRef = FirebaseStorage.instance
        .ref()
        .child('candidate_images/${type}_${image.path.split('/').last}');
    await storageRef.putFile(image);
    return await storageRef.getDownloadURL();
  }

  void _resetDependentFields() {
    setState(() {
      selectedProvince = 'Select Province';
      halqas = ['Select Halqa'];
      selectedHalqa = 'Select Halqa';
    });
  }

  void _resetForm() {
    setState(() {
      candidateNameController.clear(); // Reset name field
      candidatePhoto = null;
      selectedParty = 'Select Party';
    });
  }

  void _fetchHalqas(String province) {
    if (selectedSeatType == 'National Assembly') {
      switch (province) {
        case 'Punjab':
          halqas = [
            'Select Halqa',
            'NA-125 Lahore',
            'NA-123 Lahore',
            'NA-62 Rawalpindi',
            'NA-64 Sargodha',
            'NA-72 Gujranwala',
            'NA-81 Faisalabad',
          ];
          break;
        case 'Sindh':
          halqas = [
            'Select Halqa',
            'NA-247 Karachi South',
            'NA-239 Karachi West',
            'NA-214 Nawabshah',
            'NA-221 Tharparkar',
          ];
          break;
        case 'Khyber Pakhtunkhwa':
          halqas = [
            'Select Halqa',
            'NA-31 Peshawar',
            'NA-28 Mardan',
            'NA-33 Kohat',
            'NA-45 Kurram',
          ];
          break;
        case 'Balochistan':
          halqas = [
            'Select Halqa',
            'NA-264 Quetta',
            'NA-272 Gwadar',
            'NA-260 Mastung',
            'NA-265 Ziarat',
          ];
          break;
        case 'Islamabad (Federal Capital)':
          halqas = ['Select Halqa', 'NA-53 Islamabad I', 'NA-54 Islamabad II'];
          break;
      }
    } else if (selectedSeatType == 'Provincial Assembly') {
      switch (province) {
        case 'Punjab':
          halqas = [
            'Select Halqa',
            'PP-1 Rawalpindi',
            'PP-3 Rawalpindi',
            'PP-8 Gujranwala',
            'PP-10 Faisalabad',
            'PP-17 Multan',
          ];
          break;
        case 'Sindh':
          halqas = [
            'Select Halqa',
            'PS-1 Karachi South',
            'PS-9 Karachi West',
            'PS-22 Nawabshah',
            'PS-24 Tharparkar',
          ];
          break;
        case 'Khyber Pakhtunkhwa':
          halqas = [
            'Select Halqa',
            'PK-31 Peshawar',
            'PK-28 Mardan',
            'PK-35 Kohat',
            'PK-45 Kurram',
          ];
          break;
        case 'Balochistan':
          halqas = [
            'Select Halqa',
            'PB-28 Quetta',
            'PB-47 Gwadar',
            'PB-30 Mastung',
            'PB-35 Ziarat',
          ];
          break;
        case 'Islamabad (Federal Capital)':
          halqas = ['Select Halqa', 'PB-1 Islamabad'];
          break;
      }
    }
  }
}
