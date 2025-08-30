part of 'medicine_cubit.dart';

@immutable
abstract class MedicineState {}

class MedicineInitial extends MedicineState {}

class MedicineSuccessState extends MedicineState {
  final List<Data>? medicines;
  MedicineSuccessState(this.medicines);
}

class MedicineLoadingState extends MedicineState {}

class MedicineErrorState extends MedicineState {
  final String error;
  MedicineErrorState(this.error);
}
class AddMedicineSuccessState extends MedicineState {

  AddMedicineSuccessState();
}

class AddMedicineLoadingState extends MedicineState {}

class AddMedicineErrorState extends MedicineState {
  final String error;
  AddMedicineErrorState(this.error);
}
