import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:phar_app/core/network/dioHelper.dart';
import 'package:phar_app/core/network/shared.dart';
import 'package:phar_app/expiring_and_low_medicines/data/expiring_medicine_model.dart';
import 'package:phar_app/expiring_and_low_medicines/data/low_stock_medicine_model.dart';

part 'expiring_low_state.dart';

class ExpiringLowCubit extends Cubit<ExpiringLowState> {
  ExpiringLowCubit() : super(ExpiringLowInitial());

  List<Data> expiringMedicines = [];
  List<DataLow> lowStockMedicines = [];

  Future<void> getExpiringMedicines({bool refresh = false}) async {
    if (refresh) {
      expiringMedicines.clear();
    }
    emit(ExpiringMedicineLoadingState());

    try {
      print("Fetching expiring medicines...");
      print("Token: $token");

      DioHelper.getData(
        url: "inventory/expiring-soon",
      ).then((response) {
        final jsonResponse = response.data;
        print("Expiring Medicines API Response: $jsonResponse");

        final expiringMedicineModel = ExpiringMidicineModel.fromJson(jsonResponse);

        // Explicit type conversion
        if (expiringMedicineModel.data != null) {
          expiringMedicines = List<Data>.from(expiringMedicineModel.data!);
        } else {
          expiringMedicines = [];
        }

        emit(ExpiringMedicineSuccessState(expiringMedicines));
      }).catchError((error) {
        print("Dio Error: ${error.toString()}");
        emit(ExpiringMedicineErrorState(error.toString()));
      });
    } catch (error) {
      print("Unexpected Error: $error");
      emit(ExpiringMedicineErrorState(error.toString()));
    }
  }

  Future<void> getLowStockMedicines({bool refresh = false}) async {
    if (refresh) {
      lowStockMedicines.clear();
    }
    emit(LowMedicineLoadingState());

    try {
      print("Fetching low stock medicines...");
      print("Token: $token");

      DioHelper.getData(
        url: "inventory/low-stock",
      ).then((response) {
        final jsonResponse = response.data;
        print("Low Stock Medicines API Response: $jsonResponse");

        final lowStockMedicineModel = LowStockMedicineModel.fromJson(jsonResponse);

        // Explicit type conversion
        if (lowStockMedicineModel.dataa != null) {
          lowStockMedicines = List<DataLow>.from(lowStockMedicineModel.dataa!);
        } else {
          lowStockMedicines = [];
        }

        emit(LowMedicineSuccessState(lowStockMedicines));
      }).catchError((error) {
        print("Dio Error: ${error.toString()}");
        emit(LowMedicineErrorState(error.toString()));
      });
    } catch (error) {
      print("Unexpected Error: $error");
      emit(LowMedicineErrorState(error.toString()));
    }
  }

  Future<void> refreshAllMedicines() async {
    await Future.wait([
      getExpiringMedicines(refresh: true),
      getLowStockMedicines(refresh: true),
    ]);
  }
}