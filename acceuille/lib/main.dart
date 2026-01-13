import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import 'package:web3dart/web3dart.dart' as web3;
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart'; // ✅ Font library added
import 'dart:convert';
import 'dart:async';
import 'package:acceuille/conn.dart';

void main() {
  // ✅ ADD THIS LINE FIRST
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // This is what caused the issue, but now it will work
        textTheme: GoogleFonts.cairoTextTheme(), 
      ),
      home: HomeScreen(),
    ),
  );
}

// ==========================================
// 1. Car Model
// ==========================================
class CarAd {
  final String id;
  final String make;
  final String model;
  final int year;
  final double price;
  final int horsePower;
  final String fuelType;
  final String transmission;
  final String bodyType;
  final int mileage; 
  final String imageUrl;
  final String sellerAddress;
  final String sellerPhone;
  final String description;
  final String sellerName;

  CarAd({
    required this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.price,
    required this.horsePower,
    required this.fuelType,
    required this.transmission,
    required this.bodyType,
    required this.mileage,
    required this.imageUrl,
    required this.sellerAddress,
    required this.sellerPhone,
    required this.description,
    this.sellerName = 'Certified Seller', // Translated
  });
}

// ==========================================
// 2. Blockchain Service
// ==========================================
class BlockchainService {
  static const String _rpcUrl = "https://ethereum-sepolia-rpc.publicnode.com"; 
  static const String _contractAddress = "0xcCF0352Cf3Abf93E8F7572b14e9723FbB6B46909";
  
  late web3.Web3Client _client;

  BlockchainService() {
    _client = web3.Web3Client(_rpcUrl, http.Client());
  }

  Future<web3.DeployedContract> _loadContract() async {
    // ABI remains untouched as it relates to the Smart Contract structure
    String abiString = '''
      [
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
  }
]
    ''';

    return web3.DeployedContract(
      web3.ContractAbi.fromJson(abiString, "CarChain"),
      web3.EthereumAddress.fromHex(_contractAddress),
    );
  }

  Future<List<dynamic>> getCarDetails(String vin) async {
    try {
      final contract = await _loadContract();
      return await _client.call(contract: contract, function: contract.function('getCar'), params: [vin]);
    } catch (e) {
      return [];
    }
  }

  Future<List<CarAd>> getAllCarsForSale() async {
    List<CarAd> cars = [];
    try {
      final contract = await _loadContract();
      final countResult = await _client.call(contract: contract, function: contract.function('getAllVinsCount'), params: []);
      int count = (countResult.first as BigInt).toInt();

      for (int i = 0; i < count; i++) {
        try {
          final vinResult = await _client.call(contract: contract, function: contract.function('getVinByIndex'), params: [BigInt.from(i)]);
          String vin = vinResult.first;
          
          final adData = await _client.call(contract: contract, function: contract.function('getAd'), params: [vin]);

          if (adData[5] == true) { 
            final carData = await _client.call(contract: contract, function: contract.function('getCar'), params: [vin]);
            
            cars.add(CarAd(
              id: vin,
              make: carData[0].toString(),
              model: carData[1].toString(),
              year: int.parse(carData[7].toString()), 
              price: double.parse(adData[0].toString()),
              horsePower: int.parse(carData[6].toString()),
              fuelType: carData[3].toString(),
              transmission: carData[4].toString(), 
              bodyType: carData[5].toString(),
              mileage: int.parse(adData[1].toString()),
              imageUrl: adData[4].toString(), 
              sellerPhone: adData[2].toString(),
              description: adData[3].toString(),
              sellerAddress: adData[6].toString(),
            ));
          }
        } catch (e) { print("Error car index $i: $e"); } // Translated
      }
    } catch (e) { print("General error: $e"); } // Translated
    return cars;
  }

  Future<List<dynamic>> getHistory(String vin) async {
    try {
      final contract = await _loadContract();
      final result = await _client.call(contract: contract, function: contract.function('getCarHistory'), params: [vin]);
      return result[0];
    } catch (e) { return []; }
  }
}

// ==========================================
// 3. Home Screen
// ==========================================
class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final BlockchainService _blockchainService = BlockchainService();
  
  List<CarAd> _allCars = [];
  List<CarAd> _displayedCars = [];
  bool _isLoading = true;

  String _searchText = "";
  String? _filterBrand;
  String? _filterModel;
  
  final _minPriceCtrl = TextEditingController();
  final _maxPriceCtrl = TextEditingController();
  final _minYearCtrl = TextEditingController();
  final _maxYearCtrl = TextEditingController();
  final _minKmCtrl = TextEditingController();
  final _maxKmCtrl = TextEditingController();

  final Map<String, List<String>> _brandModels = {
    'Toyota': ['Corolla', 'Camry', 'Hilux', 'Yaris', 'Land Cruiser'],
    'BMW': ['X5', 'X3', 'Series 3', 'Series 5'],
    'Hyundai': ['Accent', 'Elantra', 'Tucson', 'Santa Fe', 'i10'],
    'Kia': ['sportage', 'Rio', 'Sorento', 'Picanto', 'Cerato'],
    'Mercedes-Benz': ['C-Class', 'E-Class', 'S-Class', 'G-Class'],
    'Peugeot': ['208', '308', '3008', 'Partner'],
    'Renault': ['Clio', 'Megane', 'Symbol'],
    'Volkswagen': ['Golf', 'Polo', 'Passat', 'Tiguan'],
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    setState(() => _isLoading = true);
    List<CarAd> cars = await _blockchainService.getAllCarsForSale();
    setState(() {
      _allCars = cars;
      _displayedCars = cars;
      _isLoading = false;
    });
  }

  void _runFilter() {
    setState(() {
      double minPrice = double.tryParse(_minPriceCtrl.text) ?? 0;
      double maxPrice = double.tryParse(_maxPriceCtrl.text) ?? 999999999;
      int minYear = int.tryParse(_minYearCtrl.text) ?? 1900;
      int maxYear = int.tryParse(_maxYearCtrl.text) ?? 2100;
      int minKm = int.tryParse(_minKmCtrl.text) ?? 0;
      int maxKm = int.tryParse(_maxKmCtrl.text) ?? 999999999;

      _displayedCars = _allCars.where((car) {
        bool matchText = car.make.toLowerCase().contains(_searchText.toLowerCase()) || 
                          car.model.toLowerCase().contains(_searchText.toLowerCase());
        
        bool matchBrand = _filterBrand == null || car.make == _filterBrand;
        bool matchModel = _filterModel == null || car.model == _filterModel;
        
        bool matchPrice = car.price >= minPrice && car.price <= maxPrice;
        bool matchYear = car.year >= minYear && car.year <= maxYear;
        bool matchKm = car.mileage >= minKm && car.mileage <= maxKm;

        return matchText && matchBrand && matchModel && matchPrice && matchYear && matchKm;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      drawer: _buildDrawer(),
      appBar: AppBar(
        title: Text("Car Market", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)), // Translated
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.black),
        actions: [
          IconButton(icon: Icon(Icons.refresh), onPressed: _loadData)
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (val) { _searchText = val; _runFilter(); },
                    decoration: InputDecoration(
                      hintText: "Quick search...", // Translated
                      prefixIcon: Icon(Icons.search, color: Colors.grey),
                      filled: true, fillColor: Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                SizedBox(width: 10),
                InkWell(
                  onTap: () => _showDetailedFilterSheet(),
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.blue[800], borderRadius: BorderRadius.circular(12)),
                    child: Icon(Icons.tune, color: Colors.white),
                  ),
                )
              ],
            ),
          ),
          
          Expanded(
            child: _isLoading 
              ? Center(child: CircularProgressIndicator()) 
              : _displayedCars.isEmpty
                ? Center(child: Text("No results found")) // Translated
                : GridView.builder(
                    padding: EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, childAspectRatio: 0.70, crossAxisSpacing: 16, mainAxisSpacing: 16,
                    ),
                    itemCount: _displayedCars.length,
                    itemBuilder: (context, index) => _buildCarCard(_displayedCars[index]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openScanner,
        label: Text("Scan QR & History"), // Translated
        icon: Icon(Icons.qr_code_scanner),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildCarCard(CarAd car) {
    String imgUrl = car.imageUrl.trim();
    bool hasUrl = imgUrl.isNotEmpty && (imgUrl.startsWith('http') || imgUrl.startsWith('https'));

    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => AdDetailsScreen(car: car)));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white, 
          borderRadius: BorderRadius.circular(16), 
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[200], 
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                  child: hasUrl
                      ? Image.network(
                          imgUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Center(child: Icon(Icons.broken_image, color: Colors.grey));
                          },
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(child: CircularProgressIndicator(strokeWidth: 2));
                          },
                        )
                      : Center(
                          child: Icon(Icons.directions_car, size: 50, color: Colors.grey[400]),
                        ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("${car.make} ${car.model}", style: TextStyle(fontWeight: FontWeight.bold), maxLines: 1),
                  Text("${car.price.toStringAsFixed(0)} DT", style: TextStyle(color: Colors.blue[800], fontWeight: FontWeight.bold)),
                  SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _miniSpec(Icons.calendar_month, "${car.year}"),
                      _miniSpec(Icons.speed, "${car.mileage}k"),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
  
  Widget _miniSpec(IconData icon, String txt) => Row(children: [Icon(icon, size: 12, color: Colors.grey), SizedBox(width: 2), Text(txt, style: TextStyle(fontSize: 10, color: Colors.grey))]);

  void _showDetailedFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return StatefulBuilder(builder: (context, setModalState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.9,
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Advanced Filter", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), // Translated
                    IconButton(icon: Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                  ],
                ),
                Divider(),
                Expanded(
                  child: ListView(
                    children: [
                      _sectionTitle("1. Make"), // Translated
                      DropdownButtonFormField<String>(
                        value: _filterBrand,
                        decoration: _inputDecoration("Select Make"), // Translated
                        items: _brandModels.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (v) => setModalState(() { _filterBrand = v; _filterModel = null; }),
                      ),
                      SizedBox(height: 15),
                      _sectionTitle("2. Model"), // Translated
                      DropdownButtonFormField<String>(
                        value: _filterModel,
                        decoration: _inputDecoration("Select Model"), // Translated
                        items: (_filterBrand != null && _brandModels.containsKey(_filterBrand))
                            ? _brandModels[_filterBrand]!.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList()
                            : [],
                        onChanged: (v) => setModalState(() => _filterModel = v),
                        hint: Text("Select Make first"), // Translated
                      ),
                      SizedBox(height: 20),
                      _sectionTitle("3. Price (TND)"), // Translated
                      Row(children: [Expanded(child: _numberField(_minPriceCtrl, "Min")), SizedBox(width: 15), Expanded(child: _numberField(_maxPriceCtrl, "Max"))]),
                      SizedBox(height: 20),
                      _sectionTitle("4. Year"), // Translated
                      Row(children: [Expanded(child: _numberField(_minYearCtrl, "Min", isYear: true)), SizedBox(width: 15), Expanded(child: _numberField(_maxYearCtrl, "Max", isYear: true))]),
                      SizedBox(height: 20),
                      Row(children: [
                        Expanded(child: OutlinedButton(onPressed: () {
                          _minPriceCtrl.clear(); _maxPriceCtrl.clear(); _minYearCtrl.clear(); _maxYearCtrl.clear(); _minKmCtrl.clear(); _maxKmCtrl.clear();
                          setState(() { _filterBrand = null; _filterModel = null; _runFilter(); });
                          Navigator.pop(context);
                        }, child: Text("Clear All"), style: OutlinedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 15)))), // Translated
                        SizedBox(width: 15),
                        Expanded(child: ElevatedButton(onPressed: () { setState(() => _runFilter()); Navigator.pop(context); }, child: Text("Apply"), style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[800], foregroundColor: Colors.white, padding: EdgeInsets.symmetric(vertical: 15)))), // Translated
                      ])
                    ],
                  ),
                )
              ],
            ),
          );
        });
      },
    );
  }

  void _openScanner() {
    Navigator.push(context, MaterialPageRoute(builder: (c) => Scaffold(
      appBar: AppBar(title: Text("Scan VIN")), // Translated
      body: MobileScanner(
        onDetect: (capture) {
          final List<Barcode> barcodes = capture.barcodes;
          if (barcodes.isNotEmpty) {
            String rawCode = barcodes.first.rawValue ?? "";
            String vin = "";
            if (rawCode.contains("VIN:")) {
              vin = rawCode.split("VIN:")[1].split("|")[0];
            } else if (rawCode.contains("/")) {
              vin = rawCode.split("/").last;
            } else {
              vin = rawCode;
            }
            vin = vin.trim();
            Navigator.pop(context); 
            // ✅ Go to car report
            Navigator.push(context, MaterialPageRoute(builder: (ctx) => CarFullReportScreen(vin: vin)));
          }
        },
      ),
    )));
  }

  Widget _sectionTitle(String title) => Padding(padding: EdgeInsets.only(bottom: 8), child: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[800])));
  
  Widget _numberField(TextEditingController ctrl, String hint, {bool isYear = false}) {
    return TextField(controller: ctrl, keyboardType: TextInputType.number, maxLength: isYear ? 4 : 9, decoration: _inputDecoration(hint).copyWith(counterText: ""));
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(hintText: hint, contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 15), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), filled: true, fillColor: Colors.white);
  }

  Widget _buildDrawer() {
  return Drawer(
    child: ListView(children: [
      DrawerHeader(
        decoration: BoxDecoration(color: Colors.blue[800]), 
        child: Center(child: Icon(Icons.person, color: Colors.white, size: 50))
      ),
      ListTile( 
        title: Text("Account"), // Translated
        onTap: () {
          // 1. Close the side menu
          Navigator.pop(context); 
          
          // 2. Add your navigation here if needed
           Navigator.push(context, MaterialPageRoute(builder: (context) => LoginPage()));
        },
      )
    ]),
  );
}
}

// ==========================================
// 4. Report Page + AI (AI Report)
// ==========================================
class CarFullReportScreen extends StatefulWidget {
  final String vin;
  CarFullReportScreen({required this.vin});

  @override
  _CarFullReportScreenState createState() => _CarFullReportScreenState();
}

class _CarFullReportScreenState extends State<CarFullReportScreen> {
  final BlockchainService _service = BlockchainService();
  Map<String, dynamic>? _carSpecs; 
  List<dynamic> _history = [];
  bool _isLoading = true;
  bool _exists = false;
  
  // AI Variables
  String? _aiAnalysisResult;
  bool _isAiLoading = false;

  @override
  void initState() {
    super.initState();
    _loadFullReport();
  }

  void _loadFullReport() async {
    try {
      List<dynamic> specsRaw = await _service.getCarDetails(widget.vin);
      List<dynamic> historyRaw = await _service.getHistory(widget.vin);

      if (specsRaw.isNotEmpty ) {
        setState(() {
          _exists = true;
          _carSpecs = {
            'brand': specsRaw[0],
            'model': specsRaw[1],
            'color': specsRaw[2],
            'fuel': specsRaw[3],
            'hp': specsRaw[6].toString(),
            'year': specsRaw[7].toString(),
            'manufDate': _formatTimestamp(specsRaw[8]),
            'mileage': specsRaw[10].toString(),
            'transmission': specsRaw[4],
            'seats': specsRaw[5],
          };
          _history = historyRaw.reversed.toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _exists = false;
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error loading report: $e"); // Translated
      setState(() => _isLoading = false);
    }
  }

  // ✅ Offline Analysis Function with Score
  void _analyzeWithAI() async {
    if (_carSpecs == null) return;

    setState(() {
      _isAiLoading = true;
      _aiAnalysisResult = null;
    });

    // Fake waiting for app aesthetics
    await Future.delayed(Duration(seconds: 2));

    // 1. Extract numbers
    int year = int.parse(_carSpecs!['year'].toString());
    int mileage = int.parse(_carSpecs!['mileage'].toString());
    
    // 2. Calculate Score (Simple Algorithm)
    double score = 100.0;
    int currentYear = DateTime.now().year;
    int carAge = currentYear - year;

    score -= (carAge * 4); // Deduct 4 points per year
    score -= (mileage / 10000); // Deduct 1 point per 10k km

    // Correct limits
    if (score > 100) score = 100;
    if (score < 10) score = 10;

    // 3. Determine Status
    String status;
    if (score >= 80) status = "Excellent 🟢"; // Translated
    else if (score >= 50) status = "Good 🟡"; // Translated
    else status = "Poor 🔴"; // Translated

    // 4. Final Result
    String resultText = '''
    ⭐ Score: ${score.toInt()}/100
    Status: $status
    '''; // Translated

    if (mounted) {
      setState(() {
        _aiAnalysisResult = resultText;
        _isAiLoading = false;
      });
    }
  }

  // ✅ Helper function to convert time
  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return "--/--/----";
    DateTime date = DateTime.fromMillisecondsSinceEpoch((timestamp as BigInt).toInt() * 1000);
    return "${date.day}/${date.month}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Vehicle Report"), // Translated
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
      body: _isLoading 
        ? Center(child: CircularProgressIndicator())
        : !_exists 
          ? Center(child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 80, color: Colors.red),
                SizedBox(height: 20),
                Text("This VIN does not exist on the Blockchain.", style: TextStyle(fontSize: 18)), // Translated
              ],
            ))
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderCard(),
                  
                  SizedBox(height: 20),
                  
                  // ✅ AI Section
                  _buildAISection(),

                  SizedBox(height: 20),
                  Text("Technical Specifications", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue[900])), // Translated
                  SizedBox(height: 10),
                  _buildSpecsGrid(),
                  SizedBox(height: 25),
                  Divider(thickness: 2),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.history, color: Colors.blue[900]),
                      SizedBox(width: 10),
                      Text("Maintenance History", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue[900])), // Translated
                    ],
                  ),
                  SizedBox(height: 15),
                  _buildHistoryList(),
                ],
              ),
            ),
    );
  }

  // AI Widget
  Widget _buildAISection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.indigo[50], 
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.indigo.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.psychology, color: Colors.indigo, size: 28),
                  SizedBox(width: 10),
                  Text("AI Expert Opinion", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo[900])), // Translated
                ],
              ),
              if (!_isAiLoading && _aiAnalysisResult == null)
                ElevatedButton(
                  onPressed: _analyzeWithAI,
                  child: Text("Analyze"), // Translated
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                )
            ],
          ),
          
          SizedBox(height: 10),
          
          if (_isAiLoading)
            Center(child: Padding(padding: EdgeInsets.all(10), child: CircularProgressIndicator()))
          else if (_aiAnalysisResult != null)
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
              child: Text(
                _aiAnalysisResult!,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            )
          else
            Text(
              "Click 'Analyze' to evaluate car condition.", // Translated
              style: TextStyle(color: Colors.grey[700], fontStyle: FontStyle.italic),
            ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.blue[900]!, Colors.blue[700]!]),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 10, offset: Offset(0, 5))],
      ),
      child: Column(
        children: [
          Icon(Icons.verified_user, color: Colors.white, size: 50),
          SizedBox(height: 10),
          Text("${_carSpecs!['brand']} ${_carSpecs!['model']}", 
            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          SizedBox(height: 5),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(5)),
            child: Text("VIN: ${widget.vin}", style: TextStyle(color: Colors.white, fontFamily: 'monospace')),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 2.5,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      children: [
        _specTile(Icons.calendar_today, "Year", "${_carSpecs!['year']}"), // Translated
        _specTile(Icons.palette, "Color", "${_carSpecs!['color']}"), // Translated
        _specTile(Icons.local_gas_station, "Fuel", "${_carSpecs!['fuel']}"), // Translated
        _specTile(Icons.settings, "Transmission", "${_carSpecs!['transmission']}"), // Translated
      ],
    );
  }

  Widget _specTile(IconData icon, String label, String value) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey[300]!)),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue[800], size: 20),
          SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
              Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildHistoryList() {
    if (_history.isEmpty) {
      return Container(
        padding: EdgeInsets.all(20),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
        child: Text("No maintenance recorded yet.", style: TextStyle(color: Colors.grey)), // Translated
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: _history.length,
      itemBuilder: (ctx, i) {
        var log = _history[i];
        String dateStr = _formatTimestamp(log[0]);
        String km = log[1].toString();
        String type = log[2];
        String notes = log[3];
        String mechanic = log[4].toString();

        return Card(
          margin: EdgeInsets.only(bottom: 10),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue[50],
              child: Icon(Icons.build, color: Colors.blue[800], size: 20),
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(type, style: TextStyle(fontWeight: FontWeight.bold)),
                Text(dateStr, style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 5),
                Text("Notes: $notes", style: TextStyle(color: Colors.black87)),
                SizedBox(height: 5),
                Row(
                  children: [
                    Icon(Icons.speed, size: 14, color: Colors.orange),
                    SizedBox(width: 4),
                    Text("$km km", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    Spacer(),
                    Icon(Icons.person, size: 14, color: Colors.grey),
                    SizedBox(width: 4),
                    Text("Mechanic: ${mechanic.substring(0, 6)}...", style: TextStyle(fontSize: 10, color: Colors.grey)), // Translated
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }
}

class AdDetailsScreen extends StatefulWidget {
  final CarAd car;

  const AdDetailsScreen({Key? key, required this.car}) : super(key: key);

  @override
  _AdDetailsScreenState createState() => _AdDetailsScreenState();
}

class _AdDetailsScreenState extends State<AdDetailsScreen> {
  final _sourceController = TextEditingController();
  final _destinationController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // ✅ Auto fill seller address
    // We use the address stored in the car (Wallet or physical address according to your logic)
    _sourceController.text = widget.car.sellerAddress;
  }

  @override
  void dispose() {
    _sourceController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  void _showPurchaseDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom, 
            left: 20, 
            right: 20, 
            top: 20
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Delivery", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue[900])),
                SizedBox(height: 5),
                Text("Confirm the delivery route.", style: TextStyle(color: Colors.grey)),
                SizedBox(height: 20),
                
                
                // ✅ 2. Destination Address (Buyer) - TO FILL
                TextFormField(
                  controller: _destinationController,
                  decoration: InputDecoration(
                    labelText: "(Your Address)",
                    
                    prefixIcon: Icon(Icons.location_on, color: Colors.red),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  validator: (value) => value!.isEmpty ? "Please enter your address" : null,
                ),
                SizedBox(height: 25),
                
                // Confirm Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.local_shipping),
                    label: Text("CONFIRM ORDER", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[900], 
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                    ),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        Navigator.pop(ctx);
                        _processOrder();
                      }
                    },
                  ),
                ),
                SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  void _processOrder() {
    String sellerAddr = _sourceController.text;
    String buyerAddr = _destinationController.text;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Row(children: [Icon(Icons.check_circle, color: Colors.green), SizedBox(width: 10), Text("Success")]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Purchase request sent!", style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text("📍 From: $sellerAddr", style: TextStyle(fontSize: 12, color: Colors.grey[700])),
            Text("📍 To: $buyerAddr", style: TextStyle(fontSize: 12, color: Colors.grey[700])),
            SizedBox(height: 10),
            Text("The seller will contact you soon.", style: TextStyle(fontStyle: FontStyle.italic)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Close"))
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    String imgUrl = widget.car.imageUrl.trim();
    bool hasUrl = imgUrl.isNotEmpty && (imgUrl.startsWith('http') || imgUrl.startsWith('https'));

    return Scaffold(
      backgroundColor: Colors.white,
      
      // Bottom bar with BUY button
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -5))],
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Total Price", style: TextStyle(color: Colors.grey, fontSize: 12)),
                Text("${widget.car.price.toStringAsFixed(0)} DT", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue[900])),
              ],
            ),
            Spacer(),
            ElevatedButton(
              onPressed: _showPurchaseDialog,
              child: Text("BUY"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
              ),
            )
          ],
        ),
      ),

      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250.0,
            pinned: true,
            backgroundColor: Colors.blue[900],
            flexibleSpace: FlexibleSpaceBar(
              title: Text("${widget.car.make} ${widget.car.model}", 
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, shadows: [Shadow(blurRadius: 2, color: Colors.black)])),
              background: GestureDetector(
                onTap: () {
                  if (hasUrl) {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => FullScreenImageViewer(imageUrl: imgUrl)));
                  }
                },
                child: Container(
                  color: Colors.grey[300],
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      hasUrl
                          ? Image.network(imgUrl, fit: BoxFit.cover, errorBuilder: (c,e,s) => Icon(Icons.broken_image, size: 50, color: Colors.grey))
                          : Center(child: Icon(Icons.directions_car, size: 100, color: Colors.grey[500])),
                      
                      if (hasUrl)
                        Positioned(bottom: 10, right: 10, child: Container(padding: EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)), child: Icon(Icons.zoom_in, color: Colors.white, size: 24))),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(10)),
                    child: Text("Model ${widget.car.year}", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue[900])),
                  ),
                  
                  SizedBox(height: 20),

                  Text("Features", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  Wrap(
                    spacing: 10, runSpacing: 10,
                    children: [
                      _detailChip(Icons.speed, "${widget.car.mileage} km"),
                      _detailChip(Icons.local_gas_station, widget.car.fuelType),
                      _detailChip(Icons.settings, widget.car.transmission),
                      _detailChip(Icons.flash_on, "${widget.car.horsePower} HP"),
                      _detailChip(Icons.directions_car, widget.car.bodyType),
                    ],
                  ),

                  SizedBox(height: 25),
                  Divider(thickness: 1),
                  SizedBox(height: 10),

                  Text("Description", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      widget.car.description.isEmpty ? "No description." : widget.car.description,
                      style: TextStyle(color: Colors.grey[800], height: 1.5),
                    ),
                  ),

                  SizedBox(height: 25),

                  Text("Seller Contact", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CircleAvatar(backgroundColor: Colors.blue[100], child: Icon(Icons.person, color: Colors.blue[900])),
                              SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(widget.car.sellerName, style: TextStyle(fontWeight: FontWeight.bold)),
                                    Text("Seller ID: ${widget.car.sellerAddress.substring(0, 6)}...", style: TextStyle(fontSize: 12, color: Colors.grey)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 15),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: Icon(Icons.phone),
                              label: Text("Call: ${widget.car.sellerPhone}"),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, padding: EdgeInsets.symmetric(vertical: 12)),
                              onPressed: () {
                                print("Call ${widget.car.sellerPhone}");
                              },
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 30),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _detailChip(IconData icon, String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey[300]!)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.blue[800]),
          SizedBox(width: 6),
          Text(text, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
        ],
      ),
    );
  }
}
class FullScreenImageViewer extends StatelessWidget {
  final String imageUrl;
  const FullScreenImageViewer({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, iconTheme: IconThemeData(color: Colors.white)),
      body: Center(
        child: InteractiveViewer(
          panEnabled: true, 
          minScale: 0.5,
          maxScale: 4.0,
          child: Image.network(imageUrl, fit: BoxFit.contain),
        ),
      ),
    );
  }
}
