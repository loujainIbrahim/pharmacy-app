import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/widgets/snake_bar_widget.dart';
import 'bloc/supplier_order_cubit.dart';
import 'data/supplier_order_model.dart';

class SupplierOrdersScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SupplierOrderCubit()..getSupplierOrders(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text("Supplier Orders"),
          backgroundColor: Colors.teal,
          actions: [
            BlocBuilder<SupplierOrderCubit, SupplierOrderState>(
              builder: (context, state) {
                return IconButton(
                  icon: Icon(Icons.refresh),
                  onPressed: () {
                    context.read<SupplierOrderCubit>().refreshOrders();
                  },
                );
              },
            ),
          ],
        ),
        body: BlocConsumer<SupplierOrderCubit, SupplierOrderState>(
          listener: (context, state) {
            if (state is SupplierOrderErrorState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
            if (state is SupplierOrderStatusUpdatedState) {
              ErrorSnackBar.show(context, "Updating Successfully");

            }
          },
          builder: (context, state) {
            final cubit = context.read<SupplierOrderCubit>();

            if (state is SupplierOrderLoadingState) {
              return Center(child: CircularProgressIndicator());
            }

            if (state is SupplierOrderErrorState && cubit.orders.isEmpty) {
              return Center(child: Text(state.message));
            }

            if (cubit.orders.isEmpty) {
              return Center(child: Text('No orders found'));
            }

            return ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: cubit.orders.length,
              itemBuilder: (context, index) {
                if (index == cubit.orders.length) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final order = cubit.orders[index];
                final pharmacy = order.pharmacy;
                final items = order.purchaseOrderItems ?? [];

                return OrderCard(
                  order: order,
                  onStatusUpdate: (newStatus) {
                    cubit.updateOrderStatus(order.id!, newStatus);
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class OrderCard extends StatelessWidget {
  final SupplierOrderModel order;
  final Function(String) onStatusUpdate;

  const OrderCard({
    required this.order,
    required this.onStatusUpdate,
  });

  @override
  Widget build(BuildContext context) {
    final pharmacy = order.pharmacy;
    final items = order.purchaseOrderItems ?? [];

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 4,
      margin: EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order title
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Order #${order.id}",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.edit, size: 20),
                  onPressed: () => _showStatusDialog(context),
                ),
              ],
            ),
            SizedBox(height: 8),
            // Pharmacy details
            Text("Pharmacy: ${pharmacy?.name ?? 'N/A'}"),
            Text("Address: ${pharmacy?.address ?? 'N/A'}"),
            Text("Contact: ${pharmacy?.contactNumber ?? 'N/A'}"),
            SizedBox(height: 8),
            // Order status
            Row(
              children: [
                Text(
                  "Status: ",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Chip(
                  label: Text(order.status ?? 'UNKNOWN'),
                  backgroundColor: _getStatusColor(order.status),
                  labelStyle: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                )
              ],
            ),
            SizedBox(height: 8),
            // Order items
            Text(
              "Items:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            ...items.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Text(
                  "- Medicine ID: ${item.medicineId}, Qty: ${item.quantity}, Unit Price: \$${item.unitPrice}"),
            )),
            SizedBox(height: 8),
            // Dates
            Text(
              "Order Date: ${_formatDate(order.orderDate)}",
              style: TextStyle(color: Colors.grey[700]),
            ),
            if (order.deliveryDate != null)
              Text(
                "Delivery Date: ${_formatDate(order.deliveryDate)}",
                style: TextStyle(color: Colors.grey[700]),
              ),
          ],
        ),
      ),
    );
  }

  void _showStatusDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        String? selectedStatus = order.status;

        return AlertDialog(
          title: Text('Update Order Status'),
          content: DropdownButtonFormField<String>(
            value: selectedStatus,
            onChanged: (String? newValue) {
              selectedStatus = newValue;
            },
            items: <String>['PENDING','PROCESSING', 'SHIPPED', 'DELIVERED', 'CANCELED']
                .map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Update'),
              onPressed: () {
                if (selectedStatus != null && selectedStatus != order.status) {
                  onStatusUpdate(selectedStatus!);
                }
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Color? _getStatusColor(String? status) {
    switch (status) {
      case 'PENDING':
        return Colors.orange;
      case 'SHIPPED':
        return Colors.blue;
      case 'DELIVERED':
        return Colors.green;
      case 'CANCELLED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }
}