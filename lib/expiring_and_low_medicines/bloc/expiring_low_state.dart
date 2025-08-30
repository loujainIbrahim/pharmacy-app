part of 'expiring_low_cubit.dart';

@immutable
abstract class ExpiringLowState {}

class ExpiringLowInitial extends ExpiringLowState {}

class ExpiringMedicineLoadingState extends ExpiringLowState {}

class ExpiringMedicineSuccessState extends ExpiringLowState {
  final List<Data> expiringMedicines;
  ExpiringMedicineSuccessState(this.expiringMedicines);
}

class ExpiringMedicineErrorState extends ExpiringLowState {
  final String error;
  ExpiringMedicineErrorState(this.error);
}

class LowMedicineLoadingState extends ExpiringLowState {}

class LowMedicineSuccessState extends ExpiringLowState {
  final List<DataLow> lowMedicines;
  LowMedicineSuccessState(this.lowMedicines);
}

class LowMedicineErrorState extends ExpiringLowState {
  final String error;
  LowMedicineErrorState(this.error);
}