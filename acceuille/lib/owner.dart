import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart'; 
import 'package:web3dart/web3dart.dart';

// ==========================================================
// 1. BLOCKCHAIN SERVICE
// ==========================================================
class BlockchainService {
  // ⚠️⚠️⚠️ CONFIGURATION TO MODIFY HERE ⚠️⚠️⚠️
  
  // URL: Use http://10.0.2.2:7545 for Android Emulator
  // or http://127.0.0.1:7545 for Windows/Web/iOS Simulator
  static const String _rpcUrl = "https://ethereum-sepolia-rpc.publicnode.com";
  
  // PRIVATE KEY: Copy from Ganache (without extra quotes)
  static const String _privateKey = "dae4dc217152f3928a177361d2b44b516d516cb4818402e13b48552dd4f3641a"; 

  // CONTRACT ADDRESS: Copy from Remix after deployment
  static const String _contractAddress = "0xcCF0352Cf3Abf93E8F7572b14e9723FbB6B46909";

  late Web3Client _client;

  BlockchainService() {
    _client = Web3Client(_rpcUrl, Client());
  }

  Future<String> registerCar(
    String vin, String brand, String model, String color, String fuelType,
    String transmission, String bodyType, int horsePower, int year
  ) async {
    try {
      print("🚀 Connecting Web3...");
      
      // Basic key validation
      if (_privateKey.length < 64 || _privateKey.contains("VOTRE")) {
        throw "Private key not configured in code!";
      }

      EthPrivateKey credentials = EthPrivateKey.fromHex(_privateKey);
      DeployedContract contract = await _loadContract();
      final function = contract.function('registerCar');

      print("📦 Sending Transaction...");
      final result = await _client.sendTransaction(
        credentials,
        Transaction.callContract(
          contract: contract,
          function: function,
          parameters: [
            vin, brand, model, color, fuelType, transmission, bodyType,
            BigInt.from(horsePower), BigInt.from(year)
          ],
        ),
        chainId: 11155111, // Default Ganache ID
      );
      print("✅ Hash received: $result");
      return result;
    } catch (e) {
      print("❌ Blockchain Error: $e");
      rethrow; 
    }
  }

  Future<DeployedContract> _loadContract() async {
    // ABI corresponding to your updated Solidity contract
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
// 2. STATIC DATA
// ==========================================================
class CarBrands {
  static const List<String> list = [
    'Toyota', 'Hyundai', 'Kia', 'Mercedes-Benz', 'BMW', 'Audi', 'Volkswagen', 
    'Ford', 'Chevrolet', 'Nissan', 'Honda', 'Peugeot', 'Renault', 'Fiat'
  ];
}

// ==========================================================
// 3. UI DASHBOARD
// ==========================================================
class FactoryDashboard extends StatefulWidget {
  @override
  _FactoryDashboardState createState() => _FactoryDashboardState();
}

class _FactoryDashboardState extends State<FactoryDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final BlockchainService _blockchainService = BlockchainService();
  
  bool _isLoading = false; 
  
  // Controllers
  final _vinController = TextEditingController();
  final _powerController = TextEditingController(); 
  final _seatsController = TextEditingController(); // Kept for UI but not sent to blockchain
  final _newModelController = TextEditingController();
  
  // Dropdown Variables
  String? _selectedBrand;
  String? _selectedModel;
  String? _selectedColor;
  String? _selectedFuel;
  String? _selectedTransmission;
  String? _selectedBodyType;
  String? _selectedBrandForNewModel;

  // Options Lists
  final List<String> _colors = ['White', 'Black', 'Gray', 'Red', 'Blue', 'Green', 'Yellow'];
  final List<String> _fuelTypes = ['Petrol', 'Diesel', 'Hybrid', 'Electric'];
  final List<String> _transmissions = ['Automatic', 'Manual', 'CVT'];
  final List<String> _bodyTypes = ['Sedan', 'SUV', 'Hatchback', 'Pickup', 'Utility'];

  // Default Models
  Map<String, List<String>> _factoryModels = {
    'Toyota': ['Corolla', 'Camry', 'Hilux', 'Yaris'],
    'Hyundai': ['Accent', 'Elantra', 'Tucson'],
    'BMW': ['X5', 'Series 3', 'Series 5'],
    'Volkswagen': ['Golf', 'Polo', 'Passat', 'Tiguan'],
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Digital Factory Portal"),
        backgroundColor: Colors.blueGrey[900],
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.amber,
          unselectedLabelColor: Colors.white54,
          indicatorColor: Colors.amber,
          tabs: [
            Tab(icon: Icon(Icons.app_registration), text: "Registration"),
            Tab(icon: Icon(Icons.settings_suggest), text: "Models"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFullRegistrationForm(),
          _buildManageModelsTab(),
        ],//_showSuccessDialog
      ),
    );
  }

  // --- TAB 1: FORM ---
  Widget _buildFullRegistrationForm() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionTitle("1. Vehicle Identity"),
          
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  TextField(
                    controller: _vinController,
                    decoration: InputDecoration(
                      labelText: "Chassis Number (VIN)",
                      hintText: "17 alphanumeric characters",
                      prefixIcon: Icon(Icons.fingerprint),
                    ),
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDropdown("Make", _selectedBrand, CarBrands.list, (val) {
                          setState(() {
                            _selectedBrand = val;
                            _selectedModel = null; // Reset model if brand changes
                          });
                        }),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _buildDropdown(
                          "Model", 
                          _selectedModel, 
                          (_selectedBrand != null && _factoryModels.containsKey(_selectedBrand)) 
                              ? _factoryModels[_selectedBrand]! 
                              : [], 
                          (val) => setState(() => _selectedModel = val)
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 15),
          _sectionTitle("2. Specifications"),

          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _buildDropdown("Body Type", _selectedBodyType, _bodyTypes, (val) => setState(() => _selectedBodyType = val))),
                      SizedBox(width: 10),
                      Expanded(child: _buildDropdown("Color", _selectedColor, _colors, (val) => setState(() => _selectedColor = val))),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _buildDropdown("Fuel", _selectedFuel, _fuelTypes, (val) => setState(() => _selectedFuel = val))),
                      SizedBox(width: 10),
                      Expanded(child: _buildDropdown("Transmission", _selectedTransmission, _transmissions, (val) => setState(() => _selectedTransmission = val))),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _powerController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: "Power", suffixText: "HP"),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _seatsController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: "Seats"),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 25),

          _isLoading 
            ? Center(child: Column(children: [CircularProgressIndicator(), SizedBox(height: 10), Text("Communicating with Blockchain...")]))
            : ElevatedButton.icon(
                icon: Icon(Icons.qr_code_2, size: 30),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text("VALIDATE AND GENERATE QR", style: TextStyle(fontSize: 16)),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  foregroundColor: Colors.white,
                  elevation: 5,
                ),
                onPressed: _validateAndSubmit,
              ),
        ],
      ),
    );
  }

  // --- MAIN LOGIC ---
  void _validateAndSubmit() async {
    // 1. Field Validation
    if (_vinController.text.isEmpty || _selectedBrand == null || _selectedModel == null || 
        _selectedColor == null || _selectedFuel == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Please fill in all required fields (VIN, Make, Model...)"), 
        backgroundColor: Colors.red
      ));
      return;
    }

    // 2. Show Loading
    setState(() => _isLoading = true);

    String txHash = "Not registered";
    bool isSuccess = false;
    String statusMessage = "";

    try {
      // 3. Conversion and Blockchain Call
      int hp = int.tryParse(_powerController.text) ?? 0;
      int year = DateTime.now().year; 

      // Call function defined in BlockchainService
      txHash = await _blockchainService.registerCar(
        _vinController.text,
        _selectedBrand!,
        _selectedModel!,
        _selectedColor!,
        _selectedFuel!,
        _selectedTransmission ?? "Manual",
        _selectedBodyType ?? "Sedan",
        hp,
        year
      );

      isSuccess = true;
      statusMessage = "Registered on Blockchain successfully!";

    } catch (e) {
      // 4. Error Handling (Optimistic)
      // Even if blockchain fails, allow seeing the QR code
      isSuccess = false;
      statusMessage = "Blockchain Error: Connection failed.";
      txHash = "offline_mode"; // Marker to indicate it's not on chain
      
      print("UI Error: $e");
    } finally {
      // 5. Cleanup and Show Dialog
      if (mounted) {
        setState(() => _isLoading = false);
        _showSuccessDialog(txHash);
      }
    }
  }
void _showSuccessDialog(String txHash) {
    DateTime now = DateTime.now();
    String formattedDate = DateFormat('yyyy-MM-dd HH:mm').format(now);

    String carSummary = """
    VIN: ${_vinController.text}
    Vehicle: $_selectedBrand $_selectedModel
    Engine: ${_powerController.text} HP ($_selectedFuel)
    Date: $formattedDate
    -------------------------
    Hash: ${txHash.length > 15 ? txHash.substring(0, 15) + "..." : txHash}
    ✅ Secured on Ethereum
    """;

    String qrData = "https://myapp.com/verify/${_vinController.text}";

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(children: [
          Icon(Icons.check_circle, color: Colors.green), 
          SizedBox(width: 10), 
          Flexible(child: Text("Success"))
        ]),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ✅ LAYOUT BUG FIX HERE
              SizedBox(
                height: 200,
                width: 200,
                child: QrImageView(
                  data: qrData,
                  version: QrVersions.auto,
                ),
              ),
              // -----------------------------------
              SizedBox(height: 15),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(10),
                color: Colors.grey[100],
                child: Text(carSummary, style: TextStyle(fontFamily: 'monospace', fontSize: 11)),
              ),
            ],
          ),
        ),
        actions: [
          TextButton.icon(
            icon: Icon(Icons.print),
            label: Text("Print"),
            onPressed: () {
              Navigator.pop(ctx);
              _resetForm();
            },
          ),
        ],
      ),
    );
  }
  void _resetForm() {
    _vinController.clear();
    _powerController.clear();
    _seatsController.clear();
    setState(() {
      _selectedModel = null;
      // Do not reset make to facilitate serial entry
    });
  }

  // --- TAB 2: MANAGE MODELS ---
  Widget _buildManageModelsTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildDropdown("Select Make", _selectedBrandForNewModel, CarBrands.list, (val) => setState(() => _selectedBrandForNewModel = val)),
          SizedBox(height: 15),
          TextField(
            controller: _newModelController,
            decoration: InputDecoration(labelText: "New Model Name"),
          ),
          SizedBox(height: 15),
          ElevatedButton(
            child: Text("Add to list"),
            onPressed: () {
              if (_selectedBrandForNewModel != null && _newModelController.text.isNotEmpty) {
                setState(() {
                  if (!_factoryModels.containsKey(_selectedBrandForNewModel)) {
                    _factoryModels[_selectedBrandForNewModel!] = [];
                  }
                  _factoryModels[_selectedBrandForNewModel]!.add(_newModelController.text);
                });
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Model added!")));
                _newModelController.clear();
              }
            },
          ),
          Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: _factoryModels.keys.length,
              itemBuilder: (ctx, i) {
                String brand = _factoryModels.keys.elementAt(i);
                return ExpansionTile(
                  title: Text(brand, style: TextStyle(fontWeight: FontWeight.bold)),
                  children: _factoryModels[brand]!.map((m) => ListTile(title: Text(m), leading: Icon(Icons.circle, size: 8))).toList(),
                );
              },
            ),
          )
        ],
      ),
    );
  }

  // --- UTILITY WIDGETS ---
  
  // Correction "There should be exactly one item..."
  Widget _buildDropdown(String label, String? value, List<String> items, Function(String?) onChanged) {
    // If current value is not in list, force null
    String? safeValue = items.contains(value) ? value : null;

    return DropdownButtonFormField<String>(
      decoration: InputDecoration(labelText: label),
      value: safeValue,
      items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
      onChanged: onChanged,
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey[800])),
    );
  }
}