import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart'; 
import 'package:web3dart/web3dart.dart';

// ==========================================================
// 1. BLOCKCHAIN SERVICE (LOGIC)
// ==========================================================

class BlockchainService {
  // ⚠️ GANACHE CONFIGURATION
  // Android Emulator: 10.0.2.2 | iOS/Web: 127.0.0.1
  static const String _rpcUrl = "https://ethereum-sepolia-rpc.publicnode.com"; 
  
  // PRIVATE KEY
  static const String _privateKey = "dae4dc217152f3928a177361d2b44b516d516cb4818402e13b48552dd4f3641a"; 

  // CONTRACT ADDRESS
  static const String _contractAddress = "0xcCF0352Cf3Abf93E8F7572b14e9723FbB6B46909";

  late Web3Client _client;

  BlockchainService() {
    _client = Web3Client(_rpcUrl, Client());
  }

  // --- FUNCTION 1: GET INFO (Read) ---
  Future<List<dynamic>> getCar(String vin) async {
    try {
      DeployedContract contract = await _loadContract();
      final function = contract.function('getCarDetails');
      
      // Read-only call
      final result = await _client.call(
        contract: contract, 
        function: function, 
        params: [vin]
      );
      
      return result;
    } catch (e) {
      print("Error getCar: $e");
      return []; 
    }
  }

  // --- FUNCTION 2: ADD SERVICE LOG (Write) ---
  Future<String> addServiceLog(String vin, int mileage, String serviceType, String notes) async {
    try {
      EthPrivateKey credentials = EthPrivateKey.fromHex(_privateKey);
      DeployedContract contract = await _loadContract();
      final function = contract.function('addServiceLog');

      // Send Transaction
      final result = await _client.sendTransaction(
        credentials,
        Transaction.callContract(
          contract: contract,
          function: function,
          parameters: [
            vin,
            BigInt.from(mileage), 
            serviceType,
            notes
          ],
        ),
        chainId: 11155111,
      );
      return result; 
    } catch (e) {
      print("Error addServiceLog: $e");
      rethrow;
    }
  }

  // --- FUNCTION 3: LOAD ABI ---
  Future<DeployedContract> _loadContract() async {
    String abiString = '''
 [
    {
        "anonymous": false,
        "inputs": [
            {
                "indexed": true,
                "internalType": "string",
                "name": "vin",
                "type": "string"
            },
            {
                "indexed": false,
                "internalType": "uint256",
                "name": "price",
                "type": "uint256"
            },
            {
                "indexed": false,
                "internalType": "address",
                "name": "seller",
                "type": "address"
            }
        ],
        "name": "AdPosted",
        "type": "event"
    },
    {
        "anonymous": false,
        "inputs": [
            {
                "indexed": true,
                "internalType": "string",
                "name": "vin",
                "type": "string"
            }
        ],
        "name": "AdRemoved",
        "type": "event"
    },
    {
        "anonymous": false,
        "inputs": [
            {
                "indexed": true,
                "internalType": "string",
                "name": "vin",
                "type": "string"
            },
            {
                "indexed": false,
                "internalType": "string",
                "name": "brand",
                "type": "string"
            },
            {
                "indexed": false,
                "internalType": "string",
                "name": "model",
                "type": "string"
            },
            {
                "indexed": false,
                "internalType": "uint256",
                "name": "timestamp",
                "type": "uint256"
            }
        ],
        "name": "CarRegistered",
        "type": "event"
    },
    {
        "anonymous": false,
        "inputs": [
            {
                "indexed": true,
                "internalType": "string",
                "name": "vin",
                "type": "string"
            },
            {
                "indexed": false,
                "internalType": "uint256",
                "name": "newMileage",
                "type": "uint256"
            },
            {
                "indexed": false,
                "internalType": "string",
                "name": "serviceType",
                "type": "string"
            },
            {
                "indexed": false,
                "internalType": "string",
                "name": "notes",
                "type": "string"
            },
            {
                "indexed": false,
                "internalType": "uint256",
                "name": "timestamp",
                "type": "uint256"
            }
        ],
        "name": "ServiceLogged",
        "type": "event"
    },
    {
        "inputs": [
            {
                "internalType": "string",
                "name": "_vin",
                "type": "string"
            },
            {
                "internalType": "uint256",
                "name": "_newMileage",
                "type": "uint256"
            },
            {
                "internalType": "string",
                "name": "_serviceType",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "_notes",
                "type": "string"
            }
        ],
        "name": "addServiceLog",
        "outputs": [],
        "stateMutability": "nonpayable",
        "type": "function"
    },
    {
        "inputs": [
            {
                "internalType": "uint256",
                "name": "",
                "type": "uint256"
            }
        ],
        "name": "allVins",
        "outputs": [
            {
                "internalType": "string",
                "name": "",
                "type": "string"
            }
        ],
        "stateMutability": "view",
        "type": "function"
    },
    {
        "inputs": [
            {
                "internalType": "string",
                "name": "",
                "type": "string"
            }
        ],
        "name": "carAds",
        "outputs": [
            {
                "internalType": "uint256",
                "name": "price",
                "type": "uint256"
            },
            {
                "internalType": "string",
                "name": "phone",
                "type": "string"
            },
            {
                "internalType": "uint256",
                "name": "mileage",
                "type": "uint256"
            },
            {
                "internalType": "string",
                "name": "description",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "image",
                "type": "string"
            },
            {
                "internalType": "bool",
                "name": "isActive",
                "type": "bool"
            },
            {
                "internalType": "address",
                "name": "seller",
                "type": "address"
            },
            {
                "internalType": "string",
                "name": "email",
                "type": "string"
            }
        ],
        "stateMutability": "view",
        "type": "function"
    },
    {
        "inputs": [
            {
                "internalType": "string",
                "name": "",
                "type": "string"
            },
            {
                "internalType": "uint256",
                "name": "",
                "type": "uint256"
            }
        ],
        "name": "carHistory",
        "outputs": [
            {
                "internalType": "uint256",
                "name": "date",
                "type": "uint256"
            },
            {
                "internalType": "uint256",
                "name": "mileage",
                "type": "uint256"
            },
            {
                "internalType": "string",
                "name": "serviceType",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "notes",
                "type": "string"
            },
            {
                "internalType": "address",
                "name": "mechanic",
                "type": "address"
            }
        ],
        "stateMutability": "view",
        "type": "function"
    },
    {
        "inputs": [
            {
                "internalType": "string",
                "name": "_vin",
                "type": "string"
            }
        ],
        "name": "getAd",
        "outputs": [
            {
                "internalType": "uint256",
                "name": "price",
                "type": "uint256"
            },
            {
                "internalType": "uint256",
                "name": "mileage",
                "type": "uint256"
            },
            {
                "internalType": "string",
                "name": "phone",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "description",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "image",
                "type": "string"
            },
            {
                "internalType": "bool",
                "name": "isActive",
                "type": "bool"
            },
            {
                "internalType": "address",
                "name": "seller",
                "type": "address"
            },
            {
                "internalType": "string",
                "name": "email",
                "type": "string"
            }
        ],
        "stateMutability": "view",
        "type": "function"
    },
    {
        "inputs": [],
        "name": "getAllVinsCount",
        "outputs": [
            {
                "internalType": "uint256",
                "name": "",
                "type": "uint256"
            }
        ],
        "stateMutability": "view",
        "type": "function"
    },
    {
        "inputs": [
            {
                "internalType": "string",
                "name": "_vin",
                "type": "string"
            }
        ],
        "name": "getCar",
        "outputs": [
            {
                "internalType": "string",
                "name": "brand",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "model",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "color",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "fuelType",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "transmission",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "bodyType",
                "type": "string"
            },
            {
                "internalType": "uint16",
                "name": "horsePower",
                "type": "uint16"
            },
            {
                "internalType": "uint16",
                "name": "year",
                "type": "uint16"
            },
            {
                "internalType": "uint256",
                "name": "manufactureDate",
                "type": "uint256"
            },
            {
                "internalType": "address",
                "name": "manufacturer",
                "type": "address"
            },
            {
                "internalType": "uint256",
                "name": "mileage",
                "type": "uint256"
            },
            {
                "internalType": "bool",
                "name": "exists",
                "type": "bool"
            }
        ],
        "stateMutability": "view",
        "type": "function"
    },
    {
        "inputs": [
            {
                "internalType": "string",
                "name": "_vin",
                "type": "string"
            }
        ],
        "name": "getCarDetails",
        "outputs": [
            {
                "internalType": "string",
                "name": "brand",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "model",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "color",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "fuelType",
                "type": "string"
            },
            {
                "internalType": "uint16",
                "name": "horsePower",
                "type": "uint16"
            },
            {
                "internalType": "uint16",
                "name": "year",
                "type": "uint16"
            },
            {
                "internalType": "uint256",
                "name": "manufactureDate",
                "type": "uint256"
            },
            {
                "internalType": "uint256",
                "name": "mileage",
                "type": "uint256"
            },
            {
                "internalType": "bool",
                "name": "exists",
                "type": "bool"
            }
        ],
        "stateMutability": "view",
        "type": "function"
    },
    {
        "inputs": [
            {
                "internalType": "string",
                "name": "_vin",
                "type": "string"
            }
        ],
        "name": "getCarHistory",
        "outputs": [
            {
                "components": [
                    {
                        "internalType": "uint256",
                        "name": "date",
                        "type": "uint256"
                    },
                    {
                        "internalType": "uint256",
                        "name": "mileage",
                        "type": "uint256"
                    },
                    {
                        "internalType": "string",
                        "name": "serviceType",
                        "type": "string"
                    },
                    {
                        "internalType": "string",
                        "name": "notes",
                        "type": "string"
                    },
                    {
                        "internalType": "address",
                        "name": "mechanic",
                        "type": "address"
                    }
                ],
                "internalType": "struct CarChain.ServiceLog[]",
                "name": "",
                "type": "tuple[]"
            }
        ],
        "stateMutability": "view",
        "type": "function"
    },
    {
        "inputs": [
            {
                "internalType": "uint256",
                "name": "index",
                "type": "uint256"
            }
        ],
        "name": "getVinByIndex",
        "outputs": [
            {
                "internalType": "string",
                "name": "",
                "type": "string"
            }
        ],
        "stateMutability": "view",
        "type": "function"
    },
    {
        "inputs": [
            {
                "internalType": "string",
                "name": "_vin",
                "type": "string"
            },
            {
                "internalType": "uint256",
                "name": "_price",
                "type": "uint256"
            },
            {
                "internalType": "uint256",
                "name": "_mileage",
                "type": "uint256"
            },
            {
                "internalType": "string",
                "name": "_phone",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "_description",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "_image",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "_email",
                "type": "string"
            }
        ],
        "name": "postAd",
        "outputs": [],
        "stateMutability": "nonpayable",
        "type": "function"
    },
    {
        "inputs": [
            {
                "internalType": "string",
                "name": "_vin",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "_brand",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "_model",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "_color",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "_fuelType",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "_transmission",
                "type": "string"
            },
            {
                "internalType": "string",
                "name": "_bodyType",
                "type": "string"
            },
            {
                "internalType": "uint16",
                "name": "_horsePower",
                "type": "uint16"
            },
            {
                "internalType": "uint16",
                "name": "_year",
                "type": "uint16"
            }
        ],
        "name": "registerCar",
        "outputs": [],
        "stateMutability": "nonpayable",
        "type": "function"
    },
    {
        "inputs": [
            {
                "internalType": "string",
                "name": "_vin",
                "type": "string"
            }
        ],
        "name": "removeAd",
        "outputs": [],
        "stateMutability": "nonpayable",
        "type": "function"
    }
]
    ''';

    return DeployedContract(
      ContractAbi.fromJson(abiString, "CarChain"),
      EthereumAddress.fromHex(_contractAddress),
    );
  }
}

// ==========================================================
// 2. USER INTERFACE (DASHBOARD)
// ==========================================================
class MechanicDashboard extends StatefulWidget {
  @override
  _MechanicDashboardState createState() => _MechanicDashboardState();
}

class _MechanicDashboardState extends State<MechanicDashboard> {
  final BlockchainService _blockchainService = BlockchainService();

  bool _isScanning = false;
  bool _isLoading = false;
  
  // Data
  String? _scannedVIN;
  String? _carBrand;
  String? _carModel;
  String? _currentMileage;

  final MobileScannerController _scannerController = MobileScannerController();
  final _mileageController = TextEditingController();
  final _notesController = TextEditingController();
  
  String _selectedServiceType = 'Regular Maintenance';
  final List<String> _serviceTypes = [
    'Regular Maintenance', 'Mechanical', 'Electrical', 'Bodywork', 'Tires', 'Other'
  ];

  @override
  Widget build(BuildContext context) {
    // Full Screen Scanner Mode
    if (_isScanning) {
      return Scaffold(
        appBar: AppBar(title: Text("Scan QR"), leading: IconButton(icon: Icon(Icons.close), onPressed: () => setState(() => _isScanning = false))),
        body: MobileScanner(
          controller: _scannerController,
          onDetect: (capture) {
            final List<Barcode> barcodes = capture.barcodes;
            if (barcodes.isNotEmpty) {
              _handleScannedCode(barcodes.first.rawValue);
            }
          },
        ),
      );
    }

    // Form Mode
    return Scaffold(
      appBar: AppBar(title: Text("Mechanic Workshop"), backgroundColor: Colors.orange[800], foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            _buildScanButton(),
            SizedBox(height: 20),
            
            if (_isLoading) 
              CircularProgressIndicator()
            else if (_scannedVIN == null) 
              _buildEmptyState()
            else 
              _buildServiceForm(),
          ],
        ),
      ),
    );
  }

  // --- BUTTONS AND SCAN ---
  Widget _buildScanButton() {
    return Container(
      width: double.infinity, height: 60,
      child: ElevatedButton.icon(
        icon: Icon(Icons.qr_code_scanner, size: 28),
        label: Text("Scan Vehicle", style: TextStyle(fontSize: 18)),
        style: ElevatedButton.styleFrom(backgroundColor: Colors.orange[800], foregroundColor: Colors.white),
        onPressed: () => _showScanOptions(context),
      ),
    );
  }

  void _showScanOptions(BuildContext context) {
      showModalBottomSheet(
      context: context,
      builder: (ctx) => Container(
        height: 150,
        child: Column(children: [
          ListTile(leading: Icon(Icons.camera), title: Text("Camera"), onTap: () { Navigator.pop(ctx); setState(() => _isScanning = true); }),
          ListTile(leading: Icon(Icons.image), title: Text("Gallery"), onTap: () { Navigator.pop(ctx); _pickImage(); }),
        ]),
      )
      );
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final BarcodeCapture? capture = await _scannerController.analyzeImage(image.path);
      if (capture != null && capture.barcodes.isNotEmpty) {
        _handleScannedCode(capture.barcodes.first.rawValue);
      }
    }
  }

  // --- BUSINESS LOGIC ---
 Future<void> _handleScannedCode(String? code) async {
    if (code == null) return;
    
    setState(() {
      _isScanning = false; 
      _isLoading = true; 
    });

    try {
      String vin = code; 

      // --- 🛠️ PARSING CORRECTION ---
      
      // Case 1: QR is a URL (Factory format: https://myapp.com/verify/er123)
      if (code.contains("verify/")) {
        vin = code.split("verify/").last;
      }
      // Case 2: Standard URL, take last segment
      else if (code.contains("/")) {
        vin = code.split("/").last;
      }
      // Case 3: Text Format (VIN:er123|...)
      else if (code.contains("VIN:")) {
        vin = code.split("VIN:")[1].split("|")[0];
      }
      
      // Final cleanup
      vin = vin.trim();

      // -------------------------------------

      print("🔎 Searching cleaned VIN: '$vin' (Raw Code: '$code')");
      
      // CALL BLOCKCHAIN WITH CLEAN VIN
      List<dynamic> carData = await _blockchainService.getCar(vin);

      if (carData.isNotEmpty) {
        setState(() {
          _scannedVIN = vin;
          _carBrand = carData[0];
          _carModel = carData[1];
          // ✅ Corrected index for Mileage based on ABI (Index 7)
          _currentMileage = carData[7].toString(); 
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Vehicle identified: $_carBrand $_carModel")));
      } else {
        setState(() => _isLoading = false);
        _showError("Vehicle '$vin' not found on Blockchain!");
      }

    } catch (e) {
      setState(() => _isLoading = false);
      _showError("Scanning error: $e");
    }
  }
  void _saveToBlockchain() async {
    if (_mileageController.text.isEmpty || _notesController.text.isEmpty) {
      _showError("Please fill all fields");
      return;
    }

    int newKm = int.tryParse(_mileageController.text) ?? 0;
    int oldKm = int.tryParse(_currentMileage ?? "0") ?? 0;

    // Logic Validation
    if (newKm <= oldKm) {
      _showError("New mileage ($newKm) must be higher than previous ($oldKm)");
      return;
    }

    setState(() => _isLoading = true);

    try {
      // SEND TO BLOCKCHAIN
      String txHash = await _blockchainService.addServiceLog(
        _scannedVIN!,
        newKm,
        _selectedServiceType,
        _notesController.text
      );

      print("✅ Success! Hash: $txHash");
      
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text("Success"),
          content: Text("Maintenance recorded on blockchain.\n\nHash: ${txHash.substring(0, 10)}..."),
          actions: [TextButton(onPressed: () {
            Navigator.pop(ctx);
            // Reset Form
            setState(() { 
              _scannedVIN = null; 
              _mileageController.clear(); 
              _notesController.clear(); 
              _isLoading = false; 
            });
          }, child: Text("OK"))],
        )
      );

    } catch (e) {
      setState(() => _isLoading = false);
      _showError("Blockchain Error: $e");
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  // --- DISPLAY WIDGETS ---
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.build_circle_outlined, size: 100, color: Colors.orange[100]),
          SizedBox(height: 20),
          Text("Ready to work", style: TextStyle(color: Colors.grey, fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildServiceForm() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.directions_car, color: Colors.orange, size: 40),
                SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("$_carBrand $_carModel", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    Text("VIN: $_scannedVIN", style: TextStyle(color: Colors.grey, fontSize: 12)),
                    Text("Blockchain Km: $_currentMileage km", style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.bold)),
                  ],
                ),
                Spacer(),
                IconButton(icon: Icon(Icons.close, color: Colors.red), onPressed: () => setState(() => _scannedVIN = null))
              ],
            ),
            Divider(),
            DropdownButtonFormField<String>(
               value: _selectedServiceType,
               items: _serviceTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
               onChanged: (v) => setState(() => _selectedServiceType = v!),
               decoration: InputDecoration(labelText: "Service Type", border: OutlineInputBorder()),
            ),
            SizedBox(height: 15),
            TextField(
              controller: _mileageController, 
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: "New Mileage", border: OutlineInputBorder(), suffixText: "km")
            ),
            SizedBox(height: 15),
            TextField(
              controller: _notesController, 
              maxLines: 3,
              decoration: InputDecoration(labelText: "Description / Notes", border: OutlineInputBorder())
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              icon: Icon(Icons.save_as),
              label: Text("VALIDATE AND SAVE"),
              style: ElevatedButton.styleFrom(minimumSize: Size(double.infinity, 50), backgroundColor: Colors.green[700], foregroundColor: Colors.white),
              onPressed: _saveToBlockchain,
            )
          ],
        ),
      ),
    );
  }
}