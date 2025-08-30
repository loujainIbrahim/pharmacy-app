import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/network/dioHelper.dart';
import '../data/warehouse_detail.dart';
import '../data/warehouse_model.dart';

part 'warehouse_state.dart';

class WarehouseCubit extends Cubit<WarehouseState> {
  WarehouseCubit() : super(WarehouseInitial());
  List<WarehouseModel>? warehouses = [];
  List<WarehouseDetailModel>? warehouseDetails = [];

  static WarehouseCubit get(context) => BlocProvider.of(context);

  Future<void> getWarehouses() async {
    emit(WarehouseLoadingState());

    await DioHelper.getData(url: "warehouse").then((value) {
      print(value.data);
      warehouses = (value.data as List)
          .map((warehouse) => WarehouseModel.fromJson(warehouse))
          .toList();
      emit(WarehouseSuccessState(warehouses));
    }).catchError((error) {
      print(error.toString());
      emit(WarehouseErrorState(error));
    });
  }

  Future<void> getWarehouseDetails(int id) async {
    emit(WarehouseDetailLoadingState());

    await DioHelper.getData(
        url: "warehouse/inventory", query: {'warehouseId': id}).then((value) {
      print(value.data);
      warehouseDetails = (value.data as List)
          .map((warehouseDetail) =>
              WarehouseDetailModel.fromJson(warehouseDetail))
          .toList();
      emit(WarehouseDetailSuccessState(warehouseDetails));
    }).catchError((error) {
      print(error.toString());
      emit(WarehouseDetailErrorState(error));
    });
  }
}
