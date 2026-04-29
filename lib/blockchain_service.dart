// ignore_for_file: avoid_print

import 'package:web3dart/web3dart.dart' as web3;
import 'package:http/http.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BlockchainService {
  final String _rpcUrl = "http://127.0.0.1:7545"; // Ganache RPC URL
  final String _contractAddress = "0x007Ba55137D27bA22352f548674E23E202BAaa36"; // Contract address

  late web3.Web3Client _client;
  late web3.Credentials credentials;
  late web3.EthereumAddress contractAddress;

  final String _contractABI = '''
  [
    {
      "inputs": [
        { "internalType": "string", "name": "_voterName", "type": "string" },
        { "internalType": "string", "name": "_voterCnic", "type": "string" },
        { "internalType": "string", "name": "_email", "type": "string" },
        { "internalType": "string", "name": "_country", "type": "string" },
        { "internalType": "string", "name": "_votingDate", "type": "string" },
        { "internalType": "string", "name": "_votingTime", "type": "string" },
        { "internalType": "string", "name": "_naHalqa", "type": "string" },
        {
          "components": [
            { "internalType": "string", "name": "candidateName", "type": "string" },
            { "internalType": "string", "name": "partyName", "type": "string" },
            { "internalType": "string", "name": "symbolName", "type": "string" }
          ],
          "internalType": "struct VotingContract.Candidate",
          "name": "_naCandidate",
          "type": "tuple"
        },
        { "internalType": "string", "name": "_paHalqa", "type": "string" },
        {
          "components": [
            { "internalType": "string", "name": "candidateName", "type": "string" },
            { "internalType": "string", "name": "partyName", "type": "string" },
            { "internalType": "string", "name": "symbolName", "type": "string" }
          ],
          "internalType": "struct VotingContract.Candidate",
          "name": "_paCandidate",
          "type": "tuple"
        }
      ],
      "name": "castVote",
      "outputs": [],
      "stateMutability": "nonpayable",
      "type": "function"
    }
  ]
  ''';

  BlockchainService(String userEmail) {
    _client = web3.Web3Client(_rpcUrl, Client());
    contractAddress = web3.EthereumAddress.fromHex(_contractAddress);
    _initializeCredentials(userEmail);
  }

  Future<void> _initializeCredentials(String userEmail) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('approved_voters')
        .doc(userEmail)
        .get();

    if (snapshot.exists && snapshot.data() != null) {
      final privateKey = snapshot.data()!['private_key'];
      if (privateKey != null && privateKey.isNotEmpty) {
        credentials = web3.EthPrivateKey.fromHex(privateKey);
      } else {
        throw Exception("Private key not found for the user.");
      }
    } else {
      throw Exception("User not approved or private key not found.");
    }
  }

  Future<void> castVote(
    String voterName,
    String voterCnic,
    String email,
    String country,
    String votingDate,
    String votingTime,
    String naHalqa,
    List<String> naCandidateDetails,
    String paHalqa,
    List<String> paCandidateDetails,
  ) async {
    final contract = web3.DeployedContract(
      web3.ContractAbi.fromJson(_contractABI, "VotingContract"),
      contractAddress,
    );

    final castVoteFunction = contract.function('castVote');

    try {
      await _client.sendTransaction(
        credentials,
        web3.Transaction.callContract(
          contract: contract,
          function: castVoteFunction,
          parameters: [
            voterName,
            voterCnic,
            email,
            country,
            votingDate,
            votingTime,
            naHalqa,
            naCandidateDetails,
            paHalqa,
            paCandidateDetails
          ],
        ),
        chainId: 1337,
      );

      print('Vote cast successfully.');
    } catch (e) {
      print('Error casting vote: $e');
      rethrow;
    }
  }
}
