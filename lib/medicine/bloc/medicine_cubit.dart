import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:phar_app/medicine/data/medicine_model.dart';

import '../../core/network/dioHelper.dart';
import '../../core/network/shared.dart';
import '../../inventory/bloc/inventory_cubit.dart';

part 'medicine_state.dart';

class MedicineCubit extends Cubit<MedicineState> {
  MedicineCubit() : super(MedicineInitial());
  List<Data>? medicines = [];
  static MedicineCubit get(context) => BlocProvider.of(context);
  List<Data> get filteredMedicines => _filteredMedicines;
  List<Data> _filteredMedicines = [];
  void searchMedicines(String query) {
    if (query.isEmpty) {
      _filteredMedicines = medicines!;
    } else {
      _filteredMedicines = medicines!
          .where((medicine) =>
              medicine.name!.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    emit(MedicineSuccessState(_filteredMedicines));
  }

  Future<void> loadMedicines() async {
    emit(MedicineLoadingState());

    try {
      print("Fetching medicines...");
      print("Token: $token");

      DioHelper.getData(url: "medicines").then((response) {
        final jsonResponse = response.data;
        print("API Response: $jsonResponse");

        // Check if response is a Map and contains 'data' key
        if (jsonResponse is Map<String, dynamic> &&
            jsonResponse.containsKey('data')) {
          // Convert each item in the list to Data object
          final medicineList = (jsonResponse['data'] as List)
              .map((item) => Data.fromJson(item))
              .toList();

          medicines = medicineList;

          emit(MedicineSuccessState(medicineList));
        } else {
          emit(MedicineErrorState("Invalid API response format"));
        }
      }).catchError((error) {
        print("Dio Error: ${error.toString()}");
        emit(MedicineErrorState(error.toString()));
      });
    } catch (error) {
      print("Unexpected Error: $error");
      emit(MedicineErrorState(error.toString()));
    }
  }

  void AddMedicine(int medicine_id, String location_type, int quantity,
      int cost_price, int selling_price, String expiry_date) {
    emit(AddMedicineLoadingState());

    // Create the request data as a Map
    final data = {
      "medicine_id": medicine_id,
      "location_type": location_type,
      "quantity": quantity,
      "cost_price": cost_price,
      "selling_price": selling_price,
      "expiry_date": expiry_date
    };
// final data ={
//   "medicine_id":10,
//   "location_type":"PHARMACY",
//   "quantity":10,
//   "cost_price":25000,
//   "selling_price":30000,
//   "expiry_date":"2027-09-05T00:00:00Z"
// };
    DioHelper.postData(
      url: 'inventory/create',
      data: data, // Send as request body
    ).then((onValue) {
      print(onValue.data);
      InventoryCubit()..loadJsonData();
      listMedicines=medicines;
      emit(AddMedicineSuccessState());
    }).catchError((onError) {
      print('Error: ${onError.toString()}');
      // if (onError is DioError) {
      //   print('Detailed error: ${onError.response?.data}');
      // }
      emit(AddMedicineErrorState(onError.toString()));
    });
  }
}
