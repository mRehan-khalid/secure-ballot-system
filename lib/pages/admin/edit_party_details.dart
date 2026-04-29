import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class EditPartyDetailsPage extends StatefulWidget {
  const EditPartyDetailsPage({super.key});

  @override
  _EditPartyDetailsPageState createState() => _EditPartyDetailsPageState();
}

class _EditPartyDetailsPageState extends State<EditPartyDetailsPage> {
  List<Map<String, dynamic>> partyDetails = [];

  @override
  void initState() {
    super.initState();
    _fetchPartyDetails();
  }

  Future<void> _fetchPartyDetails() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('Party_details').get();

    setState(() {
      partyDetails = snapshot.docs
          .map((doc) => {
                'id': doc.id,
                'data': doc.data(),
              })
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Party Details'),
        backgroundColor: const Color.fromARGB(255, 0, 0, 81),
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: partyDetails.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: partyDetails.length,
              itemBuilder: (context, index) {
                final party = partyDetails[index];
                return _buildPartyCard(party['id'], party['data']);
              },
            ),
    );
  }

  Widget _buildPartyCard(String partyId, Map<String, dynamic> partyData) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        title: Text(
          partyId,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: const Icon(Icons.edit, color: Colors.blue),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PartyEditDetailsPage(
                partyId: partyId,
                partyData: partyData,
              ),
            ),
          );
        },
      ),
    );
  }
}

class PartyEditDetailsPage extends StatefulWidget {
  final String partyId;
  final Map<String, dynamic> partyData;

  PartyEditDetailsPage({super.key, required this.partyId, required this.partyData});

  @override
  _PartyEditDetailsPageState createState() => _PartyEditDetailsPageState();
}

class _PartyEditDetailsPageState extends State<PartyEditDetailsPage> {
  String? selectedPartySymbol;
  File? partyFlagImage;
  File? partySymbolImage;
  final picker = ImagePicker();

  bool isSubmitting = false;
  bool hasChanges = false;

  String flagMessage = '';
  String symbolMessage = '';

  final List<String> allSymbols = [
    'Bat',
    'Tiger',
    'Arrow',
    'Kite',
    'Lantern',
    'Book',
    'Crane',
    'Cow',
    'Scale'
  ];

  @override
  void initState() {
    super.initState();
    selectedPartySymbol = widget.partyData['partySymbol'];
    if (!allSymbols.contains(selectedPartySymbol)) {
      allSymbols.add(selectedPartySymbol!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Details for ${widget.partyId}'),
        backgroundColor: const Color.fromARGB(255, 0, 0, 81),
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDisplayRow('Party Name', widget.partyId),
            const Divider(),
            _buildInteractiveImageRow(
              'Party Flag',
              widget.partyData['flagUrl'],
              isSquare: false,
              message: flagMessage,
            ),
            const Divider(),
            _buildSymbolRow(),
            const Divider(),
            _buildInteractiveImageRow(
              'Party Symbol',
              widget.partyData['symbolUrl'],
              isSquare: true,
              message: symbolMessage,
            ),
            const SizedBox(height: 20),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildDisplayRow(String label, dynamic value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(value.toString()),
      ],
    );
  }

  Widget _buildInteractiveImageRow(String label, dynamic imageUrl,
      {required bool isSquare, required String message}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Stack(
          children: [
            GestureDetector(
              onTap: () {
                _showImageOptions(imageUrl, label);
              },
              child: Container(
                width: isSquare ? 150 : 300,
                height: 150,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  image: DecorationImage(
                    image: partyFlagImage != null && !isSquare
                        ? FileImage(partyFlagImage!)
                        : partySymbolImage != null && isSquare
                            ? FileImage(partySymbolImage!)
                            : NetworkImage(imageUrl) as ImageProvider,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.camera_alt, size: 20, color: Color.fromARGB(255, 100, 0, 100)),
                onPressed: () async {
                  final pickedFile =
                      await picker.pickImage(source: ImageSource.gallery);
                  if (pickedFile != null) {
                    setState(() {
                      if (isSquare) {
                        partySymbolImage = File(pickedFile.path);
                        symbolMessage = 'Party Symbol Photo Updated Successfully';
                      } else {
                        partyFlagImage = File(pickedFile.path);
                        flagMessage = 'Party Flag Photo Updated Successfully';
                      }
                      hasChanges = true;
                    });
                  }
                },
              ),
            ),
          ],
        ),
        if (message.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              message,
              style: const TextStyle(color: Colors.green, fontSize: 12),
            ),
          ),
      ],
    );
  }

  void _showImageOptions(dynamic imageUrl, String label) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('$label Options'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.visibility),
                title: Text('View $label'),
                onTap: () {
                  Navigator.pop(context);
                  _viewImage(imageUrl);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Change Photo'),
                onTap: () async {
                  Navigator.pop(context);
                  final pickedFile =
                      await picker.pickImage(source: ImageSource.gallery);
                  if (pickedFile != null) {
                    setState(() {
                      if (label.contains('Flag')) {
                        partyFlagImage = File(pickedFile.path);
                        flagMessage = '$label Updated Successfully';
                      } else {
                        partySymbolImage = File(pickedFile.path);
                        symbolMessage = '$label Updated Successfully';
                      }
                      hasChanges = true;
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

  void _viewImage(dynamic imageUrl) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          child: Image.network(imageUrl),
        );
      },
    );
  }

  Widget _buildSymbolRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Party Symbol:', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(selectedPartySymbol ?? 'None'),
            IconButton(
              icon: const Icon(Icons.edit, color: Color.fromARGB(255, 100, 0, 100)),
              onPressed: _showSymbolEditDialog,
            ),
          ],
        ),
        if (symbolMessage.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              symbolMessage,
              style: const TextStyle(color: Colors.green, fontSize: 12),
            ),
          ),
      ],
    );
  }

  void _showSymbolEditDialog() async {
    String? tempSelectedSymbol = selectedPartySymbol;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Edit Party Symbol'),
              content: DropdownButton<String>(
                value: tempSelectedSymbol,
                items: allSymbols.map((symbol) {
                  return DropdownMenuItem(
                    value: symbol,
                    child: Text(symbol),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    tempSelectedSymbol = value;
                  });
                },
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      selectedPartySymbol = tempSelectedSymbol;
                      hasChanges = true;
                    });
                    Navigator.pop(context);
                    _showChangeMessage();
                  },
                  child: const Text('Confirm'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showChangeMessage() {
    setState(() {
      symbolMessage = 'Party Symbol Updated Successfully!';
    });
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ElevatedButton.icon(
          onPressed: hasChanges ? _submitChanges : null,
          style: ElevatedButton.styleFrom(
            backgroundColor:
                hasChanges ? const Color.fromARGB(255, 0, 0, 81) : Colors.grey,
          ),
          icon: const Icon(Icons.save, color: Colors.white),
          label: const Text('Save Changes', style: TextStyle(color: Colors.white)),
        ),
        ElevatedButton.icon(
          onPressed: _confirmDelete,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
          ),
          icon: const Icon(Icons.delete, color: Colors.white),
          label: const Text('Delete Party', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Future<void> _submitChanges() async {
    setState(() => isSubmitting = true);

    try {
      await FirebaseFirestore.instance
          .collection('Party_details')
          .doc(widget.partyId)
          .update({
        'partySymbol': selectedPartySymbol,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Party details updated successfully!')),
      );
      setState(() {
        hasChanges = false;
        symbolMessage = '';
        flagMessage = '';
      });
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  Future<void> _confirmDelete() async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirm Deletion'),
          content: Text(
              'Are you sure you want to delete ${widget.partyId}? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Yes'),
            ),
          ],
        );
      },
    );

    if (confirm) {
      await FirebaseFirestore.instance
          .collection('Party_details')
          .doc(widget.partyId)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.partyId} deleted successfully!')),
      );
      Navigator.pop(context);
    }
  }
}
