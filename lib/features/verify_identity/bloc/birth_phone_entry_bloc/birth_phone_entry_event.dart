part of 'birth_phone_entry_bloc.dart';

sealed class BirthPhoneEntryEvent extends Equatable {
  const BirthPhoneEntryEvent();
  @override
  List<Object?> get props => [];
}

class BirthPhoneSubmitted extends BirthPhoneEntryEvent {
  final String birthDate; // 'YYYY-MM-DD'
  final String mobileTel;

  const BirthPhoneSubmitted({required this.birthDate, required this.mobileTel});

  @override
  List<Object?> get props => [birthDate, mobileTel];
}
