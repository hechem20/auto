import 'dart:convert'; 
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart' as http; 
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'dart:typed_data';

class RegisterPage extends StatefulWidget {
  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController nomprenom = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController walletController = TextEditingController(); 
  
  // Default to Manufacturer
  String selectedRole = "Manufacturer"; 
  bool isLoading = false; 

  // AI Variables
  XFile? _documentImage;
  bool _isVerifyingAI = false;
  bool _isIdentityVerified = false;
  String _aiFeedback = "";

  // RPC Config
  String get rpcUrl {
    if (kIsWeb) return "https://ethereum-sepolia-rpc.publicnode.com";
    return "http://10.0.2.2:7545";
  }

  final String contractAddress = "0xCD4184E84FbAC28c7aB1BE4845b106fc0eD34De3";
  final String privateKey = "dae4dc217152f3928a177361d2b44b516d516cb4818402e13b48552dd4f3641a";

  Future<void> _pickDocument() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _documentImage = image;
        _isIdentityVerified = false;
        _aiFeedback = "";
      });
      _verifyDocumentWithRealHybridAI(image);
    }
  }

  Future<void> _verifyDocumentWithRealHybridAI(XFile imageFile) async {
    setState(() => _isVerifyingAI = true);
    String scannedText = "";

    try {
      if (kIsWeb) {
        scannedText = await _analyzeImageOnWeb(imageFile);
      } else {
        final inputImage = InputImage.fromFilePath(imageFile.path);
        final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
        final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
        scannedText = recognizedText.text;
        textRecognizer.close();
      }

      print("Extracted Text: $scannedText");

      bool isValid = false;
      String lowerText = scannedText.toLowerCase();
      
      // Keywords for verification
      if (lowerText.contains("formation") || 
          lowerText.contains("attestation") || 
          lowerText.contains("industrielle") ||  
          lowerText.contains("mecanique") || 
          lowerText.contains("constructeur") ||
          lowerText.contains("republic") || 
          lowerText.contains("license")) {
        isValid = true;
      }

      setState(() {
        _isVerifyingAI = false;
        _isIdentityVerified = isValid;
        _aiFeedback = isValid 
            ? "Document verified successfully ✅" 
            : "Failed: No clear official data found ❌";
      });

    } catch (e) {
      print("AI Error: $e");
      setState(() {
        _isVerifyingAI = false;
        _aiFeedback = "Verification error: $e";
      });
    }
  }

  Future<String> _analyzeImageOnWeb(XFile image) async {
    try {
      print("🌐 Starting Web OCR...");
      Uint8List bytes = await image.readAsBytes();
      String base64Image = "data:image/jpeg;base64," + base64Encode(bytes);
      var url = Uri.parse('https://corsproxy.io/?https://api.ocr.space/parse/image');

      var response = await http.post(url, body: {
        'base64Image': base64Image,
        'apikey': 'helloworld', 
        'language': 'eng', // Changed to English default
        'isOverlayRequired': 'false',
        'OCREngine': '1',       
        'scale': 'true', 
        'detectOrientation': 'true',
      });

      if (response.statusCode == 200) {
        var jsonResponse = jsonDecode(response.body);
        if (jsonResponse['IsErroredOnProcessing'] == true) {
           return "";
        }
        if (jsonResponse['ParsedResults'] != null && jsonResponse['ParsedResults'].isNotEmpty) {
          return jsonResponse['ParsedResults'][0]['ParsedText'];
        }
      }
    } catch (e) {
      print("❌ Web OCR Exception: $e");
    }
    return "";
  }

  Future<void> registerUser(String nom, String email, String password, String role, String wallet) async {
    setState(() => isLoading = true);
    try {
      final client = Web3Client(rpcUrl, http.Client()); 
      final credentials = EthPrivateKey.fromHex(privateKey);

      final String contractAbi = '''
      [
        {
          "inputs": [
            { "internalType": "string", "name": "email", "type": "string" },
            { "internalType": "string", "name": "password", "type": "string" },
            { "internalType": "string", "name": "role", "type": "string" },
            { "internalType": "string", "name": "wallet", "type": "string" }
          ],
          "name": "addItem",
          "outputs": [],
          "stateMutability": "nonpayable",
          "type": "function"
        }
      ]
      ''';

      final contract = DeployedContract(
        ContractAbi.fromJson(contractAbi, "Auth"),
        EthereumAddress.fromHex(contractAddress),
      );

      final function = contract.function("addItem");

      final transaction = Transaction.callContract(
        contract: contract,
        function: function,
        parameters: [email, password, role, wallet],
        maxGas: 1000000,
      );

      final txHash = await client.sendTransaction(
        credentials,
        transaction,
        chainId: 11155111, // Sepolia Chain ID
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Registration Successful!"), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      print('Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Only Manufacturer and Mechanic need document verification
    bool needsVerification = (selectedRole == 'Manufacturer' || selectedRole == 'Mechanic');
    // Only Seller needs Wallet Address
    bool needsWallet = (selectedRole == 'Seller');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text("AutoLedger AI"), backgroundColor: Colors.blue),
      body: Center(
        child: Container(
          constraints: BoxConstraints(maxWidth: 600),
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                if (kIsWeb) 
                  Text("Web Mode (Online AI) 🌐", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                
                SizedBox(height: 20),
                TextField(
                  controller: nomprenom,
                  decoration: InputDecoration(labelText: "Full Name", border: OutlineInputBorder()),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(labelText: "Email", border: OutlineInputBorder()),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(labelText: "Password", border: OutlineInputBorder()),
                ),
                SizedBox(height: 16),
                
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  items: ["Manufacturer", "Seller", "Mechanic"]
                      .map((role) => DropdownMenuItem(value: role, child: Text(role)))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedRole = value!;
                      _isIdentityVerified = false;
                      _documentImage = null;
                      _aiFeedback = "";
                    });
                  },
                  decoration: InputDecoration(labelText: "Role", border: OutlineInputBorder()),
                ),
                SizedBox(height: 16),

                // ✅ SHOW WALLET ONLY IF SELLER
                if (needsWallet) ...[
                  TextField(
                    controller: walletController,
                    decoration: InputDecoration(
                      labelText: "Wallet Address (0x...)", 
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.account_balance_wallet)
                    ),
                  ),
                  SizedBox(height: 24),
                ],

                // SHOW DOCUMENT VERIFICATION ONLY IF MANUFACTURER OR MECHANIC
                if (needsVerification) ...[
                  Container(
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      border: Border.all(color: Colors.blue),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        Text("Smart Document Verification", style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 10),
                        if (_documentImage == null)
                          ElevatedButton.icon(
                            onPressed: _pickDocument,
                            icon: Icon(Icons.upload),
                            label: Text("Scan Official Document"),
                          )
                        else
                          Column(
                            children: [
                              Text("Analyzing...", style: TextStyle(fontStyle: FontStyle.italic)),
                              SizedBox(height: 10),
                              if (_isVerifyingAI)
                                CircularProgressIndicator()
                              else
                                Text(
                                  _aiFeedback,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: _isIdentityVerified ? Colors.green : Colors.red,
                                    fontWeight: FontWeight.bold
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24),
                ],

                ElevatedButton(
                  // Disable button if verification needed and failed
                  onPressed: (isLoading || (needsVerification && !_isIdentityVerified))
                      ? null
                      : () {
                          registerUser(
                            nomprenom.text,
                            emailController.text,
                            passwordController.text,
                            selectedRole,
                            // Pass wallet only if Seller, else empty string
                            needsWallet ? walletController.text : "", 
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    minimumSize: Size(double.infinity, 50),
                  ),
                  child: isLoading
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text("Sign Up", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}