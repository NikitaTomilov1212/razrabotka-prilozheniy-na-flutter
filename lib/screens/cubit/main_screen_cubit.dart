import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
part 'main_screen_state.dart';

class CalculatorCubit extends Cubit<CalculatorState> {
  CalculatorCubit() : super(const Editing(['', '', ''], false));
  void change(int i, String v) {
    final fields = List<String>.of(state.fields);
    fields[i] = v;
    emit(
      Editing(List.unmodifiable(fields), state.consent, checked: state.checked),
    );
  }

  void agree(bool v) => emit(Editing(state.fields, v, checked: state.checked));
  void edit() => emit(Editing(state.fields, state.consent));
  double? parse(String s) =>
      double.tryParse(s.trim().replaceAll(',', '.').replaceAll('−', '-'));

  String? error(int i) {
    final s = state.fields[i];
    final x = parse(s);
    if (x == null || !x.isFinite) return 'Введите число';
    if (i == 0 && x == 0) return 'a не может быть нулём';
    if (x.abs() > 1e100 || (x != 0 && x.abs() < 1e-100)) {
      return 'Модуль числа вне диапазона 10⁻¹⁰⁰…10¹⁰⁰';
    }
    return null;
  }

  void calculate() {
    if (!state.consent || [0, 1, 2].any((i) => error(i) != null)) {
      emit(Invalid(state.fields, state.consent));
      return;
    }
    final [a, b, c] = state.fields.map((s) => parse(s)!).toList();
    final raw = b * b - 4 * a * c;
    final d = raw.abs() <= 1e-15 * (b * b + (4 * a * c).abs()) ? 0.0 : raw;
    final roots = <double>[];
    if (d == 0) {
      roots.add(-b / (2 * a));
    }
    if (d > 0) {
      // Эквивалентная формула уменьшает потерю точности при вычитании.
      final q = -0.5 * (b + (b < 0 ? -sqrt(d) : sqrt(d)));
      roots.addAll([q / a, c / q]);
      roots.sort();
    }

    emit(Solved(state.fields, a, b, c, d, List.unmodifiable(roots)));
  }
}
