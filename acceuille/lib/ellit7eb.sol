// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract CarChain {
    
    // --- 1. STRUCTURES DE DONNÉES ---

    struct Car {
        string vin;             
        string brand;           
        string model;           
        string color;           
        string fuelType;        
        string transmission;    
        string bodyType;        
        uint16 horsePower;      
        uint16 year;            
        uint256 manufactureDate;
        address manufacturer;   
        bool isRegistered;      
        uint256 mileage; // ✅ AJOUTÉ : Nécessaire pour le suivi kilométrique
    }

    // ✅ AJOUTÉ : Structure pour l'historique d'entretien
    struct ServiceLog {
        uint256 date;
        uint256 mileage;
        string serviceType;
        string notes;
        address mechanic;
    }
struct SaleAd {
        uint256 price;
        string phone;
        uint256 mileage;
        string description;
        string image;
        bool isActive; // Si l'annonce est active ou supprimée
        address seller; // Adresse du vendeur
    }

    // Mapping pour stocker une annonce par VIN
    mapping(string => SaleAd) public carAds;
mapping(string => ServiceLog[]) public carHistory;
    
    // ✅ AJOUT OBLIGATOIRE : Tableau pour stocker la liste de tous les VINs
    string[] public allVins;
    // Événement
    event AdPosted(string indexed vin, uint256 price, address seller);
    event AdRemoved(string indexed vin);
    // --- 2. STOCKAGE ---
    
    mapping(string => Car) private cars;
    mapping(string => ServiceLog[]) public carHistory; // ✅ AJOUTÉ : Pour stocker l'historique

    // --- 3. ÉVÉNEMENTS ---
    
    event CarRegistered(string indexed vin, string brand, string model, uint256 timestamp);
    event ServiceLogged(string indexed vin, uint256 newMileage, string serviceType, string notes, uint256 timestamp); // ✅ AJOUTÉ

    // ==========================================
    // 1. ENREGISTREMENT (USINE)
    // ==========================================
    function registerCar(
        string memory _vin,
        string memory _brand,
        string memory _model,
        string memory _color,
        string memory _fuelType,
        string memory _transmission,
        string memory _bodyType,
        uint16 _horsePower,
        uint16 _year
    ) public {
        require(!cars[_vin].isRegistered, "Error: Car with this VIN already exists!");

        cars[_vin] = Car({
            vin: _vin,
            brand: _brand,
            model: _model,
            color: _color,
            fuelType: _fuelType,
            transmission: _transmission,
            bodyType: _bodyType,
            horsePower: _horsePower,
            year: _year,
            manufactureDate: block.timestamp,
            manufacturer: msg.sender,
            isRegistered: true,
            mileage: 0 // Initialisation à 0 km
        });

        emit CarRegistered(_vin, _brand, _model, block.timestamp);
    }

    // ==========================================
    // 2. AJOUT ENTRETIEN (MÉCANICIEN)
    // ==========================================
    function addServiceLog(
        string memory _vin,
        uint256 _newMileage,
        string memory _serviceType,
        string memory _notes
    ) public {
        require(cars[_vin].isRegistered, "Erreur: Voiture introuvable !");
        
        // Sécurité : Le kilométrage ne peut pas baisser
        require(_newMileage >= cars[_vin].mileage, "Erreur: Fraude au compteur detectee !");

        // Mise à jour du compteur global de la voiture
        cars[_vin].mileage = _newMileage;

        // Création du log
        ServiceLog memory newLog = ServiceLog({
            date: block.timestamp,
            mileage: _newMileage,
            serviceType: _serviceType,
            notes: _notes,
            mechanic: msg.sender
        });
        
        // Ajout à l'historique
        carHistory[_vin].push(newLog);

        emit ServiceLogged(_vin, _newMileage, _serviceType, _notes, block.timestamp);
    }

    // ==========================================
    // 3. LECTURE (APP FLUTTER)
    // ==========================================
    // J'ai renommé cette fonction getCar pour correspondre à votre code Dart
   function getCar(string memory _vin) public view returns (
        string memory brand,
        string memory model,
        string memory color,
        string memory fuelType,
        string memory transmission,
        string memory bodyType,
        uint16 horsePower,
        uint16 year,
        uint256 manufactureDate,
        address manufacturer,
        uint256 mileage,
        bool exists
    ) {
        // 1. Si la voiture n'existe pas, on retourne des valeurs vides/nulles
        if (!cars[_vin].isRegistered) {
            return ("", "", "", "", "", "", 0, 0, 0, address(0), 0, false);
        }

        // 2. Récupération de la voiture
        Car memory c = cars[_vin];

        // 3. Retour des données (L'ordre doit être STRICTEMENT identique à la déclaration ci-dessus)
        return (
            c.brand,
            c.model,
            c.color,
            c.fuelType,
            c.transmission,
            c.bodyType,
            c.horsePower,
            c.year,
            c.manufactureDate,
            c.manufacturer, // Correction de "manufacture" en "manufacturer"
            c.mileage,
            c.isRegistered
        );
    }
    // Fonction détaillée si besoin
    function getCarDetails(string memory _vin) public view returns (
        string memory brand,
        string memory model,
        string memory color,
        string memory fuelType,
        uint16 horsePower,
        uint16 year,
        uint256 manufactureDate,
        uint256 mileage,
        bool exists
    ) {
        require(cars[_vin].isRegistered, "Car not found");
        Car memory c = cars[_vin];

        return (
            c.brand,
            c.model,
            c.color,
            c.fuelType,
            c.horsePower,
            c.year,
            c.manufactureDate,
            c.mileage,
            c.isRegistered
        );
    }
    // Publier ou Modifier une annonce
    function postAd(
        string memory _vin, 
        uint256 _price, 
        uint256 _mileage,          // ✅ Nouvel argument
        string memory _phone, 
        string memory _description,
        string memory _image 
        string memory _email      // ✅ Nouvel argument
    ) public {
        require(cars[_vin].isRegistered, "Voiture introuvable");
        
        // On crée ou écrase l'annonce existante avec les nouveaux champs
        carAds[_vin] = SaleAd({
            price: _price,
            mileage: _mileage,     // ✅ Stockage du kilométrage
            phone: _phone,
            description: _description,
            image: _image,         // ✅ Stockage de l'image
            isActive: true,
            seller: msg.sender
            email:_email
        });

        emit AdPosted(_vin, _price, msg.sender);
    }
    // Supprimer une annonce
    function removeAd(string memory _vin) public {
        require(carAds[_vin].isActive, "Aucune annonce active");
        require(carAds[_vin].seller == msg.sender, "Seul le vendeur peut supprimer");

        carAds[_vin].isActive = false;
        emit AdRemoved(_vin);
    }

    // Récupérer une annonce
function getAd(string memory _vin) public view returns (
        uint256 price, 
        uint256 mileage,      // ✅ Retourner le kilométrage
        string memory phone, 
        string memory description,
        string memory image,  // ✅ Retourner l'image
        bool isActive, 
        address seller
        string memory email
    ) {
        SaleAd memory ad = carAds[_vin];
        return (
            ad.price, 
            ad.mileage,       // ✅
            ad.phone, 
            ad.description,
            ad.image,         // ✅
            ad.isActive, 
            ad.seller
            ad.email
        );
    }
    function getCarHistory(string memory _vin) public view returns (ServiceLog[] memory) {
        return carHistory[_vin];
    }
    function getAllVinsCount() public view returns (uint256) {
        return allVins.length;
    }

    // Fonction 2 : Récupérer un VIN précis via son index (0, 1, 2...)
    function getVinByIndex(uint256 index) public view returns (string memory) {
        require(index < allVins.length, "Index hors limites");
        return allVins[index];
    }
}