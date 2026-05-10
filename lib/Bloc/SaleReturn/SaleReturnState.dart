import '../../Model/SaleReturn/SaleReturnModel.dart';

abstract class SaleReturnState {}

class SaleReturnInitial extends SaleReturnState {}

class SaleReturnLoading extends SaleReturnState {}

class SaleReturnLoaded extends SaleReturnState {
  final List<SaleReturnModel> saleReturns;

  SaleReturnLoaded(this.saleReturns);
}

class SaleReturnLoadedSingle extends SaleReturnState {
  final SaleReturnModel saleReturn;

  SaleReturnLoadedSingle(this.saleReturn);
}

class SaleReturnCreated extends SaleReturnState {}

class SaleReturnUpdated extends SaleReturnState {}

class SaleReturnDeleted extends SaleReturnState {}

class SaleReturnError extends SaleReturnState {
  final String message;

  SaleReturnError(this.message);
}