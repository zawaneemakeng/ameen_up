part of 'member_id_entry_bloc.dart';

sealed class MemberIdEntryEvent extends Equatable {
  const MemberIdEntryEvent();
  @override
  List<Object?> get props => [];
}

class MemberIdSubmitted extends MemberIdEntryEvent {
  final String memId;
  const MemberIdSubmitted(this.memId);

  @override
  List<Object?> get props => [memId];
}
