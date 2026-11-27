import 'package:flutter_test/flutter_test.dart';
import 'package:lab10_from_lab9/lab12/auth_cubit.dart';
import 'package:lab10_from_lab9/lab12/auth_state.dart';
import 'package:lab10_from_lab9/lab12/cart_bloc.dart';
import 'package:lab10_from_lab9/lab12/lab12_product.dart';

void main() {
  test('AuthCubit initial -> loading -> success, Equatable props', () async {
    final cubit = AuthCubit(delay: Duration.zero);
    final emitted = <AuthState>[];
    final sub = cubit.stream.listen(emitted.add);
    expect(cubit.state, const AuthInitial());
    await cubit.login('student@narxoz.kz', '123456');
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(emitted, [const AuthLoading(),
      const AuthSuccess('Narxoz Student', 'student@narxoz.kz')]);
    expect(const AuthSuccess('Narxoz Student','student@narxoz.kz'),
      const AuthSuccess('Narxoz Student','student@narxoz.kz'));
    await sub.cancel();
    await cubit.close();
  });

  test('AuthCubit incorrect credentials -> error', () async {
    final cubit = AuthCubit(delay: Duration.zero);
    await cubit.login('student@narxoz.kz', 'wrong');
    expect(cubit.state, isA<AuthError>());
    await cubit.close();
  });

  test('CartBloc add, duplicate count, total, remove and clear', () async {
    final bloc = CartBloc();
    const item = Lab12Product(
      id: 88, name: 'Sneaker', price: 29.75, icon: '👟');
    bloc.add(const AddProductEvent(item));
    await bloc.stream.firstWhere((s) => s.count == 1);
    expect(bloc.state.totalPrice, 29.75);
    bloc.add(const AddProductEvent(item));
    await bloc.stream.firstWhere((s) => s.count == 2);
    expect(bloc.state.totalPrice, 59.50);
    expect(bloc.state.items.single.quantity, 2);
    bloc.add(const RemoveProductEvent(88));
    await bloc.stream.firstWhere((s) => s.count == 1);
    expect(bloc.state.totalPrice, 29.75);
    bloc.add(const ClearCartEvent());
    await bloc.stream.firstWhere((s) => s.count == 0);
    expect(bloc.state.totalPrice, 0);
    expect(bloc.state.items, isEmpty);
    await bloc.close();
  });
}
