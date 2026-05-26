import 'package:equatable/equatable.dart';

abstract class ProductOverviewEvent extends Equatable {
  const ProductOverviewEvent();

  @override
  List<Object?> get props => [];
}

class LoadOverviewProducts extends ProductOverviewEvent {
  final int? page;
  final int? size;

  const LoadOverviewProducts({this.page, this.size});

  @override
  List<Object?> get props => [page, size];
}