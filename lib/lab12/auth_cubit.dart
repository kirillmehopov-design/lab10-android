import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({this.delay = const Duration(milliseconds: 900)})
      : super(const AuthInitial());

  final Duration delay;

  Future<void> login(String email, String password) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    await Future<void>.delayed(delay);
    if (isClosed) return;
    final normalized = email.trim().toLowerCase();
    if (normalized == 'student@narxoz.kz' && password == '123456') {
      emit(const AuthSuccess('Narxoz Student', 'student@narxoz.kz'));
    } else {
      emit(const AuthError('Incorrect email or password. Try again.'));
    }
  }
}
