// supplier_order_cubit.dart
import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:phar_app/core/network/dioHelper.dart';
import 'package:phar_app/core/network/shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/supplier_order_model.dart';

part 'supplier_order_state.dart';

class SupplierOrderCubit extends Cubit<SupplierOrderState> {
  SupplierOrderCubit() : super(SupplierOrderInitial());

  List<SupplierOrderModel> orders = [];


  static SupplierOrderCubit get(context) => BlocProvider.of(context);

  Future<void> getSupplierOrders({bool refresh = false}) async {
    if (refresh) {

      orders.clear();
      emit(SupplierOrderLoadingState());
    }
      emit(SupplierOrderLoadingState());



    try {
      print("Fetching supplier orders...");
      print("Token: $token");

      DioHelper.getData(
        url: "supplier/me/purchase-orders",

      ).then((response) {
        final jsonResponse = response.data;
        print("Supplier Orders API Response: $jsonResponse");

        final fetchedOrders = jsonResponse
            .map<SupplierOrderModel>((orderData) => SupplierOrderModel.fromJson(orderData))
            .toList();
        orders=fetchedOrders;
          // FIX: Update the orders list with fetched data
          if (refresh ) {
            orders = fetchedOrders;
          }

          emit(SupplierOrderSuccessState(orders));

      }).catchError((error) {
        print("Dio Error: ${error.toString()}");
        emit(SupplierOrderErrorState(error.toString()));
      });
    } catch (error) {
      print("Unexpected Error: $error");
      emit(SupplierOrderErrorState(error.toString()));
    }
  }

  Future<void> refreshOrders() async {
    await getSupplierOrders(refresh: true);
  }

  Future<void> updateOrderStatus(int orderId, String newStatus) async {
    emit(SupplierOrderStatusUpdatingState());

    try {
      print("Updating order $orderId status to: $newStatus");
      print("Token: $token");

      DioHelper.putData(
        url: "supplier/$orderId/status",
        data: {"status": newStatus},
      ).then((response) {
        final jsonResponse = response.data;
        print("Update Status API Response: $jsonResponse");

        // Find and update the order in our list
        final index = orders.indexWhere((order) => order.id == orderId);
        if (index != -1) {
          orders[index].status = newStatus;
          emit(SupplierOrderStatusUpdatedState(orders[index]));
          emit(SupplierOrderSuccessState(List.from(orders)));
        } else {
          emit(SupplierOrderErrorState("Order not found in local list"));
        }
      }).catchError((error) {
        print("Update Status Dio Error: ${error.toString()}");
        emit(SupplierOrderErrorState(error.toString()));
      });
    } catch (error) {
      print("Unexpected Update Error: $error");
      emit(SupplierOrderErrorState(error.toString()));
    }
  }
}