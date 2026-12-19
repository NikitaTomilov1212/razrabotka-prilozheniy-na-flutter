import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/screens/cubit/main_screen_cubit.dart';

void main() {
  test('Invalid → Editing → Solved → Editing', () {
    final cubit = CalculatorCubit();
    addTearDown(cubit.close);
    expect(cubit.state, isA<Editing>());
    cubit.calculate();
    expect(cubit.state, isA<Invalid>());
    cubit.change(0, '1');
    cubit.change(1, '-5');
    cubit.change(2, '6');
    cubit.calculate();
    expect(cubit.state, isA<Invalid>());
    cubit.agree(true);
    cubit.calculate();
    final solution = cubit.state as Solved;
    expect(solution.d, 1);
    expect(solution.roots, [2, 3]);
    cubit.edit();
    expect(cubit.state, isA<Editing>());
    expect(cubit.state.fields, ['1', '-5', '6']);
    expect(cubit.state.consent, isTrue);
  });
  test('Repeated, zero and non-real roots', () {
    final cubit = CalculatorCubit();
    addTearDown(cubit.close);
    cubit.agree(true);
    cubit.change(0, '1');
    cubit.change(1, '0');
    cubit.change(2, '0');
    cubit.calculate();
    expect((cubit.state as Solved).roots, [0]);
    cubit.edit();
    cubit.change(2, '1');
    cubit.calculate();
    expect((cubit.state as Solved).roots, isEmpty);
  });
}
