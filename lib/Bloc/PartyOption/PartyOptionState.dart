import 'package:deep_manage_app/Model/PartyOption/PartyOptionModel.dart';

abstract class PartyOptionState {}

class PartyOptionInitial extends PartyOptionState {}

class PartyOptionLoading extends PartyOptionState {}

class PartyOptionLoaded extends PartyOptionState {
  final List<PartyOption> parties;

  PartyOptionLoaded(this.parties);
}

class PartyOptionError extends PartyOptionState {
  final String message;

  PartyOptionError(this.message);
}
