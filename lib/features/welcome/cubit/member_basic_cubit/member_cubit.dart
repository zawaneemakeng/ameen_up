import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/member_models.dart';
import 'package:ameenx/features/member/domain/repositories/member_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'member_state.dart';

sealed class MemberBasicState extends Equatable {
  const MemberBasicState();
  @override
  List<Object?> get props => [];
}

class MemberBasicInitial extends MemberBasicState {
  const MemberBasicInitial();
}

class MemberBasicLoading extends MemberBasicState {
  const MemberBasicLoading();
}

class MemberBasicLoaded extends MemberBasicState {
  final MemberBasicResponse member;
  const MemberBasicLoaded(this.member);

  @override
  List<Object?> get props => [member];
}

class MemberBasicFailure extends MemberBasicState {
  final String message;
  const MemberBasicFailure(this.message);

  @override
  List<Object?> get props => [message];
}
