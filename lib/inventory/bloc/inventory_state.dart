part of 'inventory_cubit.dart';

@immutable
abstract class InventoryState {}

class InventoryInitial extends InventoryState {}
class InventorySuccessState extends InventoryState {
  final List<Data>? inventories;
  InventorySuccessState(this.inventories);
}

class InventoryLoadingState extends InventoryState {}

class InventoryErrorState extends InventoryState {
  final String error;
  InventoryErrorState(this.error);

}

class InventoryLoadingMoreState extends InventoryState {}

class InventorySearchSuccessState extends InventoryState {
  final List<Data>? searchResults;
  InventorySearchSuccessState(this.searchResults);
}
class InventoryFilterSuccessState extends InventoryState {
  final List<Data>? filteredInventories;
  InventoryFilterSuccessState(this.filteredInventories);
}