import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

void main() {
  runApp(MaterialApp(home: HalqaNumbersPage()));
}

class HalqaNumbersPage extends StatefulWidget {
  @override
  _HalqaNumbersPageState createState() => _HalqaNumbersPageState();
}

class _HalqaNumbersPageState extends State<HalqaNumbersPage> {
  String? selectedSeatType = 'Select Seat Type';
  String? selectedProvince = 'Select Province';
  String searchQuery = '';
  List<String> seatTypes = ['Select Seat Type', 'National Assembly', 'Provincial Assembly'];
  List<String> provinces = [
    'Select Province',
    'Punjab',
    'Sindh',
    'Khyber Pakhtunkhwa',
    'Balochistan',
    'Islamabad (Federal Capital)'
  ];
  List<String> halqas = [];
  List<String> allHalqas = [];

  @override
  void initState() {
    super.initState();
    _fetchAllHalqas();
  }

  void _fetchAllHalqas() {
    setState(() {
      allHalqas = [
        // Punjab NA
        'NA-125 Lahore',
        'NA-123 Lahore',
        'NA-62 Rawalpindi',
        'NA-64 Sargodha',
        'NA-72 Gujranwala',
        'NA-81 Faisalabad',
        // Punjab PA
        'PP-1 Rawalpindi',
        'PP-3 Rawalpindi',
        'PP-8 Gujranwala',
        'PP-10 Faisalabad',
        'PP-17 Multan',
        // Sindh NA
        'NA-247 Karachi South',
        'NA-239 Karachi West',
        'NA-214 Nawabshah',
        'NA-221 Tharparkar',
        // Sindh PA
        'PS-1 Karachi South',
        'PS-9 Karachi West',
        'PS-22 Nawabshah',
        'PS-24 Tharparkar',
        // KP NA
        'NA-31 Peshawar',
        'NA-28 Mardan',
        'NA-33 Kohat',
        'NA-45 Kurram',
        // KP PA
        'PK-31 Peshawar',
        'PK-28 Mardan',
        'PK-35 Kohat',
        'PK-45 Kurram',
        // Balochistan NA
        'NA-264 Quetta',
        'NA-272 Gwadar',
        'NA-260 Mastung',
        'NA-265 Ziarat',
        // Balochistan PA
        'PB-28 Quetta',
        'PB-47 Gwadar',
        'PB-30 Mastung',
        'PB-35 Ziarat',
        // Islamabad NA
        'NA-53 Islamabad I',
        'NA-54 Islamabad II',
        // Islamabad PA
        'PB-1 Islamabad',
      ];
      halqas = List.from(allHalqas);
    });
  }

  void _filterHalqas() {
    List<String> filteredHalqas = List.from(allHalqas);

    if (searchQuery.isNotEmpty) {
      filteredHalqas = filteredHalqas.where((halqa) => halqa.toLowerCase().contains(searchQuery.toLowerCase())).toList();
    } else {
      if (selectedProvince != 'Select Province') {
        filteredHalqas = filteredHalqas.where((halqa) => _matchesProvince(halqa, selectedProvince!)).toList();
      }
      if (selectedSeatType != 'Select Seat Type') {
        filteredHalqas = filteredHalqas.where((halqa) =>
            selectedSeatType == 'National Assembly' ? halqa.startsWith('NA') : halqa.startsWith('P')).toList();
      }
    }

    setState(() {
      halqas = filteredHalqas;
    });
  }

  bool _matchesProvince(String halqa, String province) {
    switch (province) {
      case 'Punjab':
        return halqa.contains('Lahore') || halqa.contains('Rawalpindi') || halqa.contains('Gujranwala');
      case 'Sindh':
        return halqa.contains('Karachi') || halqa.contains('Nawabshah') || halqa.contains('Tharparkar');
      case 'Khyber Pakhtunkhwa':
        return halqa.contains('Peshawar') || halqa.contains('Mardan') || halqa.contains('Kohat') || halqa.contains('Kurram');
      case 'Balochistan':
        return halqa.contains('Quetta') || halqa.contains('Gwadar') || halqa.contains('Mastung') || halqa.contains('Ziarat');
      case 'Islamabad (Federal Capital)':
        return halqa.contains('Islamabad');
      default:
        return false;
    }
  }

  void _resetHalqas() {
    setState(() {
      halqas = List.from(allHalqas);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Halqa Numbers'),
        backgroundColor: const Color.fromARGB(255, 0, 0, 81),
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search, color: Color.fromARGB(255, 0, 0, 81)),
                labelText: 'Search Halqa',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                  _filterHalqas();
                });
              },
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 0, 0, 81),
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  _showSortDialog();
                },
                icon: const Icon(Icons.filter_list),
                label: const Text('Sort By'),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: ElevatedButton(
                  onPressed: _resetHalqas,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 0, 0, 81),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Show All'),
                ),
              ),
            ],
          ),
          Divider(thickness: 2, color: Colors.grey[300]),
          Expanded(
            child: ListView.builder(
              itemCount: halqas.length,
              itemBuilder: (context, index) {
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(halqas[index]),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PartyDetailsPage(halqa: halqas[index]),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showSortDialog() async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Sort By'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDropdown('Seat Type', selectedSeatType, seatTypes, (value) {
                setState(() {
                  selectedSeatType = value;
                });
              }),
              const SizedBox(height: 10),
              _buildDropdown('Province', selectedProvince, provinces, (value) {
                setState(() {
                  selectedProvince = value;
                });
              }),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                _filterHalqas();
                Navigator.pop(context);
              },
              child: const Text('Apply'),
              style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 0, 0, 81)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDropdown(String label, String? value, List<String> items, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      items: items.map((item) {
        return DropdownMenuItem(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}


// Second Page: Party Names
class PartyDetailsPage extends StatelessWidget {
  final String halqa;
  PartyDetailsPage({required this.halqa});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Parties in $halqa'),
        backgroundColor: const Color.fromARGB(255, 0, 0, 81),
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
      ),
      body: FutureBuilder(
        future: _fetchParties(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: LinearProgressIndicator());
          } else if (snapshot.hasData) {
            List<String> parties = snapshot.data as List<String>;
            return ListView.builder(
              itemCount: parties.length,
              itemBuilder: (context, index) {
                return Card(
                  child: ListTile(
                    title: Text(parties[index]),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditCandidatePage(
                            halqa: halqa,
                            partyName: parties[index],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          } else {
            return const Center(child: Text('No parties found.'));
          }
        },
      ),
    );
  }

  Future<List<String>> _fetchParties() async {
    final snapshot = await FirebaseFirestore.instance.collection('Party_details').get();
    return snapshot.docs.map((doc) => doc.id).toList();
  }
}


class EditCandidatePage extends StatefulWidget {
  final String halqa;
  final String partyName;

  EditCandidatePage({required this.halqa, required this.partyName});

  @override
  _EditCandidatePageState createState() => _EditCandidatePageState();
}

class _EditCandidatePageState extends State<EditCandidatePage> {
  String? candidateName;
  String? photoUrl;
  File? candidatePhoto;
  bool isSubmitting = false;
  bool isEditingName = false;
  bool hasChanges = false;
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fetchCandidateDetails();
  }

  Future<void> _fetchCandidateDetails() async {
    String collection = widget.halqa.startsWith('NA') ? 'candidates_NA' : 'candidates_PA';

    final snapshot = await FirebaseFirestore.instance
        .collection(collection)
        .where('halqa', isEqualTo: widget.halqa)
        .where('party', isEqualTo: widget.partyName)
        .get();

    if (snapshot.docs.isNotEmpty) {
      final data = snapshot.docs.first.data();
      setState(() {
        candidateName = data['candidateName'];
        photoUrl = data['photoUrl'];
      });
    }
  }

  Future<void> _updateCandidateDetails() async {
    String collection = widget.halqa.startsWith('NA') ? 'candidates_NA' : 'candidates_PA';

    setState(() {
      isSubmitting = true;
    });

    try {
      await FirebaseFirestore.instance.collection(collection).doc(widget.halqa + widget.partyName).set({
        'halqa': widget.halqa,
        'party': widget.partyName,
        'candidateName': candidateName,
        'photoUrl': photoUrl,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Candidate details updated successfully!')),
      );
      setState(() {
        hasChanges = false;
        isEditingName = false;
      });
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $error')));
    } finally {
      setState(() {
        isSubmitting = false;
      });
    }
  }

  Future<void> _deleteCandidate() async {
    String collection = widget.halqa.startsWith('NA') ? 'candidates_NA' : 'candidates_PA';

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection(collection)
          .where('halqa', isEqualTo: widget.halqa)
          .where('party', isEqualTo: widget.partyName)
          .get();

      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Candidate deleted successfully.')),
      );
      Navigator.pop(context);
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $error')));
    }
  }

  Future<void> _pickPhoto() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        candidatePhoto = File(pickedFile.path);
        photoUrl = pickedFile.path; // Update path
        hasChanges = true;
      });
    }
  }

  void _viewPhoto() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          child: photoUrl != null
              ? Image.network(photoUrl!)
              : candidatePhoto != null
                  ? Image.file(candidatePhoto!)
                  : const Center(child: Text('No Photo Available')),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Candidate'),
        backgroundColor: const Color.fromARGB(255, 0, 0, 81),
        iconTheme: const IconThemeData(color: Colors.white), // White back icon
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isSubmitting) const LinearProgressIndicator(),
            const SizedBox(height: 10),
            _buildCandidateNameField(),
            const SizedBox(height: 10),
            _buildPhotoSection(),
            const SizedBox(height: 20),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildCandidateNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Candidate Name', style: TextStyle(fontWeight: FontWeight.bold)),
        Row(
          children: [
            Expanded(
              child: isEditingName
                  ? TextFormField(
                      initialValue: candidateName,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Edit Candidate Name',
                      ),
                      onChanged: (value) {
                        setState(() {
                          candidateName = value;
                          hasChanges = true;
                        });
                      },
                    )
                  : Text(
                      candidateName ?? 'No Name Available',
                      style: const TextStyle(fontSize: 16),
                    ),
            ),
            IconButton(
              icon: Icon(
                isEditingName ? Icons.check : Icons.edit,
                color: const Color.fromARGB(255, 0, 0, 81),
              ),
              onPressed: () {
                setState(() {
                  if (isEditingName && candidateName != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Candidate name updated.')),
                    );
                  }
                  isEditingName = !isEditingName;
                });
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPhotoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Candidate Photo', style: TextStyle(fontWeight: FontWeight.bold)),
        GestureDetector(
          onTap: _viewPhoto,
          child: Stack(
            children: [
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  image: candidatePhoto != null
                      ? DecorationImage(image: FileImage(candidatePhoto!), fit: BoxFit.cover)
                      : photoUrl != null
                          ? DecorationImage(image: NetworkImage(photoUrl!), fit: BoxFit.cover)
                          : null,
                ),
                child: candidatePhoto == null && photoUrl == null
                    ? const Center(child: Text('Tap to upload photo'))
                    : const SizedBox.shrink(),
              ),
              Positioned(
                bottom: 8,
                right: 8,
                child: IconButton(
                  icon: const Icon(Icons.camera_alt, color: Color.fromARGB(255, 0, 0, 81)),
                  onPressed: _pickPhoto,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ElevatedButton.icon(
          onPressed: hasChanges ? _updateCandidateDetails : null,
          icon: const Icon(Icons.save, color: Colors.white),
          label: const Text('Save Changes'),
          style: ElevatedButton.styleFrom(
            backgroundColor: hasChanges ? const Color.fromARGB(255, 0, 0, 81) : Colors.grey,
          ),
        ),
        ElevatedButton.icon(
          onPressed: _deleteCandidate,
          icon: const Icon(Icons.delete, color: Colors.white),
          label: const Text('Delete Candidate'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
        ),
      ],
    );
  }
}
