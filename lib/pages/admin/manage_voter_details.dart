import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ManageVoterDetailsPage extends StatefulWidget {
  @override
  _ManageVoterDetailsPageState createState() => _ManageVoterDetailsPageState();
}

class _ManageVoterDetailsPageState extends State<ManageVoterDetailsPage> {
  String selectedCategory = 'Pending';
  final double buttonWidth = 120; // Customizable button width

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Manage Voter Details',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        backgroundColor: const Color.fromARGB(255, 0, 0, 81),
      ),
      body: Column(
        children: [
          _buildCategoryDropdown(),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _getVoterStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return const Center(child: Text('Error fetching data.'));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Text(
                      'No $selectedCategory Voter Data Found',
                      style: const TextStyle(fontSize: 16),
                    ),
                  );
                }

                var voters = snapshot.data!.docs;

                return ListView(
                  children: voters.map((DocumentSnapshot document) {
                    Map<String, dynamic> voter =
                        document.data() as Map<String, dynamic>;

                    final name =
                        '${voter['firstName'] ?? 'N/A'} ${voter['lastName'] ?? 'N/A'}';
                    final cnic = voter['cnic'] ?? 'N/A';
                    final naHalqa = voter['naHalqa'] ?? 'N/A';
                    final paHalqa = voter['paHalqa'] ?? 'N/A';
                    final approvalTime =
                        voter['approvalTime'] ?? 'N/A'; // For approved
                    final rejectionTime =
                        voter['rejectionTime'] ?? 'N/A'; // For rejected
                    final approvalDate =
                        voter['approvalDate'] ?? 'N/A'; // For approved
                    final rejectionDate =
                        voter['rejectionDate'] ?? 'N/A'; // For rejected
                    final submissionTime =
                        voter['submissionTime'] ?? 'N/A'; // For pending
                    final submissionDate =
                        voter['submissionDate'] ?? 'N/A'; // For pending
                    final status = voter['status'] ?? 'Pending';

                    // Determine card color based on the status
                    final cardColor = selectedCategory == 'Approved'
                        ? Colors.green[100]
                        : (selectedCategory == 'Rejected'
                            ? Colors.red[100]
                            : Colors.white);

                    return Card(
                      margin: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.05,
                        vertical: 10,
                      ),
                      color: cardColor,
                      child: Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Name
                                  Text(
                                    name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6), // Spacing remains
                                  // CNIC
                                  Text(
                                    'CNIC: $cnic',
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  if (selectedCategory != 'Approved') ...[
                                    const SizedBox(height: 3), // Reduced gap for Pending/Rejected
                                  ],
                                  if (selectedCategory == 'Approved') ...[
                                    const SizedBox(height: 3), // Reduced gap for Approved
                                  ],
                                  // Status
                                  if (selectedCategory != 'Approved') ...[
                                    Row(
                                      children: [
                                        Text(
                                          'Status: ',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          status,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: _getStatusColor(status),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                  // Other Information for Approved List
                                  if (selectedCategory == 'Approved') ...[
                                    Text(
                                      'NA Halqa: $naHalqa',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 3), // Reduced gap
                                    Text(
                                      'PA Halqa: $paHalqa',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 3), // Reduced gap
                                    Row(
                                      children: [
                                        Text(
                                          approvalDate,
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          approvalTime,
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                      ],
                                    ),
                                  ],
                                  if (selectedCategory != 'Approved') ...[
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Text(
                                          selectedCategory == 'Pending'
                                              ? submissionDate
                                              : rejectionDate,
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          selectedCategory == 'Pending'
                                              ? submissionTime
                                              : rejectionTime,
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Align(
                              alignment: Alignment.centerRight,
                              child: SizedBox(
                                width: buttonWidth,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        selectedCategory == 'Approved'
                                            ? Colors.green
                                            : (selectedCategory == 'Rejected'
                                                ? Colors.red
                                                : Colors.blue),
                                    foregroundColor: Colors.white,
                                    elevation: 2,
                                  ),
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) {
                                        if (selectedCategory == 'Pending') {
                                          return PendingVoterDetails(
                                              voter: voter,
                                              documentId: document.id);
                                        } else if (selectedCategory ==
                                            'Approved') {
                                          return ApprovedVoterDetails(
                                              voter: voter,
                                              documentId: document.id);
                                        } else {
                                          return RejectedVoterDetails(
                                              voter: voter,
                                              documentId: document.id);
                                        }
                                      },
                                    ),
                                  ),
                                  child: const Text(
                                    'View More',
                                    style: TextStyle(fontSize: 14),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButton<String>(
      value: selectedCategory,
      items: ['Pending', 'Approved', 'Rejected'].map((String category) {
        return DropdownMenuItem(
          value: category,
          child: Text(category, style: const TextStyle(fontSize: 14)),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          selectedCategory = value!;
        });
      },
    );
  }

  Stream<QuerySnapshot> _getVoterStream() {
    return FirebaseFirestore.instance
        .collection('${selectedCategory.toLowerCase()}_voters')
        .snapshots();
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      case 'Pending':
      default:
        return Colors.blue;
    }
  }
}






class PendingVoterDetails extends StatelessWidget {
  final Map<String, dynamic> voter;
  final String documentId;

  const PendingVoterDetails({
    required this.voter,
    required this.documentId,
    Key? key,
  }) : super(key: key);

  String _defaultToNA(dynamic value) {
    return value?.toString() ?? 'N/A';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pending Voter Details',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: const Color.fromARGB(255, 0, 0, 81),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailItem('Full Name', '${_defaultToNA(voter['firstName'])} ${_defaultToNA(voter['lastName'])}'),
                _detailItem('CNIC', _defaultToNA(voter['cnic'])),
                _detailItem('Date of Birth', _defaultToNA(voter['dateOfBirth'])),
                _detailItem('CNIC Issue Date', _defaultToNA(voter['cnicIssueDate'])),
                _detailItem('CNIC Expiry Date', _defaultToNA(voter['cnicExpiryDate'])),
                _detailItem('Gender', _defaultToNA(voter['gender'])),
                _detailItem('Phone', _defaultToNA(voter['phone'])),
                _detailItem('Email', _defaultToNA(voter['email'])),
                _detailItem('Current Address', _defaultToNA(voter['currentAddress'])),
                _detailItem('Permanent Address', _defaultToNA(voter['permanentAddress'])),
                _detailItem('City', _defaultToNA(voter['city'])),
                _detailItem('District', _defaultToNA(voter['district'])),
                _detailItem('Province', _defaultToNA(voter['province'])),
                _detailItem('Voting Preference', _defaultToNA(voter['votingPreference'])),
                _detailItem('Citizen Status', _defaultToNA(voter['citizenStatus'])),
                _detailItem('Submission Date', _defaultToNA(voter['submissionDate'])),
                _detailItem('Submission Time', _defaultToNA(voter['submissionTime'])),
                const Divider(),
                _buildProfileImageSection(context, 'Profile Image', voter['profileImage']),
                _buildCNICImageSection(context, 'CNIC Front Image', voter['cnicFrontImage']),
                _buildCNICImageSection(context, 'CNIC Back Image', voter['cnicBackImage']),
                const SizedBox(height: 100), // Extra padding at the bottom
              ],
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Divider(height: 1, thickness: 1, color: Colors.grey),
                _buildFixedButtons(
                  context,
                  approveText: 'Approve',
                  rejectText: 'Reject',
                  onApprove: () {
                    _autoAssignHalqas(voter['city'], voter['province'], context);
                  },
                  onReject: () => _showRejectDialog(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(fontSize: 18)),
          const Divider(),
        ],
      ),
    );
  }

  Widget _buildProfileImageSection(BuildContext context, String title, String? imageUrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (imageUrl != null && imageUrl.isNotEmpty)
          GestureDetector(
            onTap: () => _showFullImage(context, imageUrl),
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black, width: 2),
              ),
              child: Image.network(imageUrl, fit: BoxFit.cover),
            ),
          )
        else
          const Text('No image available', style: TextStyle(color: Colors.red)),
        const Divider(),
      ],
    );
  }

  Widget _buildCNICImageSection(BuildContext context, String title, String? imageUrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (imageUrl != null && imageUrl.isNotEmpty)
          GestureDetector(
            onTap: () => _showFullImage(context, imageUrl),
            child: Container(
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black, width: 2),
              ),
              child: Image.network(imageUrl, fit: BoxFit.cover),
            ),
          )
        else
          const Text('No image available', style: TextStyle(color: Colors.red)),
        const Divider(),
      ],
    );
  }

  Widget _buildFixedButtons(
    BuildContext context, {
    required String approveText,
    required String rejectText,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildHoverButton(context, approveText, Colors.green, onApprove),
          _buildHoverButton(context, rejectText, Colors.red, onReject),
        ],
      ),
    );
  }

  Widget _buildHoverButton(BuildContext context, String text, Color color, VoidCallback onPressed) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
        ),
        onPressed: onPressed,
        child: Text(text, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  void _showFullImage(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: InteractiveViewer(
          child: Image.network(imageUrl, fit: BoxFit.contain),
        ),
      ),
    );
  }

  void _autoAssignHalqas(String city, String province, BuildContext context) async {
    List<String> nationalHalqas = [];
    List<String> provincialHalqas = [];

    switch (province) {
      case 'Punjab':
        nationalHalqas = ['NA-125 Lahore', 'NA-123 Lahore', 'NA-62 Rawalpindi']
            .where((halqa) => halqa.contains(city))
            .toList();
        provincialHalqas = ['PP-1 Rawalpindi', 'PP-3 Rawalpindi']
            .where((halqa) => halqa.contains(city))
            .toList();
        break;
      case 'Sindh':
        nationalHalqas = ['NA-247 Karachi South', 'NA-239 Karachi West']
            .where((halqa) => halqa.contains(city))
            .toList();
        provincialHalqas = ['PS-1 Karachi South', 'PS-9 Karachi West']
            .where((halqa) => halqa.contains(city))
            .toList();
        break;
      case 'Khyber Pakhtunkhwa':
        nationalHalqas = ['NA-31 Peshawar', 'NA-28 Mardan']
            .where((halqa) => halqa.contains(city))
            .toList();
        provincialHalqas = ['PK-31 Peshawar', 'PK-28 Mardan']
            .where((halqa) => halqa.contains(city))
            .toList();
        break;
      case 'Balochistan':
        nationalHalqas = ['NA-264 Quetta', 'NA-272 Gwadar']
            .where((halqa) => halqa.contains(city))
            .toList();
        provincialHalqas = ['PB-28 Quetta', 'PB-47 Gwadar']
            .where((halqa) => halqa.contains(city))
            .toList();
        break;
      case 'Islamabad (Federal Capital)':
        nationalHalqas = ['NA-53 Islamabad I', 'NA-54 Islamabad II'];
        provincialHalqas = ['PB-1 Islamabad'];
        break;
    }

    String? selectedNAHalqa;
    String? selectedPAHalqa;

    if (nationalHalqas.isEmpty && provincialHalqas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No matching halqas found for the city.')),
      );
      return;
    }

    if (nationalHalqas.length == 1) {
      selectedNAHalqa = nationalHalqas.first;
    } else if (nationalHalqas.isNotEmpty) {
      selectedNAHalqa = await _showHalqaSelectionDialog(context, nationalHalqas);
    }

    if (provincialHalqas.length == 1) {
      selectedPAHalqa = provincialHalqas.first;
    } else if (provincialHalqas.isNotEmpty) {
      selectedPAHalqa = await _showHalqaSelectionDialog(context, provincialHalqas);
    }

    if (selectedNAHalqa != null && selectedPAHalqa != null) {
      _showApproveDialogWithBothHalqas(context, selectedNAHalqa, selectedPAHalqa);
    }
  }

  Future<String?> _showHalqaSelectionDialog(BuildContext context, List<String> halqas) {
    String? selectedHalqa;
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Halqa'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: halqas
              .map((halqa) => RadioListTile<String>(
                    title: Text(halqa),
                    value: halqa,
                    groupValue: selectedHalqa,
                    onChanged: (value) {
                      selectedHalqa = value;
                      Navigator.pop(context, value);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }








void _showApproveDialogWithBothHalqas(BuildContext context, String naHalqa, String paHalqa) {
  final formattedDate = DateFormat('dd-MMM-yyyy').format(DateTime.now());
  final formattedTime = DateFormat('hh:mm a').format(DateTime.now());
  final TextEditingController privateKeyController = TextEditingController();

  showDialog(
    context: context,
    builder: (context) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            color: Colors.green,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 50),
                const SizedBox(height: 10),
                const Text(
                  'Confirm Approval',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  'The assigned halqas are:\n $naHalqa\n $paHalqa',
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text(
                  'Please provide the Private Key to confirm approval.',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: privateKeyController,
                  decoration: const InputDecoration(
                    labelText: 'Private Key',
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true, // Hides the input for security
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context); // Close the dialog
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                      child: const Text('Cancel', style: TextStyle(fontSize: 16)),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        if (privateKeyController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Private Key is required!')),
                          );
                          return;
                        }

                        // Proceed with approval and store the data, including the private key
                        FirebaseFirestore.instance.collection('approved_voters').doc(documentId).set({
                          ...voter,
                          'status': 'Approved',
                          'naHalqa': naHalqa,
                          'paHalqa': paHalqa,
                          'privateKey': privateKeyController.text, // Store the private key
                          'approvalDate': formattedDate,
                          'approvalTime': formattedTime,
                        }).then((_) {
                          FirebaseFirestore.instance.collection('pending_voters').doc(documentId).delete();
                          Navigator.pop(context); // Close approval dialog
                          Navigator.pop(context); // Close detail page
                        });
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      child: const Text('OK', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}


  void _showRejectDialog(BuildContext context) {
    final TextEditingController otherReasonController = TextEditingController();
    String? selectedReason;
    final formattedDate = DateFormat('dd-MMM-yyyy').format(DateTime.now());
    final formattedTime = DateFormat('hh:mm a').format(DateTime.now());

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  color: Colors.red,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: const [
                      Icon(Icons.cancel, color: Colors.white, size: 50),
                      SizedBox(height: 10),
                      Text(
                        'Confirm Rejection',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Reason',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          'Invalid CNIC',
                          'Incorrect Information',
                          'Incomplete Details',
                          'Other',
                        ]
                            .map((reason) => DropdownMenuItem(
                                  value: reason,
                                  child: Text(reason),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedReason = value;
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      if (selectedReason == 'Other')
                        TextField(
                          controller: otherReasonController,
                          decoration: const InputDecoration(
                            labelText: 'Specify Reason',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            if (selectedReason == null ||
                                (selectedReason == 'Other' && otherReasonController.text.isEmpty)) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please provide a reason for rejection.')),
                              );
                              return;
                            }

                            _showRejectConfirmationDialog(
                              context,
                              () {
                                FirebaseFirestore.instance.collection('rejected_voters').doc(documentId).set({
                                  ...voter,
                                  'status': 'Rejected',
                                  'rejectionReason': selectedReason == 'Other'
                                      ? otherReasonController.text
                                      : selectedReason,
                                  'rejectionDate': formattedDate,
                                  'rejectionTime': formattedTime,
                                }).then((_) {
                                  FirebaseFirestore.instance.collection('pending_voters').doc(documentId).delete();
                                  Navigator.pop(context); // Close rejection dialog
                                  Navigator.pop(context); // Close details page
                                });
                              },
                            );
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                          child: const Text('Submit'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showRejectConfirmationDialog(BuildContext context, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              color: Colors.red,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: const [
                  Icon(Icons.warning, color: Colors.white, size: 50),
                  SizedBox(height: 10),
                  Text(
                    'Confirm Submission',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    'Are you sure you want to reject this voter?',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context); // Close confirmation dialog
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                        child: const Text('No', style: TextStyle(fontSize: 16)),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context); // Close confirmation dialog
                          onConfirm(); // Proceed with rejection
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                        child: const Text('Yes', style: TextStyle(fontSize: 16)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}





class ApprovedVoterDetails extends StatelessWidget {
  final Map<String, dynamic> voter;
  final String documentId;

  const ApprovedVoterDetails({
    required this.voter,
    required this.documentId,
    Key? key,
  }) : super(key: key);

  String _defaultToNA(dynamic value) {
    return value?.toString() ?? 'N/A';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Approved Voter Details',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: const Color.fromARGB(255, 0, 0, 81),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailItem(
                    'Full Name',
                    '${_defaultToNA(voter['firstName'])} ${_defaultToNA(voter['lastName'])}'),
                _detailItem('CNIC', _defaultToNA(voter['cnic'])),
                _detailItem('Date of Birth', _defaultToNA(voter['dateOfBirth'])),
                _detailItem('CNIC Issue Date', _defaultToNA(voter['cnicIssueDate'])),
                _detailItem('CNIC Expiry Date', _defaultToNA(voter['cnicExpiryDate'])),
                _detailItem('Gender', _defaultToNA(voter['gender'])),
                _detailItem('Phone', _defaultToNA(voter['phone'])),
                _detailItem('Email', _defaultToNA(voter['email'])),
                _detailItem('Current Address', _defaultToNA(voter['currentAddress'])),
                _detailItem('Permanent Address', _defaultToNA(voter['permanentAddress'])),
                _detailItem('City', _defaultToNA(voter['city'])),
                _detailItem('District', _defaultToNA(voter['district'])),
                _detailItem('Province', _defaultToNA(voter['province'])),
                _detailItem(
                    'Voting Preference', _defaultToNA(voter['votingPreference'])),
                _detailItem('Citizen Status', _defaultToNA(voter['citizenStatus'])),
                _detailItem('Approval Date', _defaultToNA(voter['approvalDate'])),
                _detailItem('Approval Time', _defaultToNA(voter['approvalTime'])),
                _detailItem('NA Halqa', _defaultToNA(voter['naHalqa'])),
                _detailItem('PA Halqa', _defaultToNA(voter['paHalqa'])),
                const Divider(),
                _buildProfileImageSection(
                    context, 'Profile Image', voter['profileImage']),
                _buildCNICImageSection(
                    context, 'CNIC Front Image', voter['cnicFrontImage']),
                _buildCNICImageSection(
                    context, 'CNIC Back Image', voter['cnicBackImage']),
                const SizedBox(height: 100), // Extra padding
              ],
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Divider(height: 1, thickness: 1, color: Colors.grey),
                Container(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 8),
                    child: SizedBox(
                      width: 180, // Custom width
                      child: ElevatedButton(
                        onPressed: () => _showRejectDialog(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:  Colors.red,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: const BorderSide(color: Colors.black, width: 1),
                          ),
                          elevation: 5,
                        ),
                        child: const Text(
                          'Reject',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.0,
                            color:Colors.white,
                          ),
                        ),
                      ),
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

  Widget _detailItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 18),
          ),
          const Divider(),
        ],
      ),
    );
  }

  Widget _buildProfileImageSection(BuildContext context, String title, String? imageUrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (imageUrl != null && imageUrl.isNotEmpty)
          GestureDetector(
            onTap: () => _showFullImage(context, imageUrl),
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black, width: 2),
              ),
              child: Image.network(imageUrl, fit: BoxFit.cover),
            ),
          )
        else
          const Text('No image available', style: TextStyle(color: Colors.red)),
        const Divider(),
      ],
    );
  }

  Widget _buildCNICImageSection(BuildContext context, String title, String? imageUrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (imageUrl != null && imageUrl.isNotEmpty)
          GestureDetector(
            onTap: () => _showFullImage(context, imageUrl),
            child: Container(
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black, width: 2),
              ),
              child: Image.network(imageUrl, fit: BoxFit.cover),
            ),
          )
        else
          const Text('No image available', style: TextStyle(color: Colors.red)),
        const Divider(),
      ],
    );
  }

  void _showFullImage(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: InteractiveViewer(
          child: Image.network(imageUrl, fit: BoxFit.contain),
        ),
      ),
    );
  }



  void _showRejectDialog(BuildContext context) {
    String? selectedReason;
    final TextEditingController otherReasonController = TextEditingController();
    final formattedDate = DateFormat('dd-MMM-yyyy').format(DateTime.now());
    final formattedTime = DateFormat('hh:mm a').format(DateTime.now());

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  color: Colors.red,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: const [
                      Icon(Icons.cancel, color: Colors.white, size: 50),
                      SizedBox(height: 10),
                      Text(
                        'Confirm Rejection',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Reason',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          'Invalid CNIC',
                          'Incorrect Information',
                          'Incomplete Details',
                          'Other',
                        ]
                            .map((reason) => DropdownMenuItem(
                                  value: reason,
                                  child: Text(reason),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedReason = value;
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      if (selectedReason == 'Other')
                        TextField(
                          controller: otherReasonController,
                          decoration: const InputDecoration(
                            labelText: 'Specify Reason',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: 200,
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () {
                            if (selectedReason == null ||
                                (selectedReason == 'Other' && otherReasonController.text.isEmpty)) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please provide a reason for rejection.')),
                              );
                              return;
                            }

                            _showRejectConfirmationDialog(
                              context,
                              () {
                                FirebaseFirestore.instance.collection('rejected_voters').doc(documentId).set({
                                  ...voter,
                                  'status': 'Rejected',
                                  'rejectionReason': selectedReason == 'Other'
                                      ? otherReasonController.text
                                      : selectedReason,
                                  'rejectionDate': formattedDate,
                                  'rejectionTime': formattedTime,
                                }).then((_) {
                                  FirebaseFirestore.instance
                                      .collection('approved_voters')
                                      .doc(documentId)
                                      .delete();

                                  Navigator.pop(context); // Close rejection dialog
                                  Navigator.pop(context); // Close details page
                                });
                              },
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Submit', style: TextStyle(fontSize: 16)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showRejectConfirmationDialog(BuildContext context, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              color: Colors.red,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: const [
                  Icon(Icons.warning, color: Colors.white, size: 50),
                  SizedBox(height: 10),
                  Text(
                    'Confirm Submission',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    'Are you sure you want to reject this voter?',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context); // Close confirmation dialog
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('No', style: TextStyle(fontSize: 16)),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context); // Close confirmation dialog
                          onConfirm(); // Proceed with rejection
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Yes', style: TextStyle(fontSize: 16)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}






class RejectedVoterDetails extends StatelessWidget {
  final Map<String, dynamic> voter;
  final String documentId;

  const RejectedVoterDetails({
    required this.voter,
    required this.documentId,
    Key? key,
  }) : super(key: key);

  String _defaultToNA(dynamic value) {
    return value?.toString() ?? 'N/A';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Rejected Voter Details',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: const Color.fromARGB(255, 0, 0, 81),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detailItem('Full Name', '${_defaultToNA(voter['firstName'])} ${_defaultToNA(voter['lastName'])}'),
            _detailItem('CNIC', _defaultToNA(voter['cnic'])),
            _detailItem('Date of Birth', _defaultToNA(voter['dateOfBirth'])),
            _detailItem('Gender', _defaultToNA(voter['gender'])),
            _detailItem('Phone', _defaultToNA(voter['phone'])),
            _detailItem('Email', _defaultToNA(voter['email'])),
            _detailItem('Current Address', _defaultToNA(voter['currentAddress'])),
            _detailItem('Permanent Address', _defaultToNA(voter['permanentAddress'])),
            _detailItem('City', _defaultToNA(voter['city'])),
            _detailItem('District', _defaultToNA(voter['district'])),
            _detailItem('Province', _defaultToNA(voter['province'])),
            _detailItem('Rejection Reason', _defaultToNA(voter['rejectionReason'])),
            _detailItem('Rejection Date', _defaultToNA(voter['rejectionDate'])),
            _detailItem('Rejection Time', _defaultToNA(voter['rejectionTime'])),
            const Divider(),
            _buildProfileImageSection(context, 'Profile Image', voter['profileImage']),
            _buildCNICImageSection(context, 'CNIC Front Image', voter['cnicFrontImage']),
            _buildCNICImageSection(context, 'CNIC Back Image', voter['cnicBackImage']),
            const SizedBox(height: 50), // Extra padding at the bottom
          ],
        ),
      ),
    );
  }

  Widget _detailItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 18),
          ),
          const Divider(),
        ],
      ),
    );
  }

  Widget _buildProfileImageSection(BuildContext context, String title, String? imageUrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (imageUrl != null && imageUrl.isNotEmpty)
          GestureDetector(
            onTap: () => _showFullImage(context, imageUrl),
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black, width: 2),
              ),
              child: Image.network(imageUrl, fit: BoxFit.cover),
            ),
          )
        else
          const Text(
            'No image available',
            style: TextStyle(color: Colors.red),
          ),
        const Divider(),
      ],
    );
  }

  Widget _buildCNICImageSection(BuildContext context, String title, String? imageUrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (imageUrl != null && imageUrl.isNotEmpty)
          GestureDetector(
            onTap: () => _showFullImage(context, imageUrl),
            child: Container(
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black, width: 2),
              ),
              child: Image.network(imageUrl, fit: BoxFit.cover),
            ),
          )
        else
          const Text(
            'No image available',
            style: TextStyle(color: Colors.red),
          ),
        const Divider(),
      ],
    );
  }

  void _showFullImage(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: InteractiveViewer(
          child: Image.network(imageUrl, fit: BoxFit.contain),
        ),
      ),
    );
  }
}


























