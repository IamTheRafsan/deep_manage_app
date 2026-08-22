import 'package:equatable/equatable.dart';

abstract class ProductOverviewEvent extends Equatable {
  const ProductOverviewEvent();

  @override
  List<Object?> get props => [];
}

class LoadOverviewProducts extends ProductOverviewEvent {
  final int? page;
  final int? size;
  final String? status;

  const LoadOverviewProducts({this.page, this.size, this.status});

  @override
  List<Object?> get props => [page, size, status];
}