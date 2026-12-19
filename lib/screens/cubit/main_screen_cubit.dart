import 'dart:math';

import '../../data/lab_storage.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
part 'main_screen_state.dart';

class CalculatorCubit extends Cubit<CalculatorState> {
  final LabStorage store;
  CalculatorCubit(this.store) : super(const Loading());
  Future<void> restore() async {
    try {
      final v = await store.draft();
      if (!isClosed) emit(Editing(v.take(3).toList(), v.last == '1'));
    } catch (_) {
      if (!isClosed) emit(const LoadError());
    }
  }

  Future<void> pending = Future.value();
  void persist() {
    final s = state;
    pending = pending
        .then((_) => store.saveDraft(s.fields, s.consent))
        .catchError((Object e) {
          if (!isClosed && identical(state, s)) {
            emit(WriteError(s.fields, s.consent));
          }
        });
  }

  void change(int i, String v) {
    final fields = List<String>.of(state.fields);
    fields[i] = v;
    emit(
      Editing(List.unmodifiable(fields), state.consent, checked: state.checked),
    );
    persist();
  }

  void agree(bool v) {
    emit(Editing(state.fields, v, checked: state.checked));
    persist();
  }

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

  Future<void> calculate() async {
    if (state is Saving || state is Solved) return;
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

    final fields = state.fields;
    emit(Saving(fields, true));
    try {
      await pending;
      await store.saveDraft(fields, true);
      await store.add(fields, d, roots);
      if (!isClosed) emit(Solved(fields, a, b, c, d, List.unmodifiable(roots)));
    } catch (_) {
      if (!isClosed) emit(WriteError(fields, true));
    }
  }
}
