import 'package:flutter/material.dart';
import 'package:phar_app/core/network/cacheHelper.dart';
import 'package:phar_app/onBoarding/introPage.dart';

import '../Sales/SalesSceen.dart';
import '../companies/comany_screen.dart';
import '../inventory/inventory_screen.dart';
import '../notifications/firebase_api.dart';
import '../onBoarding/on_boarding.dart';
import '../purches/purches_order.dart';
import '../warehouses/supplier_screen.dart';

class PharmacyDashboard extends StatefulWidget {
  @override
  _PharmacyDashboardState createState() => _PharmacyDashboardState();
}

class _PharmacyDashboardState extends State<PharmacyDashboard> {
  @override
  void initState() {
    super.initState();

    FirebaseApi().initForegroundListener(context);
  }


  int _currentIndex = 2; // Default to Companies tab

  final List<Widget> _pages = [
    MedicineInventoryScreen(),
    PurchaseHistoryScreen(),
    ShowCompaniesScreen(),

    SalesScreen(),
  ];

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('English'),
              onTap: () {
                // Change to English
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: Text('العربية (Arabic)'),
              onTap: () {
                // Change to Arabic
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFEEEFFC),
      appBar: AppBar(
        backgroundColor: Colors.teal,
        elevation: 0,
        title: Text(
          'HealthCare Pharmacy',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          PopupMenuButton<String>(
            icon: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                'SJ',
                style: TextStyle(
                  color: Colors.teal,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            onSelected: (value) {
              if (value == 'logout') {
                // Handle logout
                CacheHelper.removeData(key: "auth");
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => SplashScreen()),
                );
              }
            },
            itemBuilder: (BuildContext context) => [


              PopupMenuItem(
                value: 'logout',
                child: Text('Logout'),
              ),
            ],
          ),
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory),
            label: 'Inventory',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.business),
            label: 'Companies',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.point_of_sale),
            label: 'Sales',
          ),
        ],
      ),
    );
  }
}