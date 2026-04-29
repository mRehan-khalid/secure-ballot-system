import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class TopCandidatesPage extends StatefulWidget {
  @override
  _TopCandidatesPageState createState() => _TopCandidatesPageState();
}

class _TopCandidatesPageState extends State<TopCandidatesPage> {
  String selectedAssembly = 'Select Seat';
  String? selectedHalqa = 'Select Halqa';
  List<String> halqaNumbers = [];
  String activeView = 'details'; // Default view set to 'details'
  bool isSearchPressed = false; // Flag to check if search has been pressed

  // Initialize halqa numbers based on the selected assembly
  void _initializeHalqas() {
    if (selectedAssembly == 'National Assembly') {
      halqaNumbers = [
        'NA-125 Lahore',
        'NA-123 Lahore',
        'NA-62 Rawalpindi',
        'NA-247 Karachi South',
        'NA-239 Karachi West',
        'NA-31 Peshawar',
        'NA-28 Mardan',
        'NA-264 Quetta',
        'NA-272 Gwadar',
        'NA-53 Islamabad I',
        'NA-54 Islamabad II'
      ];
    } else if (selectedAssembly == 'Provincial Assembly') {
      halqaNumbers = [
        'PP-1 Rawalpindi',
        'PP-3 Rawalpindi',
        'PS-1 Karachi South',
        'PS-9 Karachi West',
        'PK-31 Peshawar',
        'PK-28 Mardan',
        'PB-28 Quetta',
        'PB-47 Gwadar',
        'PB-1 Islamabad'
      ];
    } else {
      halqaNumbers = [];
    }
    selectedHalqa = 'Select Halqa';
    setState(() {});
  }

  // Switch between graph and details view
  void _switchView(String view) {
    setState(() {
      activeView = view;
    });
  }

  // Handle the search button press
  void _onSearch() {
    if (selectedAssembly == 'Select Seat' || selectedHalqa == 'Select Halqa') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Please select both Assembly and Halqa."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      isSearchPressed = true;
    });
  }

  // Display the active view (graph or details) based on the user's selection
  Widget _getActiveView() {
    if (!isSearchPressed) {
      return Center(
        child: Text(
          'Press "Search" to view data',
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      );
    }

    if (activeView == 'graph') {
      return TopCandidatesGraphContent(
        selectedAssembly: selectedAssembly,
        selectedHalqa: selectedHalqa,
        onSearchPressed: _onSearch, // Pass search handler
      );
    } else {
      return DetailsViewPage(
        selectedAssembly: selectedAssembly,
        selectedHalqa: selectedHalqa,
        onSearchPressed: _onSearch, // Pass search handler
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Live Results',
          style: TextStyle(fontSize: 18, color: Colors.white),
        ),
        backgroundColor: const Color.fromARGB(255, 52, 0, 148),
         foregroundColor: Colors.white,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, // Remove extra space horizontally
        children: [
          // Space above the dropdowns
          SizedBox(height: screenHeight * 0.02), // Added gap above dropdowns
          // Dropdowns for selecting assembly and halqa
          Padding(
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.02),
            child: Row(
              children: [
                Flexible(
                  child: DropdownButtonFormField<String>(
                    value: selectedAssembly,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color.fromARGB(255, 52, 0, 148),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.02),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.03,
                        vertical: screenHeight * 0.015,
                      ),
                    ),
                    dropdownColor: const Color.fromARGB(255, 52, 0, 148),
                    style: TextStyle(
                      fontSize: screenWidth * 0.035,
                      color: Colors.white,
                    ),
                    items: ['Select Seat', 'National Assembly', 'Provincial Assembly']
                        .map((assembly) => DropdownMenuItem(
                              value: assembly,
                              child: Text(
                                assembly,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: screenWidth * 0.035),
                              ),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedAssembly = value;
                          _initializeHalqas();
                        });
                      }
                    },
                  ),
                ),
                SizedBox(width: screenWidth * 0.02),
                Flexible(
                  child: DropdownButtonFormField<String>(
                    value: selectedHalqa,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color.fromARGB(255, 52, 0, 148),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.02),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.03,
                        vertical: screenHeight * 0.015,
                      ),
                    ),
                    dropdownColor: const Color.fromARGB(255, 52, 0, 148),
                    style: TextStyle(
                      fontSize: screenWidth * 0.035,
                      color: Colors.white,
                    ),
                    items: ['Select Halqa', ...halqaNumbers]
                        .map((halqa) => DropdownMenuItem(
                              value: halqa,
                              child: Text(
                                halqa,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: screenWidth * 0.035),
                              ),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedHalqa = value;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          // Space between dropdowns and search button
          SizedBox(height: screenHeight * 0.01), // Adjusted gap
          // Search Button
          Padding(
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.2), // Reduced button width
            child: ElevatedButton(
              onPressed: _onSearch,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 52, 0, 148),
                padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.05, vertical: screenHeight * 0.015),
                textStyle: const TextStyle(fontSize: 16),
              ),
              child: const Text(
                "Search",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
          // Space between search button and switch bar
          SizedBox(height: screenHeight * 0.01), // Adjusted gap
          // Switch Bar (Graph / Details)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.blueAccent, width: screenWidth * 0.005),
                borderRadius: BorderRadius.circular(screenWidth * 0.02),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.bar_chart,
                      color: activeView == 'graph' ? Colors.blueAccent : Colors.grey,
                    ),
                    onPressed: () => _switchView('graph'),
                  ),
                  Container(
                    height: screenHeight * 0.03,
                    width: screenWidth * 0.005,
                    color: Colors.blueAccent,
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.list,
                      color: activeView == 'details' ? Colors.blueAccent : Colors.grey,
                    ),
                    onPressed: () => _switchView('details'),
                  ),
                ],
              ),
            ),
          ),
          // Active View (Graph or Details)
          Expanded(
            child: _getActiveView(),
          ),
        ],
      ),
    );
  }
}








class DetailsViewPage extends StatefulWidget {
  final String selectedAssembly;
  final String? selectedHalqa;
  final VoidCallback onSearchPressed;

  const DetailsViewPage({
    Key? key,
    required this.selectedAssembly,
    required this.selectedHalqa,
    required this.onSearchPressed,
  }) : super(key: key);

  @override
  _DetailsViewPageState createState() => _DetailsViewPageState();
}

class _DetailsViewPageState extends State<DetailsViewPage>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> candidates = [];
  bool _loading = false;
  bool _electionEnded = false;
  String? _winnerCandidate;
  String? _currentHalqa;
  String _errorMessage = "";

  late AnimationController _animationController;
  late Animation<double> _opacityAnimation;
  StreamSubscription? _candidatesStreamSubscription;

  @override
  void initState() {
    super.initState();

    // Initialize animations
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    // Set up live listener if halqa is valid
    if (widget.selectedHalqa != null &&
        widget.selectedHalqa != "Select Halqa") {
      _currentHalqa = widget.selectedHalqa;
      _listenForCandidateUpdates();
    }
  }

  @override
  void didUpdateWidget(covariant DetailsViewPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    // When the selected assembly changes, reset and clear candidates
    if (oldWidget.selectedAssembly != widget.selectedAssembly) {
      setState(() {
        _currentHalqa = null; // Reset halqa selection
        candidates.clear();
        _errorMessage = "Select a Halqa to fetch details.";
      });
    }

    // Automatically fetch new candidates when halqa changes
    if (oldWidget.selectedHalqa != widget.selectedHalqa &&
        widget.selectedHalqa != null &&
        widget.selectedHalqa != "Select Halqa") {
      _currentHalqa = widget.selectedHalqa;
      _listenForCandidateUpdates();
    }
  }

  @override
  void dispose() {
    _candidatesStreamSubscription?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  void _listenForCandidateUpdates() {
    if (_currentHalqa == null || _currentHalqa == 'Select Halqa') {
      setState(() {
        candidates.clear();
        _loading = false;
      });
      return;
    }

    setState(() {
      _loading = true;
      candidates.clear();
      _errorMessage = ""; // Clear any previous errors
    });

    _candidatesStreamSubscription?.cancel(); // Cancel any previous listener

    _candidatesStreamSubscription = FirebaseFirestore.instance
        .collection('votes')
        .where(
          widget.selectedAssembly == 'National Assembly'
              ? 'naHalqa'
              : 'paHalqa',
          isEqualTo: _currentHalqa,
        )
        .snapshots()
        .listen((snapshot) async {
      try {
        if (snapshot.docs.isEmpty) {
          setState(() {
            _errorMessage = 'No candidates found for the selected Halqa.';
            _loading = false;
            candidates.clear();
          });
          return;
        }

        final Map<String, int> candidateVotes = {};
        final Map<String, String> candidatePhotos = {};

        for (var doc in snapshot.docs) {
          final data = doc.data();
          final candidateKey = widget.selectedAssembly == 'National Assembly'
              ? "${data['naCandidate']}|${data['naParty']}|${data['naSymbol']}"
              : "${data['paCandidate']}|${data['paParty']}|${data['paSymbol']}";
          candidateVotes[candidateKey] =
              (candidateVotes[candidateKey] ?? 0) + 1;

          final candidateSnapshot = await FirebaseFirestore.instance
              .collection(widget.selectedAssembly == 'National Assembly'
                  ? 'candidates_NA'
                  : 'candidates_PA')
              .where('candidateName',
                  isEqualTo: widget.selectedAssembly == 'National Assembly'
                      ? data['naCandidate']
                      : data['paCandidate'])
              .get();

          if (candidateSnapshot.docs.isNotEmpty) {
            final photoUrl = candidateSnapshot.docs.first.data()['photoUrl'];
            candidatePhotos[candidateKey] = photoUrl ?? '';
          } else {
            candidatePhotos[candidateKey] = '';
          }
        }

        // Sort candidates by votes in descending order
        final sortedCandidates = candidateVotes.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        final fetchedCandidates = sortedCandidates.map((entry) {
          final details = entry.key.split('|');
          return {
            'candidateName': details[0],
            'partyName': _getPartyShortName(details[1]),
            'partySymbol': details[2],
            'votes': entry.value,
            'candidatePhotoUrl': candidatePhotos[entry.key],
          };
        }).toList();

        setState(() {
          candidates = fetchedCandidates;
          _winnerCandidate = _electionEnded
              ? candidates.first['candidateName']
              : null; // Mark winner only if election has ended
          _loading = false;
        });

        _animationController.reset();
        _animationController.forward();
      } catch (e) {
        print('Error processing live updates: $e');
        setState(() {
          _errorMessage = 'Failed to fetch live candidate data.';
          _loading = false;
        });
      }
    }, onError: (error) {
      print('Error in live updates: $error');
      setState(() {
        _errorMessage = 'Failed to connect to live updates.';
        _loading = false;
      });
    });
  }

  String _getPartyShortName(String fullPartyName) {
    switch (fullPartyName.toLowerCase()) {
      case 'pakistan tehreek-e-insaf (pti)':
        return 'PTI';
      case 'pakistan muslim league-n (pml-n)':
        return 'PML-N';
      case 'pakistan peoples party (ppp)':
        return 'PPP';
      case 'muttahida qaumi movement (mqm)':
        return 'MQM';
      case 'awami national party (anp)':
        return 'ANP';
      case 'jamiat ulema-e-islam (f)':
        return 'JUI-F';
      case 'tehreek-e-labbaik pakistan (tlp)':
        return 'TLP';
      case 'balochistan awami party (bap)':
        return 'BAP';
      case 'jamaat-e-islami (ji)':
        return 'JI';
      default:
        return fullPartyName;
    }
  }

  Widget _buildCandidateCard(Map<String, dynamic> candidate, int index) {
    final isWinner = candidate['candidateName'] == _winnerCandidate;

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final slideAnimation = Tween<Offset>(
          begin: Offset(0.0, (index + 1) * 0.2), // Staggered animation effect
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Interval(0.1 * index, 0.1 * index + 0.5,
                curve: Curves.easeOutCubic),
          ),
        );

        return SlideTransition(
          position: slideAnimation,
          child: FadeTransition(
            opacity: _opacityAnimation,
            child: Card(
              margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(6.0),
                child: Column(
                  children: [
                    if (isWinner)
                      const Text(
                        'WINNER!',
                        style: TextStyle(
                          color: Colors.green,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: candidate['candidatePhotoUrl'] != null &&
                                  candidate['candidatePhotoUrl'].isNotEmpty
                              ? Image.network(
                                  candidate['candidatePhotoUrl'],
                                  height: 70,
                                  width: 50,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  height: 70,
                                  width: 50,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.person, size: 28),
                                ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                candidate['candidateName'],
                                style: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                "Party: ${candidate['partyName']}",
                                style: const TextStyle(fontSize: 12),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Symbol: ${candidate['partySymbol']}",
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.grey[600]),
                                  ),
                                  Text(
                                    "Votes: ${candidate['votes']}",
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SpinKitFadingCube(
                color: const Color.fromARGB(255, 52, 0, 148),
                size: 50.0,
              ),
              const SizedBox(height: 20),
              const Text(
                "Sit tight while we fetch details!",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          )
        : _errorMessage.isNotEmpty
            ? Center(
                child: Text(
                  _errorMessage,
                  style: const TextStyle(fontSize: 16, color: Colors.red),
                ),
              )
            : ListView.builder(
                itemCount: candidates.length,
                itemBuilder: (context, index) {
                  return _buildCandidateCard(candidates[index], index);
                },
              );
  }
}





















class TopCandidatesGraphContent extends StatefulWidget {
  final String selectedAssembly;
  final String? selectedHalqa;
  final VoidCallback onSearchPressed;

  const TopCandidatesGraphContent({
    Key? key,
    required this.selectedAssembly,
    required this.selectedHalqa,
    required this.onSearchPressed,
  }) : super(key: key);

  @override
  _TopCandidatesGraphContentState createState() =>
      _TopCandidatesGraphContentState();
}

class _TopCandidatesGraphContentState extends State<TopCandidatesGraphContent> {
  bool _loading = false;
  List<Map<String, dynamic>> candidates = [];
  int totalVotes = 0;

  @override
  void initState() {
    super.initState();
    _fetchCandidates();
  }

  @override
  void didUpdateWidget(covariant TopCandidatesGraphContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedAssembly != widget.selectedAssembly ||
        oldWidget.selectedHalqa != widget.selectedHalqa) {
      _fetchCandidates();
    }
  }

  Future<void> _fetchCandidates() async {
    if (widget.selectedHalqa == null || widget.selectedHalqa == 'Select Halqa') {
      setState(() {
        candidates.clear();
        _loading = false;
      });
      return;
    }

    setState(() {
      _loading = true;
      candidates.clear();
      totalVotes = 0;
    });

    try {
      final votesSnapshot = await FirebaseFirestore.instance
          .collection('votes')
          .where(
            widget.selectedAssembly == 'National Assembly'
                ? 'naHalqa'
                : 'paHalqa',
            isEqualTo: widget.selectedHalqa,
          )
          .get();

      totalVotes = votesSnapshot.docs.length;

      final Map<String, int> candidateVotes = {};
      final Map<String, String> partyFlags = {};

      for (var doc in votesSnapshot.docs) {
        final data = doc.data();
        final candidateKey = widget.selectedAssembly == 'National Assembly'
            ? "${data['naCandidate']}|${data['naParty']}"
            : "${data['paCandidate']}|${data['paParty']}";
        candidateVotes[candidateKey] = (candidateVotes[candidateKey] ?? 0) + 1;
      }

      for (var entry in candidateVotes.keys) {
        final partyName = entry.split('|')[1];
        if (!partyFlags.containsKey(partyName)) {
          final partyDoc = await FirebaseFirestore.instance
              .collection('Party_details')
              .doc(partyName)
              .get();

          if (partyDoc.exists) {
            final flagUrl = partyDoc.data()?['flagUrl'] as String?;
            if (flagUrl != null) {
              partyFlags[partyName] = flagUrl;
            }
          }
        }
      }

      final sortedCandidates = candidateVotes.entries
          .map((entry) {
            final details = entry.key.split('|');
            return {
              'candidateName': details[0],
              'partyName': details[1], // Full name for percentage cards
              'partyFlag': partyFlags[details[1]],
              'votes': entry.value,
            };
          })
          .toList()
          ..sort((a, b) => (b['votes'] as int) - (a['votes'] as int));

      setState(() {
        candidates = sortedCandidates.take(3).toList();
        _loading = false;
      });
    } catch (e) {
      print('Error fetching data: $e');
      setState(() {
        _loading = false;
      });
    }
  }

  String _getPartyShortName(String fullPartyName) {
    switch (fullPartyName.toLowerCase()) {
      case 'pakistan tehreek-e-insaf (pti)':
        return 'PTI';
      case 'pakistan muslim league-n (pml-n)':
        return 'PML-N';
      case 'pakistan peoples party (ppp)':
        return 'PPP';
      case 'muttahida qaumi movement (mqm)':
        return 'MQM';
      case 'awami national party (anp)':
        return 'ANP';
      case 'jamiat ulema-e-islam (f)':
        return 'JUI-F';
      case 'tehreek-e-labbaik pakistan (tlp)':
        return 'TLP';
      case 'balochistan awami party (bap)':
        return 'BAP';
      case 'jamaat-e-islami (ji)':
        return 'JI';
      default:
        return fullPartyName;
    }
  }

  String _getPositionLabel(int index, List<Map<String, dynamic>> candidates) {
    if (index == 0) return "1st";
    if (index > 0 && candidates[index]['votes'] == candidates[index - 1]['votes']) {
      return _getPositionLabel(index - 1, candidates); // Tie same as previous
    }
    return "${index + 1}${index == 1 ? 'nd' : index == 2 ? 'rd' : 'th'}";
  }

  Widget _buildCandidateBar(Map<String, dynamic> candidate, int position) {
    double maxVotes =
        candidates.isNotEmpty ? candidates.first['votes'].toDouble() : 1.0;
    double percentage =
        maxVotes > 0 ? (candidate['votes'].toDouble() / maxVotes) : 0.0;

    List<String> nameParts = candidate['candidateName'].split(' ');
    String firstLine = nameParts.length > 1
        ? nameParts.sublist(0, nameParts.length - 1).join(' ')
        : candidate['candidateName'];
    String secondLine = nameParts.length > 1 ? nameParts.last : '';

    return Column(
      mainAxisAlignment: MainAxisAlignment.end, // Align bars at the bottom
      children: [
        Text(
          _getPositionLabel(position, candidates),
          style: const TextStyle(
            fontSize: 16, // Customize position label font size
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 0),
        AnimatedContainer(
          duration: const Duration(seconds: 2),
          curve: Curves.easeInOut,
          height: percentage * 280,
          width: 50,
          decoration: BoxDecoration(
            color: position == 0
                ? const Color.fromARGB(255, 255, 22, 5)
                : position == 1
                    ? Colors.blue
                    : Colors.green,
            borderRadius: BorderRadius.circular(2),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (candidate['partyFlag'] != null)
                Positioned(
                  top: 2,
                  child: Container(
                    width: 40,
                    height: 29,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white, width: 0.5),
                      borderRadius: BorderRadius.circular(0),
                    ),
                    child: Image.network(
                      candidate['partyFlag'],
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              Positioned(
                bottom: 11,
                child: RotatedBox(
                  quarterTurns: 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Text(
                      _getPartyShortName(candidate['partyName']), // Short name in graph
                      style: const TextStyle(
                        fontSize: 14, // Customize graph party name font size
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          candidate['votes'].toString(),
          style: const TextStyle(
            fontSize: 16, // Customize vote count font size
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        Column(
          children: [
            Text(
              firstLine,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14, // Customize candidate name font size
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            Text(
              secondLine,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14, // Customize last name font size
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPercentageCard(Map<String, dynamic> candidate) {
    int votes = candidate['votes'];
    double percentage = (votes.toDouble() / totalVotes.toDouble()) * 100;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      elevation: 4,
      color: const Color.fromARGB(255, 244, 244, 244),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    candidate['partyName'], // Full party name here
                    style: const TextStyle(
                      fontSize: 12, // Customize party name font size in cards
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    candidate['candidateName'],
                    style: const TextStyle(
                      fontSize: 12, // Customize candidate name font size
                      color: Color.fromARGB(255, 100, 99, 99),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "$votes out of $totalVotes",
                    style: const TextStyle(
                      fontSize: 11, // Customize vote details font size
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              flex: 1,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 50,
                    height: 50,
                    child: CircularProgressIndicator(
                      value: percentage / 100,
                      strokeWidth: 6,
                      color: Colors.blueAccent,
                      backgroundColor: Colors.grey[200],
                    ),
                  ),
                  Text(
                    "${percentage.toStringAsFixed(0)}%",
                    style: const TextStyle(
                      fontSize: 14, // Customize percentage font size
                      fontWeight: FontWeight.bold,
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

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.blueAccent,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Stack(
              alignment: Alignment.topRight,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 12, right: 12),
                  child: Align(
                    alignment: Alignment.topRight,
                    child: const Text(
                      'Source: Form 47\n(Authentic Data)',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 11, // Customize source text font size
                        fontWeight: FontWeight.w600,
                        color: Colors.blueAccent,
                      ),
                    ),
                  ),
                ),
                Column(
                  children: [
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 380,
                      child: _loading
                          ? const Center(
                              child: SpinKitPulsingGrid(
                                color: Colors.blueAccent,
                                size: 50.0,
                              ),
                            )
                          : candidates.isEmpty
                              ? const Center(
                                  child: Text(
                                    'No data available for the selected Halqa.',
                                    style: TextStyle(fontSize: 14),
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: List.generate(candidates.length, (index) {
                                    return _buildCandidateBar(
                                        candidates[index], index);
                                  }),
                                ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (candidates.isNotEmpty)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: candidates.length,
              itemBuilder: (context, index) {
                return _buildPercentageCard(candidates[index]);
              },
            ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
