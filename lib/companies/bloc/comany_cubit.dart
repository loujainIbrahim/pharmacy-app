import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:phar_app/companies/data/companyModel.dart';


import '../../core/network/dioHelper.dart';
import '../data/detailCompanyModel.dart';

part 'comany_state.dart';

class ComanyCubit extends Cubit<ComanyState> {
  ComanyCubit() : super(ComanyInitial());
  List<Data>? companies = [];
  bool isLoadingMore = false;
  // List<DetailsProductModel>? detailsProduct;
  static ComanyCubit get(context) => BlocProvider.of(context);
  int currentPage = 1;
  final int pageSize = 10; // Number of products per page
  String? currentFilter;

  Future<void> loadJsonData({
    int page = 1,
    int limit = 10,
    bool reset = false,
    String? search,
    String? filter// Add search param
  }) async {
    if (reset) {
      emit(CompanyLoadingState());
    } else {
      emit(CompanyLoadingMoreState());
    }

    try {
      Map<String, dynamic> queryParams = {
        "page": page.toString(),
        "limit": limit.toString(),
      };
      if (search != null && search.isNotEmpty) {
        queryParams["search"] = search;
      }

      // Add filter if provided
      if (filter != null && filter.isNotEmpty) {
        queryParams["filter"] = filter;
      }
      final response = await DioHelper.getData(
        url: "companies/all",
        query: queryParams,

      );

      final jsonResponse = response.data;
      if (jsonResponse is Map<String, dynamic>) {
        final companyModel = CompanyModel.fromJson(jsonResponse);

        if (reset) {
          companies = companyModel.data;
        } else {
          companies = [...companies ?? [], ...companyModel.data ?? []];
        }

        emit(CompanySuccessState(companies ?? []));
      } else {
        emit(CompanyErrorState("Invalid API response format"));
      }
    } catch (error) {
      emit(CompanyErrorState(error.toString()));
    }
  }

  void fetchMoreCompanies({bool reset = false, String? search,String? filter}) {
    if (isLoadingMore) return;

    isLoadingMore = true;

    if (reset) {
      currentPage = 1;
    } else {
      currentPage++;
    }

    final start = currentPage;
    loadJsonData(page: start, limit: pageSize, reset: reset, search: search,filter: filter)
        .then((_) {
      isLoadingMore = false;
    });
  }

  void applyFilter(String filter) {
    currentFilter = filter;
    currentPage = 1;
    loadJsonData(reset: true, filter: filter);
  }

  // Add a method to clear filter
  void clearFilter() {
    currentFilter = null;
    currentPage = 1;
    loadJsonData(reset: true);
  }
  void loadDetailsCompanyData(int id) async {
    emit(DetailsCompanyLoadingState());
    print("this is company details");
    await DioHelper.getData(
        url: 'companies/$id')
        .then((value) {
      print(id);
      // print(value.data["images"]);
      print(value.data);
      final jsonResponse = value.data;
      CompanyResponse companyResponse = CompanyResponse.fromJson(jsonResponse);

      emit(DetailsCompanySuccessState(companyResponse));
    }).catchError((onError) {
      print(onError.toString());
      emit(DetailsCompanyErrorState(onError.toString()));
    });
  }
}
