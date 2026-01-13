import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AnalyticsScreen(),
    ),
  );
}

class CarBrands {
  static const List<String> list = [
    // القائمة العالمية
    'Toyota', 'Hyundai', 'Kia', 'Mercedes-Benz', 'BMW', 'Audi', 
    'Volkswagen', 'Ford', 'Chevrolet', 'Nissan', 'Honda', 'Mazda', 
    'Lexus', 'Range Rover', 'Jeep', 'GMC', 'Dodge',
    'Mitsubishi', 'Subaru', 'Suzuki', 'Porsche', 'Ferrari', 
    'Lamborghini', 'Volvo', 'Land Rover', 'Peugeot', 'Renault', 
    'Tesla', 'Genesis', 'MG', 'Changan', 'Geely'
  ];
}
// ملف: lib/analytics_screen.dart

// نموذج البيانات لنقطة واحدة في الرسم البياني
class MonthlyStats {
  final int index;          // ترتيب النقطة (X-axis)
  final String label;       // النص الظاهر (تاريخ)
  final double newCarSales; // مبيعات الجديد
  final double usedCarSales;// مبيعات المستعمل

  MonthlyStats(this.index, this.label, this.newCarSales, this.usedCarSales);
}

class AnalyticsScreen extends StatefulWidget {
  @override
  _AnalyticsScreenState createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  // المتغيرات الرئيسية
  String? _selectedBrand;
  String? _selectedModel;
  int _selectedDurationMonths = 6; // الافتراضي 6 أشهر

  // قوائم البيانات
  List<String> _availableModels = [];
  bool _isLoadingModels = false;
  List<MonthlyStats> _currentData = [];

  @override
  void initState() {
    super.initState();
    // إعداد القيم الافتراضية عند فتح الصفحة
    _selectedBrand = CarBrands.list.first;
    _fetchModelsForBrand(_selectedBrand!);
  }

  // --- 1. محاكاة الاتصال بالمصنع (Server Simulation) ---
  Future<void> _fetchModelsForBrand(String brand) async {
    setState(() {
      _isLoadingModels = true;
      _selectedModel = null;
      _availableModels = [];
    });

    // محاكاة تأخير الشبكة (نصف ثانية)
    await Future.delayed(Duration(milliseconds: 500));

    // في الواقع، هنا يتم استدعاء API. سنستخدم بيانات وهمية للتجربة:
    List<String> mockModels = [];
    if (brand == 'Toyota') mockModels = ['Corolla', 'Camry', 'Yaris', 'Hilux', 'Land Cruiser'];
    else if (brand == 'BMW') mockModels = ['Series 3', 'Series 5', 'Series 7', 'X5', 'X6'];
    else if (brand == 'Mercedes-Benz') mockModels = ['C-Class', 'E-Class', 'S-Class', 'G-Class'];
    else if (brand == 'Hyundai') mockModels = ['Accent', 'Elantra', 'Sonata', 'Tucson'];
    else mockModels = ['Model Standard', 'Model Sport', 'Model Luxury']; // لباقي الماركات

    setState(() {
      _availableModels = mockModels;
      _selectedModel = mockModels.first; // اختيار تلقائي لأول موديل
      _isLoadingModels = false;
      _generateChartData(); // توليد الأرقام
    });
  }

  // --- 2. توليد بيانات الرسم البياني (Math Logic) ---
  void _generateChartData() {
    _currentData = [];
    Random random = Random();
    DateTime now = DateTime.now();

    for (int i = 0; i < _selectedDurationMonths; i++) {
      // حساب التاريخ بالرجوع للوراء
      DateTime pastDate = DateTime(now.year, now.month - (_selectedDurationMonths - i - 1));
      
      // منطق تسمية المحور (Labels Logic)
      String label;
      if (_selectedDurationMonths > 24) {
        // إذا المدة طويلة (5 سنوات)، نظهر السنة فقط عند شهر يناير
        label = (pastDate.month == 1) ? "${pastDate.year}" : "";
      } else {
        // إذا المدة قصيرة، نظهر الشهر/السنة
        label = "${pastDate.month}/${pastDate.year.toString().substring(2)}";
      }

      // إضافة بيانات عشوائية للمحاكاة
      _currentData.add(MonthlyStats(
        i,
        label,
        random.nextDouble() * 50 + 20, // أرقام عشوائية للجديد
        random.nextDouble() * 40 + 10, // أرقام عشوائية للمستعمل
      ));
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("تحليل سوق السيارات"),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- قسم الفلترة ---
            _buildFilterCard(),
            
            SizedBox(height: 20),

            // --- قسم الرسوم البيانية ---
            if (_currentData.isNotEmpty) ...[
              _buildChartContainer("مبيعات السيارات الجديدة (New)", Colors.blue, (s) => s.newCarSales),
              SizedBox(height: 15),
              _buildChartContainer("مبيعات السيارات المستعملة (Used)", Colors.orange, (s) => s.usedCarSales),
            ]
          ],
        ),
      ),
    );
  }

  // تصميم كارت الفلترة
  Widget _buildFilterCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // القائمة المنسدلة للماركات
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: "الماركة (Brand)",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                prefixIcon: Icon(Icons.car_rental),
              ),
              value: _selectedBrand,
              items: CarBrands.list.map((brand) => DropdownMenuItem(value: brand, child: Text(brand))).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedBrand = val);
                  _fetchModelsForBrand(val);
                }
              },
            ),
            SizedBox(height: 15),

            // القائمة المنسدلة للموديلات
            _isLoadingModels 
              ? Center(child: LinearProgressIndicator()) 
              : DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: "الموديل (Model)",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    prefixIcon: Icon(Icons.directions_car),
                  ),
                  value: _selectedModel,
                  items: _availableModels.map((model) => DropdownMenuItem(value: model, child: Text(model))).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedModel = val;
                      _generateChartData();
                    });
                  },
                ),
            
            Divider(height: 30),
            Text("المدى الزمني:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700])),
            SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _durationChip(1, "شهر"),
                  _durationChip(6, "6 أشهر"),
                  _durationChip(12, "سنة"),
                  _durationChip(60, "5 سنوات"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // زر اختيار المدة
  Widget _durationChip(int months, String label) {
    bool isSelected = _selectedDurationMonths == months;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: Colors.blue[800],
        labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
        onSelected: (bool selected) {
          if (selected) {
            setState(() {
              _selectedDurationMonths = months;
              _generateChartData();
            });
          }
        },
      ),
    );
  }

  // حاوية الرسم البياني
  Widget _buildChartContainer(String title, Color color, double Function(MonthlyStats) getValue) {
    // حساب أقصى ارتفاع لضمان جمالية الرسم
    double maxY = _currentData.map(getValue).reduce(max) + 10;

    return Container(
      height: 300,
      padding: EdgeInsets.fromLTRB(16, 20, 24, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
          SizedBox(height: 20),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 35, interval: 20)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1, // السماح برسم كل نقطة، والتحكم يكون في الدالة بالأسفل
                      getTitlesWidget: (value, meta) {
                        int index = value.toInt();
                        if (index >= 0 && index < _currentData.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              _currentData[index].label,
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey),
                            ),
                          );
                        }
                        return Text("");
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: true, border: Border(bottom: BorderSide(color: Colors.grey[300]!), left: BorderSide(color: Colors.grey[300]!))),
                minX: 0,
                maxX: (_currentData.length - 1).toDouble(),
                minY: 0,
                maxY: maxY,
                lineBarsData: [
                  LineChartBarData(
                    spots: _currentData.map((e) => FlSpot(e.index.toDouble(), getValue(e))).toList(),
                    isCurved: true,
                    color: color,
                    barWidth: _selectedDurationMonths > 24 ? 2 : 4, // تنحيف الخط إذا كانت البيانات كثيرة
                    isStrokeCapRound: true,
                    dotData: FlDotData(show: _selectedDurationMonths < 12), // إخفاء النقاط في المدد الطويلة
                    belowBarData: BarAreaData(show: true, color: color.withOpacity(0.15)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}