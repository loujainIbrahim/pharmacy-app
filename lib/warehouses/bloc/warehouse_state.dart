part of 'warehouse_cubit.dart';

@immutable
abstract class WarehouseState {}

class WarehouseInitial extends WarehouseState {}
class WarehouseSuccessState extends WarehouseState {
  final List<WarehouseModel>? warehouses;
  WarehouseSuccessState(this.warehouses);
}

class WarehouseLoadingState extends WarehouseState {}

class WarehouseErrorState extends WarehouseState {
  final String error;
  WarehouseErrorState(this.error);
}

class WarehouseDetailSuccessState extends WarehouseState {
  final List<WarehouseDetailModel>? warehouseDetails;
  WarehouseDetailSuccessState(this.warehouseDetails);
}

class WarehouseDetailLoadingState extends WarehouseState {}

class WarehouseDetailErrorState extends WarehouseState {
  final String error;
  WarehouseDetailErrorState(this.error);
}