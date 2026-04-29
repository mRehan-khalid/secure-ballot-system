import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'dart:async';

class CandidateInfoPage extends StatefulWidget {
  @override
  _CandidateInfoPageState createState() => _CandidateInfoPageState();
}

class _CandidateInfoPageState extends State<CandidateInfoPage> {
  final _formKey = GlobalKey<FormState>();
  String? selectedSeat;
  String? selectedProvince;
  String? selectedHalqa;
  String? selectedPartyName;

  List<String> provinces = [
    'Punjab',
    'Sindh',
    'Khyber Pakhtunkhwa',
    'Balochistan',
    'Islamabad (Federal Capital)',
  ];

  List<String> halqas = [];
  bool isFetching = false;
  bool hasFetched = false;
  Map<String, dynamic>? candidateDetails;

  final List<String> partyNames = [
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

  double progress = 0.0; // Progress for the bar

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Candidate Info", style:TextStyle(fontSize:18)),
        backgroundColor: const Color.fromARGB(255, 52, 0, 148),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildDropdownField(
                'Select Seat',
                ['National Assembly', 'Provincial Assembly'],
                (value) {
                  setState(() {
                    selectedSeat = value;
                    selectedProvince = null;
                    selectedHalqa = null;
                    halqas = [];
                    candidateDetails = null;
                    hasFetched = false;
                  });
                },
              ),
              const SizedBox(height: 10),
              _buildDropdownField('Select Province', provinces, (value) {
                setState(() {
                  selectedProvince = value;
                  _fetchHalqas(value!);
                  candidateDetails = null;
                  hasFetched = false;
                });
              }),
              const SizedBox(height: 10),
              if (halqas.isNotEmpty)
                _buildDropdownField('Select Halqa', halqas, (value) {
                  setState(() {
                    selectedHalqa = value;
                    candidateDetails = null;
                    hasFetched = false;
                  });
                }),
              const SizedBox(height: 10),
              _buildDropdownField('Select Party Name', partyNames, (value) {
                setState(() {
                  selectedPartyName = value;
                });
              }),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _fetchCandidateDetails,
                child: const Text("Submit"),
              ),
              const SizedBox(height: 20),
              if (isFetching) _buildProgressBar(), // Display the progress bar
              if (hasFetched && candidateDetails != null)
                _buildCandidateDetailsView(),
              if (hasFetched && candidateDetails == null)
                const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text(
                    'No details stored yet. We will update it soon!',
                    style: TextStyle(color: Colors.red, fontSize: 16),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField(
      String label, List<String> items, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(labelText: label),
      items: items
          .map((item) => DropdownMenuItem<String>(
                value: item,
                child: Text(item),
              ))
          .toList(),
      onChanged: onChanged,
      validator: (value) => value == null ? 'Please select $label' : null,
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.0),
        child: LinearProgressIndicator(
          value: progress / 100,
          minHeight: 8,
          backgroundColor: Colors.grey[300],
          valueColor: const AlwaysStoppedAnimation<Color>(Colors.blueAccent),
        ),
      ),
    );
  }

  void _simulateProgress() {
    Timer.periodic(const Duration(milliseconds: 100), (timer) {
      setState(() {
        progress += 5; // Increment progress
      });
      if (progress >= 100) timer.cancel(); // Stop when full
    });
  }

  void _fetchHalqas(String province) {
    if (selectedSeat == 'National Assembly') {
      switch (province) {
        case 'Punjab':
          halqas = ['NA-125 Lahore', 'NA-123 Lahore', 'NA-62 Rawalpindi'];
          break;
        case 'Sindh':
          halqas = ['NA-247 Karachi South', 'NA-239 Karachi West'];
          break;
        case 'Khyber Pakhtunkhwa':
          halqas = ['NA-31 Peshawar', 'NA-28 Mardan'];
          break;
        case 'Balochistan':
          halqas = ['NA-264 Quetta', 'NA-272 Gwadar'];
          break;
        case 'Islamabad (Federal Capital)':
          halqas = ['NA-53 Islamabad I', 'NA-54 Islamabad II'];
          break;
      }
    } else if (selectedSeat == 'Provincial Assembly') {
      switch (province) {
        case 'Punjab':
          halqas = ['PP-1 Rawalpindi', 'PP-3 Rawalpindi'];
          break;
        case 'Sindh':
          halqas = ['PS-1 Karachi South', 'PS-9 Karachi West'];
          break;
        case 'Khyber Pakhtunkhwa':
          halqas = ['PK-31 Peshawar', 'PK-28 Mardan'];
          break;
        case 'Balochistan':
          halqas = ['PB-28 Quetta', 'PB-47 Gwadar'];
          break;
        case 'Islamabad (Federal Capital)':
          halqas = ['PB-1 Islamabad'];
          break;
      }
    }
  }
void _fetchCandidateDetails() async {
  if (_formKey.currentState!.validate()) {
    setState(() {
      isFetching = true;
      progress = 0.0; // Reset progress
      candidateDetails = null;
      hasFetched = false;
    });

    _simulateProgress(); // Start progress animation

    String candidateCollection = selectedSeat == 'National Assembly'
        ? 'candidates_NA'
        : 'candidates_PA';

    try {
      // Fetch Party Details
      DocumentSnapshot partySnapshot = await FirebaseFirestore.instance
          .collection('Party_details')
          .doc(selectedPartyName) // Using party name input as document ID
          .get();

      // Fetch Candidate Details with both halqa and party matching
      QuerySnapshot candidateSnapshot = await FirebaseFirestore.instance
          .collection(candidateCollection)
          .where('halqa', isEqualTo: selectedHalqa)
          .where('party', isEqualTo: selectedPartyName) // Matching party
          .get();

      setState(() {
        isFetching = false;
        hasFetched = true;

        if (partySnapshot.exists && candidateSnapshot.docs.isNotEmpty) {
          candidateDetails = {
            'partyName': selectedPartyName, // User-inputted Party Name
            'partySymbol': partySnapshot['partySymbol'],
            'symbolUrl': partySnapshot['symbolUrl'],
            'flagUrl': partySnapshot['flagUrl'],
            'candidateName': candidateSnapshot.docs.first['candidateName'],
            'candidatePhotoUrl': candidateSnapshot.docs.first['photoUrl'],
          };
        } else {
          candidateDetails = null;
        }
      });
    } catch (error) {
      setState(() {
        isFetching = false;
        hasFetched = true;
        candidateDetails = null;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching details: $error')),
        );
      });
    }
  }
}

Widget _buildCandidateDetailsView() {
  return Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: _buildImageWithLabel(
                'Party Candidate',
                candidateDetails!['candidatePhotoUrl'],
                candidateDetails!['candidateName']),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: _buildImageWithLabel(
                'Party Symbol',
                candidateDetails!['symbolUrl'],
                candidateDetails!['partySymbol']),
          ),
        ],
      ),
     
      const SizedBox(height: 30),
      if (candidateDetails!['flagUrl'] != null)
        GestureDetector(
          onTap: () => _showImageDialog(candidateDetails!['flagUrl']), // Expand flag
          child: Container(
            width: 300,
            height: 180,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              image: DecorationImage(
                image: NetworkImage(candidateDetails!['flagUrl']),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
         const SizedBox(height: 10),
      Text(
        candidateDetails!['partyName'] ?? 'N/A',
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        textAlign: TextAlign.center,
      ),
         const SizedBox(height: 70),
    ],
  );
}



  Widget _buildImageWithLabel(String label, String? imageUrl, String? name) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
              fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue),
        ),
        const SizedBox(height: 8),
        if (imageUrl != null)
          GestureDetector(
            onTap: () => _showImageDialog(imageUrl),
            child: Container(
              height: 130,
              width: 130,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(imageUrl),
                  fit: BoxFit.contain, // Ensure the image fits within the box
                ),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          )
        else
          const Text('No image available', style: TextStyle(color: Colors.red)),
        const SizedBox(height: 8),
        Text(
          name ?? 'N/A',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          textAlign: TextAlign.center, // Center align the name
        ),
      ],
    );
  }

  void _showImageDialog(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.network(imageUrl, fit: BoxFit.contain),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }
}
