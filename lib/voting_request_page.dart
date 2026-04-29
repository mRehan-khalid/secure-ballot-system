import 'package:flutter/material.dart';

class VotingRequestPage extends StatefulWidget {
  @override
  _VotingRequestPageState createState() => _VotingRequestPageState();
}

class _VotingRequestPageState extends State<VotingRequestPage> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedProvince;
  String? _selectedDistrict;
  DateTime? _selectedDate;
  String? _gender;
  bool _biometricCaptured = false;

  final Map<String, List<String>> _districts = {
    'Punjab': ['Lahore', 'Faisalabad', 'Multan', 'Rawalpindi'],
    'Islamabad (Capital)': ['Islamabad'],
    'Sindh': ['Karachi', 'Hyderabad', 'Sukkur', 'Larkana'],
    'KPK': ['Peshawar', 'Abbottabad', 'Mardan', 'Swat'],
    'Balochistan': ['Quetta', 'Gwadar', 'Khuzdar', 'Sibi'],
  };

  void _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate)
      setState(() {
        _selectedDate = picked;
      });
  }

  void _captureBiometric() {
    // Handle biometric capture
    setState(() {
      _biometricCaptured = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Voter Details'),
        backgroundColor: Color.fromARGB(255, 0, 0, 81), // Dark purple color
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildTextField('CNIC', 'Enter your CNIC number', Icons.credit_card, TextInputType.number),
              _buildTextField('Registered Number', 'Enter your registered phone number', Icons.phone, TextInputType.phone),
              _buildTextField('Address', 'Enter your address', Icons.home, TextInputType.streetAddress),
              _buildTextField('Email', 'Enter your email', Icons.email, TextInputType.emailAddress),
              _buildTextField('First Name', 'Enter your first name', Icons.person, TextInputType.text),
              _buildTextField('Last Name', 'Enter your last name', Icons.person_outline, TextInputType.text),
              _buildProvinceDropdown(),
              if (_selectedProvince != null) _buildDistrictDropdown(),
              _buildDatePicker(),
              _buildFileUploadSection('Upload CNIC Front'),
              _buildFileUploadSection('Upload CNIC Back'),
              _buildProfilePictureUploadSection(),
              _buildGenderSelection(),
              _buildBiometricSection(),
              SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: ElevatedButton(
                      onPressed: _navigateToPreviousPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red, // Button color
                        padding: EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Icon(Icons.arrow_back, color: Colors.white, size: 30),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _navigateToNextPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color.fromARGB(255, 0, 0, 81), // Button color
                        padding: EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text('Next', style: TextStyle(fontSize: 18)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, String hint, IconData icon, TextInputType inputType) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        keyboardType: inputType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter your $label';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildProvinceDropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: 'Province',
          prefixIcon: Icon(Icons.location_city),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),
        value: _selectedProvince,
        items: _districts.keys.map((String province) {
          return DropdownMenuItem<String>(
            value: province,
            child: Text(province),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            _selectedProvince = value;
            _selectedDistrict = null; // Reset district selection when province changes
          });
        },
        validator: (value) => value == null ? 'Please select a province' : null,
      ),
    );
  }

  Widget _buildDistrictDropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: 'District',
          prefixIcon: Icon(Icons.map),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),
        value: _selectedDistrict,
        items: (_districts[_selectedProvince!] ?? []).map((String district) {
          return DropdownMenuItem<String>(
            value: district,
            child: Text(district),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            _selectedDistrict = value;
          });
        },
        validator: (value) => value == null ? 'Please select a district' : null,
      ),
    );
  }

  Widget _buildDatePicker() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: InkWell(
        onTap: () => _selectDate(context),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: 'Date of Birth',
            prefixIcon: Icon(Icons.calendar_today),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _selectedDate == null
                    ? 'Select your date of birth'
                    : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
              ),
              Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFileUploadSection(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 16)),
          SizedBox(height: 8),
          InkWell(
            onTap: () {
              // Placeholder for upload functionality
            },
            child: Container(
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Center(
                child: Text('Tap to upload', style: TextStyle(color: Colors.grey)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfilePictureUploadSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text('Upload Picture', style: TextStyle(fontSize: 16)),
          SizedBox(height: 8),
          InkWell(
            onTap: () {
              // Placeholder for upload functionality
            },
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Colors.grey[200],
              child: Icon(Icons.camera_alt, color: Colors.grey, size: 50),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenderSelection() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Select Gender', style: TextStyle(fontSize: 16)),
          Row(
            children: [
              Radio(
                value: 'Male',
                groupValue: _gender,
                onChanged: (String? value) {
                  setState(() {
                    _gender = value;
                  });
                },
              ),
              Text('Male'),
              Radio(
                value: 'Female',
                groupValue: _gender,
                onChanged: (String? value) {
                  setState(() {
                    _gender = value;
                  });
                },
              ),
              Text('Female'),
              Radio(
                value: 'Other',
                groupValue: _gender,
                onChanged: (String? value) {
                  setState(() {
                    _gender = value;
                  });
                },
              ),
              Text('Other'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBiometricSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Biometric Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Row(
            children: [
              ElevatedButton(
                onPressed: _captureBiometric,
                child: Text('Capture Biometric'),
              ),
              SizedBox(width: 16),
              Text(
                _biometricCaptured ? 'Biometric data captured' : 'Biometric data not captured',
                style: TextStyle(fontSize: 14, color: _biometricCaptured ? Colors.green : Colors.red),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _navigateToNextPage() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => VoterDetailsPage()),
      );
    }
  }

  void _navigateToPreviousPage() {
    Navigator.of(context).pop();
  }
}

class VoterDetailsPage extends StatelessWidget {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Voter Additional Details'),
        backgroundColor: Color.fromARGB(255, 0, 0, 81), // Dark purple color
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildTextField('Name', 'Enter your name', Icons.person, TextInputType.text),
              _buildTextField('Surname of Applicant (if any)', 'Enter your surname', Icons.person_outline, TextInputType.text),
              _buildTextField('Mobile Number', 'Enter your mobile number', Icons.phone, TextInputType.phone),
              _buildTextField('Email', 'Enter your email', Icons.email, TextInputType.emailAddress),
              _buildCheckboxField('Disability if any (optional)', ['Locomotive', 'Visual', 'Deaf & Dumb', 'Other']),
              _buildTextField('Guardian/Father Name', 'Enter your guardian/father name', Icons.person, TextInputType.text),
              _buildCheckboxField('Relation Type', ['Father', 'Mother', 'Brother', 'Uncle', 'Other']),
              _buildTextField('House Number', 'Enter your house number', Icons.home, TextInputType.text),
              _buildTextField('Street/Area/Locality', 'Enter your street/area/locality', Icons.location_city, TextInputType.text),
              _buildTextField('Town/Village', 'Enter your town/village', Icons.location_on, TextInputType.text),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    // Process the data
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Processing Data')));
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromARGB(255, 0, 0, 81), // Button color
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text('Done', style: TextStyle(fontSize: 16, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, String hint, IconData icon, TextInputType inputType) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        keyboardType: inputType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter your $label';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildCheckboxField(String label, List<String> options) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Column(
            children: options.map((option) {
              return Row(
                children: [
                  Checkbox(
                    value: false, // Manage the checkbox state
                    onChanged: (bool? value) {
                      // Handle checkbox state change
                    },
                  ),
                  Text(option),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(
    home: VotingRequestPage(),
  ));
}
