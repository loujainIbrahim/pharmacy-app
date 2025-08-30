import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:phar_app/expiring_and_low_medicines/data/expiring_medicine_model.dart';
import 'package:phar_app/expiring_and_low_medicines/data/low_stock_medicine_model.dart';

import 'bloc/expiring_low_cubit.dart';

class ExpiringMedicinesDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ExpiringLowCubit()..refreshAllMedicines(),
      child: Scaffold(
        backgroundColor: Color(0xFFEEEFFC),
        appBar: AppBar(
          title: Text('Medicine Alerts'),
          centerTitle: true,
          backgroundColor: Colors.teal,
          actions: [
            IconButton(
              icon: Icon(Icons.refresh),
              onPressed: () {
                context.read<ExpiringLowCubit>().refreshAllMedicines();
              },
            ),
          ],
        ),
        body: BlocBuilder<ExpiringLowCubit, ExpiringLowState>(
          builder: (context, state) {
            return SingleChildScrollView(
              child: Column(
                children: [
                  _buildExpiringSoonCard(context),
                  _buildLowStockCard(context),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildExpiringSoonCard(BuildContext context) {
    final cubit = context.read<ExpiringLowCubit>();

    return BlocBuilder<ExpiringLowCubit, ExpiringLowState>(
      builder: (context, state) {
        return Container(
          margin: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Colors.orange),
                    SizedBox(width: 8),
                    Text(
                      'Expiring Soon',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 0),
              if (state is ExpiringMedicineLoadingState)
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (state is ExpiringMedicineErrorState)
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Error: ${state.error}'),
                )
              else if (cubit.expiringMedicines.isEmpty)
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No medicines expiring soon'),
                  )
                else
                  ...cubit.expiringMedicines.map((medicine) => ListTile(
                    leading: Icon(Icons.medication, color: Colors.red),
                    title: Text(medicine.medicine?.name ?? 'Unknown'),
                    subtitle: Text('Expires: ${medicine.expiryDate}'),
                    trailing: Text('${medicine.quantity} boxes'),
                    onTap: () {
                      _showExpiringMedicineDetails(context, medicine, true);
                    },
                  )),
              Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Total expiring medicines: ${cubit.expiringMedicines.length}',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLowStockCard(BuildContext context) {
    final cubit = context.read<ExpiringLowCubit>();

    return BlocBuilder<ExpiringLowCubit, ExpiringLowState>(
      builder: (context, state) {
        return Container(
          margin: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.inventory_2_outlined, color: Colors.red),
                    SizedBox(width: 8),
                    Text(
                      'Low Stock Medicines',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 0),
              if (state is LowMedicineLoadingState)
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (state is LowMedicineErrorState)
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Error: ${state.error}'),
                )
              else if (cubit.lowStockMedicines.isEmpty)
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No low stock medicines'),
                  )
                else
                  ...cubit.lowStockMedicines.map((medicine) => ListTile(
                    leading: Icon(Icons.medication, color: Colors.blue),
                    title: Text(medicine.medicine?.name ?? 'Unknown'),
                    subtitle: Text('Quantity: ${medicine.quantity}'),
                    trailing: Icon(Icons.warning, color: Colors.orange),
                    onTap: () {
                      _showLowMedicineDetails(context, medicine, false);
                    },
                  )),
              Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Total low stock medicines: ${cubit.lowStockMedicines.length}',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLowMedicineDetails(BuildContext context, DataLow medicine, bool isExpiring) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(medicine.medicine?.name ?? 'Unknown Medicine'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isExpiring)
              Text('Expiry Date: ${medicine.expiryDate}'),
            Text('Quantity: ${medicine.quantity}'),
            Text('Cost Price: ${medicine.costPrice}'),
            Text('Selling Price: ${medicine.sellingPrice}'),
            SizedBox(height: 16),
            if (medicine.medicine != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Type: ${medicine.medicine!.type}'),
                  Text('Titer: ${medicine.medicine!.titer}'),
                ],
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }
  void _showExpiringMedicineDetails(BuildContext context, Data medicine, bool isExpiring) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(medicine.medicine?.name ?? 'Unknown Medicine'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isExpiring)
              Text('Expiry Date: ${medicine.expiryDate}'),
            Text('Quantity: ${medicine.quantity}'),
            Text('Cost Price: ${medicine.costPrice}'),
            Text('Selling Price: ${medicine.sellingPrice}'),
            SizedBox(height: 16),
            if (medicine.medicine != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Type: ${medicine.medicine!.type}'),
                  Text('Titer: ${medicine.medicine!.titer}'),
                ],
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

}