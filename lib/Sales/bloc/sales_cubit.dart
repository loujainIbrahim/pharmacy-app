import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:phar_app/inventory/data/inventroy_model.dart';

import '../../core/network/dioHelper.dart';
import '../../core/network/shared.dart';
import '../data/sale_model.dart';

part 'sales_state.dart';

class SalesCubit extends Cubit<SalesState> {
  SalesCubit() : super(SalesInitial());

  List<Sales>? sales = [];
  List<Data>? medicines = [];
  bool isLoadingMore = false;
  int currentPage = 1;
  final int pageSize = 10;

  static SalesCubit get(context) => BlocProvider.of(context);

  Future<void> loadMedicines() async {
    emit(MedicineLoadingState());

    try {
      final response = await DioHelper.getData(url: "inventory");

      if (response.data is Map<String, dynamic> &&
          response.data.containsKey('data')) {
        final medicinesList = (response.data['data'] as List)
            .map((item) => Data.fromJson(item))
            .toList();

        emit(MedicineSuccessState(medicinesList));
      } else {
        emit(MedicineErrorState("Invalid API response format"));
      }
    } catch (error) {
      emit(MedicineErrorState("Failed to load medicines: $error"));
    }
  }

  Future<void> loadSalesData({int page = 1, int limit = 10, bool reset = false}) async {
    if (reset) {
      emit(SalesLoadingState());
    } else {
      emit(SalesLoadingMoreState());
    }

    try {
      final response = await DioHelper.getData(
        url: "sales",
        query: {"page": page.toString(), "limit": limit.toString()},
      );

      if (response.data is Map<String, dynamic>) {
        final saleModel = SaleModel.fromJson(response.data);

        if (reset) {
          sales = saleModel.sales;
        } else {
          sales = [...sales ?? [], ...saleModel.sales ?? []];
        }

        emit(SalesSuccessState(sales ?? []));
      } else {
        emit(SalesErrorState("Invalid API response format"));
      }
    } catch (error) {
      emit(SalesErrorState("Failed to load sales: $error"));
    }
  }

  Future<void> submitSalesData(String customerName, String selectedPaymentMode,
      List<Map<String, dynamic>> items) async {
    // Prepare the data in the required format
    final data = {
      "customer_name": customerName,
      "payment_mode": selectedPaymentMode,
      "items": items.map((item) {
        return {
          "medicine_id": item['medicine_id'],
          "quantity": int.tryParse(item['quantity'] ?? '0') ?? 0,
          "unit_price": item['unit_price'] ?? '0.00',
          "cost_price": item['cost_price'] ?? '0.00',
        };
      }).toList(),
    };
    print(data);
    emit(CreateSalesLoadingState());
    print('Sending data: ${json.encode(data)}');

    DioHelper.postData(
      url: 'sales',
      data: data,
    ).then((value) {
      print('Received response status:');

      print("data value is: ${value.data}");
      emit(CreateSalesSuccessState());
      // }
    }).catchError((onError) {
      print(onError.toString());
      emit(CreateSalesErrorState(onError));
    });
  }

  void fetchMoreSales({bool reset = false}) {
    if (isLoadingMore) return;

    isLoadingMore = true;

    if (reset) {
      currentPage = 1;
    } else {
      currentPage++;
    }

    loadSalesData(page: currentPage, limit: pageSize, reset: reset)
        .then((_) => isLoadingMore = false)
        .catchError((_) => isLoadingMore = false);
  }
}