part of 'id_card_entry_bloc.dart';

sealed class IdCardEntryEvent extends Equatable {
  const IdCardEntryEvent();
  @override
  List<Object?> get props => [];
}

class IdCardSubmitted extends IdCardEntryEvent {
  final String idCard;
  const IdCardSubmitted(this.idCard);

  @override
  List<Object?> get props => [idCard];
}
