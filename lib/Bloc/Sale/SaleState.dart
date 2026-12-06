import 'package:deep_manage_app/Model/Sale/SaleModel.dart';

abstract class SaleState {}

class SaleInitial extends SaleState {}

class SaleLoading extends SaleState {}

class SaleLoaded extends SaleState {
  final List<SaleModel> sales;
  SaleLoaded(this.sales);
}

class SaleLoadedSingle extends SaleState {
  final SaleModel sale;
  SaleLoadedSingle(this.sale);
}

class SaleCreated extends SaleState {}

/// The sale could not reach the server and was saved on this phone; it syncs
/// automatically when the internet is back. A [SaleCreated], so screens that
/// only check for success keep working.
class SaleSavedOffline extends SaleCreated {}

class SaleDeleted extends SaleState {}

class SaleUpdated extends SaleState {}

class SaleRestored extends SaleState {}

class SaleError extends SaleState {
  final String message;
  SaleError(this.message);
}

/// The sale could not reach the server and could not be saved on this phone
/// either (storage error). Screens show a localised message for this case.
class SaleOfflineSaveFailed extends SaleError {
  SaleOfflineSaveFailed() : super('The sale could not be saved on this phone. Please try again.');
}
