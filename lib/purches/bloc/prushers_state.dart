part of 'prushers_cubit.dart';

@immutable
abstract class PrushersState {}

class PrushersInitial extends PrushersState {}
class PrushersSuccessState extends PrushersState {
  final List<Orders>? prushers;
  PrushersSuccessState(this.prushers);
}

class PrushersLoadingState extends PrushersState {}

class PrushersErrorState extends PrushersState {
  final String error;
  PrushersErrorState(this.error);

}

class PrushersLoadingMoreState extends PrushersState {}