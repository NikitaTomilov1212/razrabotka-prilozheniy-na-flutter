part of 'main_screen_cubit.dart';

sealed class CalculatorState {
  final List<String> fields;
  final bool consent, checked;
  const CalculatorState(this.fields, this.consent, {this.checked = false});
}

class Editing extends CalculatorState {
  const Editing(super.fields, super.consent, {super.checked});
}

class Invalid extends CalculatorState {
  const Invalid(super.fields, super.consent) : super(checked: true);
}

class Solved extends CalculatorState {
  final double a, b, c, d;
  final List<double> roots;
  const Solved(List<String> fields, this.a, this.b, this.c, this.d, this.roots)
    : super(fields, true);
}
