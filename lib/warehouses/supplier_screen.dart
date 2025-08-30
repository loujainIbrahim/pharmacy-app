import 'package:flutter/material.dart';
import 'package:phar_app/warehouses/supplier_details.dart';
import 'addsuplierScreen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/warehouse_cubit.dart';

class SuppliersScreen extends StatefulWidget {

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  late WarehouseCubit _warehouseCubit;

  @override
  void initState() {
    super.initState();
    _warehouseCubit = WarehouseCubit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _warehouseCubit.getWarehouses();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => _warehouseCubit,
      child: BlocBuilder<WarehouseCubit, WarehouseState>(
        builder: (context, state) {
          if (state is WarehouseLoadingState &&
              _warehouseCubit.warehouses!.isEmpty) {
            return Center(child: CircularProgressIndicator());
          } else if (state is WarehouseErrorState) {
            return Center(child: Text('Error: ${state.error}'));
          }
          else if (state is WarehouseSuccessState ||
              _warehouseCubit.warehouses!.isNotEmpty) {
            return Scaffold(
              backgroundColor: const Color(0xFFEEEFFC),
              body: Padding(
                padding: const EdgeInsets.all(16.0),
                child: ListView.separated(
                  itemCount: _warehouseCubit.warehouses!.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final supplier = _warehouseCubit.warehouses![index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SupplierDetailsScreen(
                              id: supplier.id!,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16.0),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.15),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          leading: CircleAvatar(
                            backgroundColor: Colors.teal,
                            child: Text(
                              supplier.name!,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(
                            supplier.name!,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(supplier.contactNumber!),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                        ),
                      ),
                    );
                  },
                ),
              ),
              // floatingActionButton: FloatingActionButton(
              //   backgroundColor: Colors.teal,
              //   onPressed: () {
              //     Navigator.push(
              //       context,
              //       MaterialPageRoute(builder: (_) => AddSupplierScreen()),
              //     );
              //   },
              //   child: const Icon(Icons.add),
              // ),
            );
          }
          return Center(child: Text('No companies found'));
        },

      ),
    );
  }
}
