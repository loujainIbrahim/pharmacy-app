part of 'sales_cubit.dart';

@immutable
abstract class SalesState {}

class SalesInitial extends SalesState {}

class SalesSuccessState extends SalesState {
  final List<Sales>? sales;
  SalesSuccessState(this.sales);
}

class SalesLoadingState extends SalesState {}

class SalesErrorState extends SalesState {
  final String error;
  SalesErrorState(this.error);
}

class SalesLoadingMoreState extends SalesState {}

class CreateSalesSuccessState extends SalesState {}

class CreateSalesLoadingState extends SalesState {}

class CreateSalesErrorState extends SalesState {
  final String error;
  CreateSalesErrorState(this.error);
}

class MedicineSuccessState extends SalesState {
  final List<Data>? medicines;
  MedicineSuccessState(this.medicines);
}

class MedicineLoadingState extends SalesState {}

class MedicineErrorState extends SalesState {
  final String error;
  MedicineErrorState(this.error);
}