import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/network/dioHelper.dart';
import 'bloc/prushers_cubit.dart';
import 'data/prusher_model.dart';

class PurchaseHistoryScreen extends StatefulWidget {
  @override
  _PurchaseHistoryScreenState createState() => _PurchaseHistoryScreenState();
}

class _PurchaseHistoryScreenState extends State<PurchaseHistoryScreen> {
  late PrushersCubit _prusherCubit;
  final ScrollController _scrollController = ScrollController();
  String _calculateTotal(Orders order) {
    double total = order.purchaseOrderItems?.fold(0.0, (sum, item) {
          final quantity = item.quantity ?? 0;
          final price = double.tryParse(item.unitPrice ?? "0") ?? 0;
          return sum! + quantity * price;
        }) ??
        0.0;
    return total.toStringAsFixed(2);
  }

  @override
  void initState() {
    super.initState();
    DioHelper.init();
    _prusherCubit = PrushersCubit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _prusherCubit.loadOrdersData();
    });
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _prusherCubit.fetchMorePrushers();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'DELIVERED':
        return Colors.green;
      case 'Pending':
        return Colors.orange;
      case 'Cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => _prusherCubit,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Purchase History'),
          actions: [
            IconButton(
              icon: Icon(Icons.refresh),
              onPressed: () => _prusherCubit.loadOrdersData(reset: true),
            ),
          ],
        ),
        body: BlocBuilder<PrushersCubit, PrushersState>(
          builder: (context, state) {
            if (state is PrushersLoadingState &&
                _prusherCubit.prushers!.isEmpty) {
              return Center(child: CircularProgressIndicator());
            } else if (state is PrushersErrorState) {
              return Center(child: Text('Error: ${state.error}'));
            } else if (state is PrushersSuccessState ||
                _prusherCubit.prushers!.isNotEmpty) {
              return _prusherCubit.prushers!.isEmpty
                  ? Center(child: Text('No orders found'))
                  : ListView.builder(
                      controller: _scrollController,
                      padding: EdgeInsets.all(12),
                      itemCount: _prusherCubit.prushers!.length,
                      itemBuilder: (context, index) {
                        final purchase = _prusherCubit.prushers![index];
                        DateTime dateTime = DateTime.parse(purchase.orderDate!);
                        String formattedDate =
                            DateFormat('yyyy-MM-dd').format(dateTime);
                        return Card(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          margin: EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            leading: Icon(Icons.shopping_cart_outlined,
                                color: Colors.teal),
                            title: Text('Order #${purchase.id}'),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Date: $formattedDate'),
                                Text(
                                    'Items: ${purchase.purchaseOrderItems?.length ?? 0}'),
                                Text('Total: \$${_calculateTotal(purchase)}'),
                              ],
                            ),
                            trailing: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: _statusColor(purchase.status!)
                                    .withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                purchase.status!,
                                style: TextStyle(
                                  color: _statusColor(purchase.status!),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            isThreeLine: true,
                            onTap: () {
                              // إذا أردت عرض تفاصيل الطلب
                            },
                          ),
                        );
                      },
                    );
            }
            return Center(child: Text('No data found'));
          },
        ),
      ),
    );
  }
}
