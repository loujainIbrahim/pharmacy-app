import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/network/dioHelper.dart';
import 'CreateSaleScreen.dart';
import 'bloc/sales_cubit.dart';
import 'data/sale_model.dart';

class SalesScreen extends StatefulWidget {
  @override
  _SalesScreenState createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  String searchQuery = '';
  String selectedType = 'All';
  String selectedCompany = 'All';
  String selectedDateFilter = 'All';
  late SalesCubit _salesCubit;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    DioHelper.init();
    _salesCubit = SalesCubit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _salesCubit.loadSalesData();
      _salesCubit.loadMedicines();
      _searchController.text = searchQuery;
    });
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _salesCubit.fetchMoreSales();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }


  List<Sales> get filteredMedicines {
    return _salesCubit.sales!.where((med) {
      final matchesName =
          med.customerName!.toLowerCase().contains(searchQuery.toLowerCase());
      final matchesType =
          selectedType == 'All' || med.paymentMode == selectedType;
      final matchesCompany =
          selectedCompany == 'All' || med.customerName == selectedCompany;
      final matchesDate = _filterByDate(med.saleDate!);
      return matchesName && matchesType && matchesCompany && matchesDate;
    }).toList();
  }

  bool _filterByDate(String dateStr) {
    if (selectedDateFilter == 'All') return true;

    final medDate = DateTime.parse(dateStr);
    final now = DateTime.now();

    switch (selectedDateFilter) {
      case 'Today':
        return medDate.day == now.day &&
            medDate.month == now.month &&
            medDate.year == now.year;
      case 'This Week':
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        final endOfWeek = startOfWeek.add(Duration(days: 6));
        return medDate.isAfter(startOfWeek.subtract(Duration(days: 1))) &&
            medDate.isBefore(endOfWeek.add(Duration(days: 1)));
      case 'This Month':
        return medDate.month == now.month && medDate.year == now.year;
      default:
        return true;
    }
  }



  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {


    return BlocProvider(
      create: (context) => _salesCubit,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Sales'),
          backgroundColor: Colors.teal.shade700,
          foregroundColor: Colors.white, // ← يجعل النص أبيض
          iconTheme:
              IconThemeData(color: Colors.white), // ← يجعل الأيقونات بيضاء
          actions: [

            IconButton(
              icon: Icon(Icons.refresh),
              onPressed: () => _salesCubit.loadSalesData(reset: true),
            )
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [

              SizedBox(height: 16),
              Expanded(
                child: BlocBuilder<SalesCubit, SalesState>(
                  builder: (context, state) {
                    if (state is SalesLoadingState &&
                        _salesCubit.sales!.isEmpty) {
                      return Center(child: CircularProgressIndicator());
                    } else if (state is SalesErrorState) {
                      return Center(child: Text('Error: ${state.error}'));
                    } else if (state is SalesSuccessState ||
                        _salesCubit.sales!.isNotEmpty) {
                      return filteredMedicines.isEmpty
                          ? Center(child: Text('No results found'))
                          : ListView.builder(
                              itemCount: _salesCubit.sales!.length,
                              itemBuilder: (context, index) {
                                final med = _salesCubit.sales![index];
                                DateTime dateTime = DateTime.parse(
                                    _salesCubit.sales![index].saleDate!);
                                String formattedDate =
                                    DateFormat('yyyy-MM-dd').format(dateTime);
                                return Card(
                                  child: ListTile(
                                    title: Text(med.customerName!),
                                    subtitle: Text(
                                        'Amount: ${med.totalAmount} - Type: ${med.paymentMode}'),
                                    trailing: Text(formattedDate ?? ''),
                                  ),
                                );
                              },
                            );
                    }
                    return Center(child: Text('No Sales found'));
                  },
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => CreateSalesScreen()),
            );
          },
          backgroundColor: Colors.teal,
          child: Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
}


