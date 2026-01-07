import 'package:equatable/equatable.dart';

abstract class EcoPointsEvent extends Equatable {
  const EcoPointsEvent();

  @override
  List<Object> get props => [];
}

class LoadCurrentPoints extends EcoPointsEvent {}

class LoadTransactionHistory extends EcoPointsEvent {}
