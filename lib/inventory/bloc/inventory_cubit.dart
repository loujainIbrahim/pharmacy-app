import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:phar_app/inventory/data/inventroy_model.dart';

import '../../core/network/dioHelper.dart';
import '../../core/network/shared.dart';

part 'inventory_state.dart';

class InventoryCubit extends Cubit<InventoryState> {
  InventoryCubit() : super(InventoryInitial());
  List<Data>? inventories = [];
  List<Data>? searchResults = [];
  bool isSearching = false;
  bool isLoadingMore = false;
  Map<String, dynamic> currentFilters = {};
  bool isFiltering = false;
  static InventoryCubit get(context) => BlocProvider.of(context);
  int currentPage = 1;
  final int pageSize = 10; // Number of products per page

  Future<void> loadJsonData({
    int page = 1,
    int limit = 10,
    bool reset = false,
  }) async {
    if (reset) {
      emit(InventoryLoadingState());
    } else {
      emit(InventoryLoadingMoreState());
    }

    try {
      print("Fetching companies...");
      print("Token: $token");

      DioHelper.getData(
            url: "inventory",
            query: {"page": page.toString(), "limit": limit.toString()},
          )
          .then((response) {
            final jsonResponse = response.data;
            print("API Response: $jsonResponse");

            // Check if response is a Map and contains 'data' key
            if (jsonResponse is Map<String, dynamic> &&
                jsonResponse.containsKey('data')) {
              final inventroyList =
                  jsonResponse['data'] as List; // Extract the List from the Map
              final paginatedInventroy = inventroyList
                  .map<Data>((inventroyData) => Data.fromJson(inventroyData))
                  .toList();

              if (reset) {
                inventories = paginatedInventroy;
              } else {
                inventories = [
                  ...inventories!,
                  ...paginatedInventroy,
                ]; // Merge lists safely
              }

              emit(InventorySuccessState(inventories!));
            } else {
              emit(InventoryErrorState("Invalid API response format"));
            }
          })
          .catchError((error) {
            print("Dio Error: ${error.toString()}");
            emit(InventoryErrorState(error.toString()));
          });
    } catch (error) {
      print("Unexpected Error: $error");
      emit(InventoryErrorState(error.toString()));
    }
  }

  void fetchMoreInventroy({bool reset = false}) {
    if (isLoadingMore) return;

    isLoadingMore = true;
    emit(InventoryLoadingMoreState());

    if (reset) {
      currentPage = 1;
    } else {
      currentPage++;
    }

    loadJsonData(page: currentPage, limit: pageSize, reset: reset).then((_) {
      isLoadingMore = false;
    });
  }

  Future<void> searchInventory(String query) async {
    if (query.isEmpty) {
      // If query is empty, reset to normal inventory
      isSearching = false;
      loadJsonData(reset: true);
      return;
    }

    isSearching = true;
    emit(InventoryLoadingState());

    try {
      print("Searching inventory for: $query");
      print("Token: $token");

      DioHelper.getData(url: "inventory", query: {"search": query})
          .then((response) {
            final jsonResponse = response.data;
            print("Search API Response: $jsonResponse");

            if (jsonResponse is Map<String, dynamic> &&
                jsonResponse.containsKey('data')) {
              final inventoryList = jsonResponse['data'] as List;
              searchResults = inventoryList
                  .map<Data>((inventoryData) => Data.fromJson(inventoryData))
                  .toList();

              emit(InventorySearchSuccessState(searchResults!));
            } else {
              emit(InventoryErrorState("Invalid search response format"));
            }
          })
          .catchError((error) {
            print("Search Dio Error: ${error.toString()}");
            emit(InventoryErrorState(error.toString()));
          });
    } catch (error) {
      print("Unexpected Search Error: $error");
      emit(InventoryErrorState(error.toString()));
    }
  }
  Future<void> filterInventory(Map<String, dynamic> filters) async {
    isFiltering = true;
    currentFilters = filters;
    emit(InventoryLoadingState());

    try {
      print("Filtering inventory with: $filters");
      print("Token: $token");

      // Convert filters to JSON string as required by your API
      String filterJson = jsonEncode(filters);

      DioHelper.getData(
        url: "inventory",
        query: {
          "filter": filterJson,
          "page": "1", // Start from first page when filtering
          "limit": pageSize.toString(),
        },
      ).then((response) {
        final jsonResponse = response.data;
        print("Filter API Response: $jsonResponse");

        if (jsonResponse is Map<String, dynamic> &&
            jsonResponse.containsKey('data')) {
          final inventoryList = jsonResponse['data'] as List;
          inventories = inventoryList
              .map<Data>((inventoryData) => Data.fromJson(inventoryData))
              .toList();

          emit(InventorySuccessState(inventories!));
        } else {
          emit(InventoryErrorState("Invalid filter response format"));
        }
      }).catchError((error) {
        print("Filter Dio Error: ${error.toString()}");
        emit(InventoryErrorState(error.toString()));
      });
    } catch (error) {
      print("Unexpected Filter Error: $error");
      emit(InventoryErrorState(error.toString()));
    }
  }

// Add a method to clear filters
  void clearFilters() {
    isFiltering = false;
    currentFilters = {};
    loadJsonData(reset: true);
  }
}
