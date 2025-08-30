import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../core/network/dioHelper.dart';
import '../data/prusher_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'prushers_state.dart';

class PrushersCubit extends Cubit<PrushersState> {
  PrushersCubit() : super(PrushersInitial());
  List<Orders>? prushers = [];
  bool isLoadingMore = false;
  static PrushersCubit get(context) => BlocProvider.of(context);
  int currentPage = 1;
  final int pageSize = 10; // Number of products per page

  Future<void> loadOrdersData({int page = 1, int limit = 10, bool reset = false}) async {
    if (reset) {
      emit(PrushersLoadingState());
    } else {
      emit(PrushersLoadingMoreState());
    }

    try {
      final response = await DioHelper.getData(
        url: "purchase-orders",
        query: {
          "page": page.toString(),
          "limit": limit.toString(),
        },
      );
   print(response.data);
      final jsonResponse = response.data;
      if (jsonResponse is Map<String, dynamic>) {
        final prusherModel = PrusherModel.fromJson(jsonResponse);

        if (reset) {
          prushers = prusherModel.orders;
        } else {
          prushers = [...prushers ?? [], ...prusherModel.orders ?? []];
        }

        emit(PrushersSuccessState(prushers ?? []));
      } else {
        emit(PrushersErrorState("Invalid API response format"));
      }
    } catch (error) {
      emit(PrushersErrorState(error.toString()));
    }
  }
  void fetchMorePrushers({bool reset = false}) {
    if (isLoadingMore) return;

    isLoadingMore = true;

    if (reset) {
      currentPage = 1;
    } else {
      currentPage++;
    }

    final start = (currentPage - 1) * pageSize + 1;
    final end = start + pageSize - 1;
    print(start);
    print(end);
    loadOrdersData(page: start, limit: end, reset: reset).then((_) {
      isLoadingMore = false;
    });
  }
}
