import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/warehouse_cubit.dart';
import 'data/warehouse_detail.dart';

class SupplierDetailsScreen extends StatefulWidget {
  final int id;

  const SupplierDetailsScreen({required this.id});

  @override
  State<SupplierDetailsScreen> createState() => _SupplierDetailsScreenState();
}

class _SupplierDetailsScreenState extends State<SupplierDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => WarehouseCubit()..getWarehouseDetails(widget.id),
      child: BlocConsumer<WarehouseCubit, WarehouseState>(
        listener: (context, state) {
          // TODO: implement listener
        },
        builder: (context, state) {
          if (state is WarehouseDetailSuccessState) {
            final inventoryItems =
                state.warehouseDetails; // Assuming this is your response list

            // Extract supplier info from first item (if available)
            final firstMedicine =
                inventoryItems!.isNotEmpty ? inventoryItems[0].medicine : null;

            return Scaffold(
              appBar: _customAppBar(),
              backgroundColor: Color(0xFFF1F3F6),
              body: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (firstMedicine != null) ...[
                      _sectionTitle("Supplier Info"),
                      _infoRow(
                          "Name",
                          firstMedicine.supplierId
                              .toString()), // You might need to fetch actual supplier name
                      _infoRow(
                          "Products Count", inventoryItems.length.toString()),
                      SizedBox(height: 20),
                    ],
                    _sectionTitle("Inventory Items"),
                    Expanded(
                      child: ListView.builder(
                        itemCount: inventoryItems.length,
                        itemBuilder: (context, index) {
                          final WarehouseDetailModel item = inventoryItems[index];
                          return _inventoryItemCard(item);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          } else if (state is WarehouseDetailLoadingState) {
            return Center(child: CircularProgressIndicator());
          } else if (state is WarehouseDetailErrorState) {
            return Scaffold(body: Center(child: Text(state.error)));
          } else {
            return Container();
          }
        },
      ),
    );
  }

  Widget _inventoryItemCard(WarehouseDetailModel item) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.medicine!.name ?? 'Unknown Medicine',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            _infoRow("Quantity", item.quantity.toString()),
            _infoRow("Cost Price", item.costPrice),
            _infoRow("Selling Price", item.sellingPrice),
            _infoRow(
                "Expiry Date", item.expiryDate?.split('T')?.first ?? 'N/A'),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          color: Colors.teal[800],
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _infoRow(String label, String? value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(
            "$label:",
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(width: 8),
          Text(
            value ?? "-",
            style: TextStyle(fontSize: 14, color: Colors.black),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _customAppBar() {
    return PreferredSize(
      preferredSize: Size.fromHeight(100),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.teal,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(30),
            bottomRight: Radius.circular(30),
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Text(
              'Supplier Details',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
