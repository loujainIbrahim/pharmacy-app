import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:phar_app/inventory/data/inventroy_model.dart';
import 'package:phar_app/inventory/widgets/filter_dialog.dart';

import '../core/network/dioHelper.dart';
import '../expiring_and_low_medicines/expiring_and_low_screen.dart';
import '../medicine/addnewmedicineScreen.dart';
import 'bloc/inventory_cubit.dart';

class MedicineInventoryScreen extends StatefulWidget {
  @override
  _MedicineInventoryScreenState createState() =>
      _MedicineInventoryScreenState();
}

class _MedicineInventoryScreenState extends State<MedicineInventoryScreen> {

  List<Data> filteredList = [];
  String searchQuery = '';
  late InventoryCubit _inventoryCubit;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final _quantityController = TextEditingController();
  final _costPriceController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _medicineIdController = TextEditingController(); // optional

  Timer? _debounce;
  @override
  void initState() {
    super.initState();
    DioHelper.init();
    _inventoryCubit = InventoryCubit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _inventoryCubit.loadJsonData();
    });
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _inventoryCubit.fetchMoreInventroy();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void filterSearch(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() {
        searchQuery = query;
      });
      _inventoryCubit.searchInventory(query);
    });
  }



  void sellMedicine(Data medicine) {
    if (medicine.quantity != null && medicine.quantity! > 0) {
      setState(() {
        medicine.quantity = medicine.quantity! - 1;
      });
    }
  }



  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => _inventoryCubit,
      child: Scaffold(
        floatingActionButton: FloatingActionButton(onPressed: (){
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ExpiringMedicinesDashboard()),
          );
        },child: Icon(Icons.low_priority)),
        appBar: AppBar(
          title: Text("💊 Medicine Inventory"),
          backgroundColor: Colors.teal,
          actions: [
            IconButton(
              icon: Icon(Icons.filter_list),
              onPressed: () async {
                final result = await showDialog(
                  context: context,
                  builder: (context) => FilterDialog(
                    currentFilters: _inventoryCubit.currentFilters,
                  ),
                );

                if (result != null) {
                  // Apply the filters
                  _inventoryCubit.filterInventory(result);
                }
              },
            ),
            IconButton(
              icon: Icon(Icons.refresh),
              onPressed: () => _inventoryCubit.loadJsonData(reset: true),
            ),


            IconButton(
              icon: Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AddInventoryScreen()),
                );
              },
            ),
          ],
        ),
        body: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: 'Search Medicine',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: filterSearch,
              ),
              SizedBox(height: 12),


              Expanded(  // Wrap the BlocBuilder with Expanded
                child: BlocBuilder<InventoryCubit, InventoryState>(

                  builder: (context, state) {
                    if (_inventoryCubit.isFiltering)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0),
                        child: Row(
                          children: [
                            Chip(
                              label: Text('Filters Active'),
                              backgroundColor: Colors.blue,
                              labelStyle: TextStyle(color: Colors.white),
                            ),
                            SizedBox(width: 8),
                            TextButton(
                              onPressed: () {
                                _inventoryCubit.clearFilters();
                              },
                              child: Text('Clear Filters'),
                            ),
                          ],
                        ),
                      );
                    final displayedItems = searchQuery.isEmpty
                        ? _inventoryCubit.inventories!
                        : _inventoryCubit.inventories!.where((item) =>
                        item.medicine!.name!.toLowerCase().contains(searchQuery)).toList();

                    if (state is InventoryLoadingState &&
                        (_inventoryCubit.inventories == null ||
                            _inventoryCubit.inventories!.isEmpty)) {
                      return Center(child: CircularProgressIndicator());
                    } else if (state is InventoryErrorState) {
                      return Center(child: Text('Error: ${state.error}'));
                    }else if (state is InventorySearchSuccessState) {
                      // Handle search results
                      return _buildSearchResults(state.searchResults!);
                    }else if (state is InventoryFilterSuccessState) {
                      // Handle filtered results
                      return Column(
                        children: [
                          // You might want to show the filter indicator here too
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              children: [
                                Chip(
                                  label: Text('Filters Active'),
                                  backgroundColor: Colors.blue,
                                  labelStyle: TextStyle(color: Colors.white),
                                ),
                                SizedBox(width: 8),
                                TextButton(
                                  onPressed: () {
                                    _inventoryCubit.clearFilters();
                                  },
                                  child: Text('Clear Filters'),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              Text("Filtered Items: ${state.filteredInventories!.length}",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold)),
                              Spacer(),
                              Icon(Icons.filter_list, color: Colors.blue),
                            ],
                          ),
                          SizedBox(height: 12),
                          Expanded(
                            child: ListView.builder(
                              controller: _scrollController,
                              itemCount: state.filteredInventories!.length,
                              itemBuilder: (context, index) {
                                final item = state.filteredInventories![index];
                                return MedicineCard(
                                  item: item,
                                  onSell: () => sellMedicine(item),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    }
                    else if (_inventoryCubit.inventories != null) {
                      final displayedItems = searchQuery.isEmpty
                          ? _inventoryCubit.inventories!
                          : _inventoryCubit.inventories!.where((item) =>
                          item.medicine!.name!.toLowerCase().contains(searchQuery)).toList();

                      return Column(
                        children: [
                          Row(
                            children: [
                              Text("Total Items: ${displayedItems.length}",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold)),
                              Spacer(),
                              Icon(Icons.inventory, color: Colors.brown[700]),
                            ],
                          ),
                          SizedBox(height: 12),
                          Expanded(  // Add another Expanded for the ListView
                            child: ListView.builder(
                              controller: _scrollController,
                              itemCount: displayedItems.length,
                              itemBuilder: (context, index) {
                                final item = displayedItems[index];
                                return MedicineCard(
                                  item: item,
                                  onSell: () => sellMedicine(item),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    }
                    return Center(child: Text('No inventories found'));
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
        keyboardType: TextInputType.numberWithOptions(decimal: true),
      ),
    );
  }

  Widget _buildSearchResults(List<Data> searchResults) {
    return Column(
      children: [
        Row(
          children: [
            Text("Search Results: ${searchResults.length}",
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
            Spacer(),
            IconButton(
              icon: Icon(Icons.clear),
              onPressed: () {
                setState(() {
                  searchQuery = '';
                  _searchController.clear();
                });
                _inventoryCubit.loadJsonData(reset: true);
              },
            ),
          ],
        ),
        SizedBox(height: 12),
        Expanded(
          child: ListView.builder(
            itemCount: searchResults.length,
            itemBuilder: (context, index) {
              final item = searchResults[index];
              return MedicineCard(
                item: item,
                onSell: () => sellMedicine(item),
              );
            },
          ),
        ),
      ],
    );
  }
}

class MedicineCard extends StatelessWidget {
  final Data item;
  final VoidCallback onSell;

  const MedicineCard({required this.item, required this.onSell});

  @override
  Widget build(BuildContext context) {
    final formattedDate =
        DateFormat('dd/MM/yyyy').format(DateTime.parse(item.expiryDate!));
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      margin: EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.medicine!.name!,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.blue.shade700,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Text("Qty: ${item.quantity}",
                      style: TextStyle(color: Colors.white)),
                )
              ],
            ),
            SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.circle, size: 10, color: Colors.blue),
                SizedBox(width: 4),
                Text("${item.medicine!.titer} - ${item.medicine!.type}",
                    style: TextStyle(fontSize: 14)),
              ],
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                PriceBox(
                  label: 'COST PRICE',
                  price: item.costPrice!,
                  color: Colors.red.shade100,
                  icon: Icons.monetization_on_outlined,
                  textColor: Colors.red.shade800,
                ),
                PriceBox(
                  label: 'SELLING PRICE',
                  price: item.sellingPrice!,
                  color: Colors.green.shade100,
                  icon: Icons.attach_money,
                  textColor: Colors.green.shade800,
                ),
              ],
            ),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.yellow.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today_outlined, size: 18),
                  SizedBox(width: 8),
                  Text("Expires: $formattedDate"),
                ],
              ),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: onSell,
              child: Text("Sell One"),
            )
          ],
        ),
      ),
    );
  }
}

class PriceBox extends StatelessWidget {
  final String label;
  final String price;
  final Color color;
  final IconData icon;
  final Color textColor;

  const PriceBox({
    required this.label,
    required this.price,
    required this.color,
    required this.icon,
    required this.textColor,
  });
  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: textColor.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: textColor),
                SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: textColor),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: 6),
            Text(
              "\$${price}",
              style: TextStyle(
                  color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}


