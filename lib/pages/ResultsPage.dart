import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../fetching_service.dart';

class ResultsPage extends StatefulWidget {
  @override
  _ResultsPageState createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  String selectedSeatType = 'National Assembly';
  String selectedProvince = 'Punjab';
  String? selectedHalqa;
  List<String> halqaList = [];
  List<Map<String, dynamic>> candidates = [];
  late FetchingService _fetchingService;
  bool _loading = true;
  bool _fetchingData = false;

  @override
  void initState() {
    super.initState();
    _fetchUserAndInitialize();
    _updateHalqaList();
  }

  Future<void> _fetchUserAndInitialize() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception("User not logged in.");
      }
      _fetchingService = FetchingService(user.email!);
      print("FetchingService initialized for ${user.email}");
    } catch (e) {
      print("Error initializing FetchingService: $e");
      _showErrorDialog("Failed to initialize. Please try again later.");
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  void _updateHalqaList() {
    if (selectedSeatType == 'National Assembly') {
      switch (selectedProvince) {
        case 'Punjab':
          halqaList = ['NA-125 Lahore', 'NA-123 Lahore', 'NA-62 Rawalpindi'];
          break;
        case 'Sindh':
          halqaList = ['NA-247 Karachi South', 'NA-239 Karachi West'];
          break;
        case 'Khyber Pakhtunkhwa':
          halqaList = ['NA-31 Peshawar', 'NA-28 Mardan'];
          break;
        case 'Balochistan':
          halqaList = ['NA-264 Quetta', 'NA-272 Gwadar'];
          break;
        case 'Islamabad (Federal Capital)':
          halqaList = ['NA-53 Islamabad I', 'NA-54 Islamabad II'];
          break;
      }
    } else if (selectedSeatType == 'Provincial Assembly') {
      switch (selectedProvince) {
        case 'Punjab':
          halqaList = ['PP-1 Rawalpindi', 'PP-3 Rawalpindi'];
          break;
        case 'Sindh':
          halqaList = ['PS-1 Karachi South', 'PS-9 Karachi West'];
          break;
        case 'Khyber Pakhtunkhwa':
          halqaList = ['PK-31 Peshawar', 'PK-28 Mardan'];
          break;
        case 'Balochistan':
          halqaList = ['PB-28 Quetta', 'PB-47 Gwadar'];
          break;
        case 'Islamabad (Federal Capital)':
          halqaList = ['PB-1 Islamabad'];
          break;
      }
    }

    setState(() {
      selectedHalqa = halqaList.isNotEmpty ? halqaList[0] : null;
    });
  }

  Future<void> _fetchData() async {
    if (selectedHalqa == null) {
      _showErrorDialog("No halqa selected. Please select a halqa.");
      return;
    }

    setState(() {
      _fetchingData = true;
    });

    try {
      bool isNationalAssembly = selectedSeatType == 'National Assembly';
      List<Map<String, dynamic>> fetchedCandidates =
          await _fetchingService.getHalqaResults(selectedHalqa!, isNationalAssembly);

      setState(() {
        candidates = fetchedCandidates;
      });
    } catch (e) {
      print("Error fetching candidates: $e");
      _showErrorDialog("Failed to fetch results. Please try again.");
    } finally {
      setState(() {
        _fetchingData = false;
      });
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildCandidateCard(Map<String, dynamic> candidate) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Name: ${candidate['candidateName']}",
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text("Party: ${candidate['partyName']}"),
                  Text("Symbol: ${candidate['symbolName']}"),
                ],
              ),
            ),
            const VerticalDivider(),
            Expanded(
              child: Column(
                children: [
                  const Text("Votes", style: TextStyle(fontWeight: FontWeight.bold)),
                  const Divider(thickness: 2),
                  Text("${candidate['votes']}", style: const TextStyle(fontSize: 24)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Results')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButton<String>(
                        value: selectedSeatType,
                        items: ['National Assembly', 'Provincial Assembly']
                            .map((label) => DropdownMenuItem(child: Text(label), value: label))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedSeatType = value!;
                            _updateHalqaList();
                          });
                        },
                      ),
                      DropdownButton<String>(
                        value: selectedProvince,
                        items: ['Punjab', 'Sindh', 'Khyber Pakhtunkhwa', 'Balochistan', 'Islamabad (Federal Capital)']
                            .map((label) => DropdownMenuItem(child: Text(label), value: label))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedProvince = value!;
                            _updateHalqaList();
                          });
                        },
                      ),
                      DropdownButton<String>(
                        value: selectedHalqa,
                        hint: const Text("Select Halqa"),
                        items: halqaList
                            .map((label) => DropdownMenuItem(child: Text(label), value: label))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedHalqa = value!;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: _fetchingData ? null : _fetchData,
                  child: _fetchingData
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text("Fetch Details"),
                ),
                Expanded(
                  child: candidates.isNotEmpty
                      ? ListView.builder(
                          itemCount: candidates.length,
                          itemBuilder: (context, index) =>
                              _buildCandidateCard(candidates[index]),
                        )
                      : const Center(child: Text("No candidates found for the selected criteria.")),
                ),
              ],
            ),
    );
  }
}
