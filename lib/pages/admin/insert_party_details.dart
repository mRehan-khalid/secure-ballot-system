import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class InsertPartyDetailsPage extends StatefulWidget {
  @override
  _InsertPartyDetailsPageState createState() => _InsertPartyDetailsPageState();
}

class _InsertPartyDetailsPageState extends State<InsertPartyDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  String? selectedPartyName = 'Select Party'; // Default value
  String? selectedPartySymbol = 'Select Symbol'; // Default value
  File? partyFlagImage;
  File? partySymbolImage;
  final picker = ImagePicker();

  List<String> partyNames = [
    'Select Party', // Initial value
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

  List<String> partySymbols = [
    'Select Symbol', // Initial value
    'Bat',
    'Tiger',
    'Arrow',
    'Kite',
    'Lantern',
    'Book',
    'Crane',
    'Cow',
    'Scale',
  ];

  bool symbolAllottedWarning = false;
  bool isSubmitting = false;
  double progressValue = 0.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Insert Party Details'),
        backgroundColor: Color.fromARGB(255, 0, 0, 81),
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(color: Colors.white, fontSize: 20),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildPartyDropdown(),
              _buildImagePicker(
                'Upload Party Flag (Rectangular)',
                (file) {
                  setState(() {
                    partyFlagImage = file;
                  });
                },
                partyFlagImage != null,
                isSquare: false,
              ),
              _buildSymbolDropdown(),
              if (symbolAllottedWarning)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    'This symbol has been allotted to another party. Try allotting a different symbol.',
                    style: TextStyle(color: Colors.red, fontSize: 14),
                  ),
                ),
              _buildImagePicker(
                'Upload Party Symbol (Square)',
                (file) {
                  setState(() {
                    partySymbolImage = file;
                  });
                },
                partySymbolImage != null,
                isSquare: true,
              ),
              SizedBox(height: 20),
              if (isSubmitting)
                LinearProgressIndicator(
                  value: progressValue,
                  minHeight: 5,
                )
              else
                _buildSubmitButton(width: double.infinity, height: 50),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPartyDropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        value: selectedPartyName,
        decoration: InputDecoration(
          labelText: 'Select Party',
          border: OutlineInputBorder(),
        ),
        items: [
          ...partyNames.map((party) {
            return DropdownMenuItem(
              value: party,
              child: Text(party),
            );
          }).toList(),
          DropdownMenuItem(
            value: 'add_new_party',
            child: Row(
              children: [
                Icon(Icons.add, color: Colors.green),
                SizedBox(width: 8),
                Text('Add Another Party'),
              ],
            ),
          ),
        ],
        onChanged: (value) {
          if (value == 'add_new_party') {
            _addNewPartyDialog();
          } else {
            setState(() {
              selectedPartyName = value;
            });
          }
        },
        validator: (value) => value == null || value == 'Select Party'
            ? 'Please select a valid party'
            : null,
      ),
    );
  }

  Widget _buildSymbolDropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        value: selectedPartySymbol,
        decoration: InputDecoration(
          labelText: 'Select Party Symbol',
          border: OutlineInputBorder(),
        ),
        items: [
          ...partySymbols.map((symbol) {
            return DropdownMenuItem(
              value: symbol,
              child: Text(symbol),
            );
          }).toList(),
          DropdownMenuItem(
            value: 'add_new_symbol',
            child: Row(
              children: [
                Icon(Icons.add, color: Colors.green),
                SizedBox(width: 8),
                Text('Add Another Symbol'),
              ],
            ),
          ),
        ],
        onChanged: (value) {
          if (value == 'add_new_symbol') {
            _addNewSymbolDialog();
          } else {
            setState(() {
              selectedPartySymbol = value;
            });
            if (value != null && value != 'Select Symbol') {
              _checkSymbolAllotment(value);
            }
          }
        },
        validator: (value) => value == null || value == 'Select Symbol'
            ? 'Please select a valid symbol'
            : null,
      ),
    );
  }

  Widget _buildImagePicker(String label, Function(File?) onPicked,
      bool isSelected, {required bool isSquare}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          GestureDetector(
            onTap: () async {
              final pickedFile =
                  await picker.pickImage(source: ImageSource.gallery);
              if (pickedFile != null) {
                onPicked(File(pickedFile.path));
              }
            },
            child: Container(
              width: isSquare ? 150 : 300,
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                image: isSelected
                    ? DecorationImage(
                        image: FileImage(
                          isSquare ? partySymbolImage! : partyFlagImage!,
                        ),
                        fit: isSquare ? BoxFit.contain : BoxFit.cover,
                      )
                    : null,
              ),
              child: !isSelected
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt, size: 40, color: Colors.grey),
                          Text('Tap to upload $label',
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
                            onTap: () async {
                              final pickedFile =
                                  await picker.pickImage(source: ImageSource.gallery);
                              if (pickedFile != null) {
                                onPicked(File(pickedFile.path));
                              }
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.5),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.camera_alt,
                                  color: Colors.white, size: 20),
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => _showImageOptions(),
                            ),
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

  void _showImageOptions() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Photo Options'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.visibility),
                title: Text('View Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _viewImage();
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_camera),
                title: Text('Change Photo'),
                onTap: () async {
                  Navigator.pop(context);
                  final pickedFile = await picker.pickImage(source: ImageSource.gallery);
                  if (pickedFile != null) {
                    setState(() {
                      partySymbolImage = File(pickedFile.path);
                    });
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

void _viewImage() {
  if (partySymbolImage != null) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.black, // Fullscreen black background
          child: GestureDetector(
            onTap: () => Navigator.pop(context), // Close on tap
            child: InteractiveViewer(
              maxScale: 4.0, // Allow zooming up to 4x
              child: Image.file(
                partySymbolImage!,
                fit: BoxFit.contain, // Contain image within available space
              ),
            ),
          ),
        );
      },
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('No photo to view!')),
    );
  }
}


  Widget _buildSubmitButton({required double width, required double height}) {
    return ElevatedButton.icon(
      onPressed: _submitParty,
      style: ElevatedButton.styleFrom(
        backgroundColor: Color.fromARGB(255, 0, 0, 81),
        minimumSize: Size(width, height),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      icon: Icon(
        Icons.send,
        color: Colors.white,
      ),
      label: Text(
        'Submit Details',
        style: TextStyle(color: Colors.white, fontSize: 16),
      ),
    );
  }

  Future<void> _submitParty() async {
    if (!_formKey.currentState!.validate()) {
      _showFieldErrorDialog('All fields are mandatory!');
      return;
    }

    if (symbolAllottedWarning) {
      _showFieldErrorDialog('Symbol already allotted.');
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      String? flagUrl = partyFlagImage != null
          ? await _uploadImage(partyFlagImage!, 'partyFlag')
          : null;
      String? symbolUrl = partySymbolImage != null
          ? await _uploadImage(partySymbolImage!, 'partySymbol')
          : null;

      await FirebaseFirestore.instance
          .collection('Party_details')
          .doc(selectedPartyName)
          .set({
        'partySymbol': selectedPartySymbol,
        'flagUrl': flagUrl,
        'symbolUrl': symbolUrl,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Party details submitted successfully!')),
      );

      _resetForm();
    } finally {
      setState(() {
        isSubmitting = false;
      });
    }
  }

  Future<void> _showFieldErrorDialog(String error) async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Error'),
          content: Text(error),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Future<String> _uploadImage(File image, String type) async {
    final storageRef = FirebaseStorage.instance
        .ref()
        .child('party_images/${type}_${image.path.split('/').last}');
    await storageRef.putFile(image);
    return await storageRef.getDownloadURL();
  }

  Future<void> _checkSymbolAllotment(String symbol) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('Party_details')
        .where('partySymbol', isEqualTo: symbol)
        .get();

    setState(() {
      symbolAllottedWarning = snapshot.docs.isNotEmpty;
    });
  }

  Future<void> _addNewPartyDialog() async {
    String? newPartyName;
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Add New Party'),
          content: TextFormField(
            decoration: InputDecoration(hintText: 'Enter Party Name'),
            onChanged: (value) => newPartyName = value,
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (newPartyName != null && newPartyName!.isNotEmpty) {
                  setState(() {
                    partyNames.add(newPartyName!);
                    selectedPartyName = newPartyName;
                  });
                } else {
                  setState(() {
                    selectedPartyName = 'Select Party';
                  });
                }
                Navigator.of(context).pop();
              },
              child: Text('Add'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _addNewSymbolDialog() async {
    String? newSymbolName;
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Add New Symbol'),
          content: TextFormField(
            decoration: InputDecoration(hintText: 'Enter Symbol Name'),
            onChanged: (value) => newSymbolName = value,
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (newSymbolName != null && newSymbolName!.isNotEmpty) {
                  setState(() {
                    partySymbols.add(newSymbolName!);
                    selectedPartySymbol = newSymbolName;
                  });
                } else {
                  setState(() {
                    selectedPartySymbol = 'Select Symbol';
                  });
                }
                Navigator.of(context).pop();
              },
              child: Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _resetForm() {
    setState(() {
      selectedPartyName = 'Select Party';
      selectedPartySymbol = 'Select Symbol';
      partyFlagImage = null;
      partySymbolImage = null;
      symbolAllottedWarning = false;
    });
  }
}
