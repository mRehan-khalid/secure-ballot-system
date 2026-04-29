import 'package:web3dart/web3dart.dart' as web3;
import 'package:http/http.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FetchingService {
  final String _rpcUrl = "http://127.0.0.1:7545"; // Ganache RPC URL
  final String _contractAddress = "0x007Ba55137D27bA22352f548674E23E202BAaa36"; // Contract address

  late web3.Web3Client _client;
  late web3.Credentials credentials;
  late web3.EthereumAddress contractAddress;

  final String _contractABI = '''
  [
    {
      "inputs": [
        { "internalType": "string", "name": "_halqaNumber", "type": "string" },
        { "internalType": "bool", "name": "isNationalAssembly", "type": "bool" }
      ],
      "name": "getHalqaResults",
      "outputs": [
        {
          "components": [
            { "internalType": "string", "name": "candidateName", "type": "string" },
            { "internalType": "string", "name": "partyName", "type": "string" },
            { "internalType": "string", "name": "symbolName", "type": "string" }
          ],
          "internalType": "struct VotingContract.Candidate[]",
          "name": "candidates",
          "type": "tuple[]"
        },
        { "internalType": "uint256[]", "name": "votes", "type": "uint256[]" }
      ],
      "stateMutability": "view",
      "type": "function"
    }
  ]
  ''';

  FetchingService(String userEmail) {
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

 Future<List<Map<String, dynamic>>> getHalqaResults(String halqaNumber, bool isNationalAssembly) async {
  final contract = web3.DeployedContract(
    web3.ContractAbi.fromJson(_contractABI, "VotingContract"),
    contractAddress,
  );

  final getHalqaResultsFunction = contract.function('getHalqaResults');

  try {
    final result = await _client.call(
      contract: contract,
      function: getHalqaResultsFunction,
      params: [halqaNumber, isNationalAssembly],
    );

    if (result.isEmpty || result[0].isEmpty || result[1].isEmpty) {
      throw Exception("No results found for the selected halqa.");
    }

    List<dynamic> candidates = result[0];
    List<dynamic> voteCounts = result[1];

    return List.generate(candidates.length, (index) {
      final candidate = candidates[index];
      return {
        "candidateName": candidate[0] as String,
        "partyName": candidate[1] as String,
        "symbolName": candidate[2] as String,
        "votes": (voteCounts[index] as BigInt).toInt(),
      };
    });
  } catch (e) {
    print("Error fetching halqa results: $e");
    rethrow;
  }
}
}