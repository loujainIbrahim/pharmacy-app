part of 'comany_cubit.dart';

@immutable
abstract class ComanyState {}

class ComanyInitial extends ComanyState {}
class CompanySuccessState extends ComanyState {
  final List<Data>? companies;
  CompanySuccessState(this.companies);
}

class CompanyLoadingState extends ComanyState {}

class CompanyErrorState extends ComanyState {
  final String error;
  CompanyErrorState(this.error);

}

class CompanyLoadingMoreState extends ComanyState {}

class DetailsCompanyLoadingState extends ComanyState {}

class DetailsCompanySuccessState extends ComanyState {
  final CompanyResponse? detailsCompany;
  DetailsCompanySuccessState(this.detailsCompany);
}

class DetailsCompanyErrorState extends ComanyState {
  final String error;
  DetailsCompanyErrorState(this.error);
}
