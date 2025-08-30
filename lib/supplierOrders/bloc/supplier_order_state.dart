// supplier_order_state.dart
part of 'supplier_order_cubit.dart';

@immutable
abstract class SupplierOrderState {}

class SupplierOrderInitial extends SupplierOrderState {}

class SupplierOrderLoadingState extends SupplierOrderState {}

class SupplierOrderLoadingMoreState extends SupplierOrderState {}

class SupplierOrderSuccessState extends SupplierOrderState {
  final List<SupplierOrderModel> orders;

  SupplierOrderSuccessState(this.orders);
}

class SupplierOrderErrorState extends SupplierOrderState {
  final String message;

  SupplierOrderErrorState(this.message);
}

class SupplierOrderStatusUpdatingState extends SupplierOrderState {}

class SupplierOrderStatusUpdatedState extends SupplierOrderState {
  final SupplierOrderModel updatedOrder;

  SupplierOrderStatusUpdatedState(this.updatedOrder);
}