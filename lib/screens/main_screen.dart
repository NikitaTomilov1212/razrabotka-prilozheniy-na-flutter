import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'cubit/main_screen_cubit.dart';
import 'history_screen_provider.dart';
import 'number_format.dart';

const ink = Color(0xff172c46);
const teal = Color(0xff006d65);
const author = 'Томилов Никита Павлович';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<CalculatorCubit, CalculatorState>(
        builder: (context, state) {
          final cubit = context.read<CalculatorCubit>();
          if (state is LoadError) {
            return Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: cubit.restore,
                  child: const Text('Ошибка чтения формы. Повторить'),
                ),
              ),
            );
          }
          if (state is Loading || state is Saving) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return PopScope(
            canPop: state is! Solved,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop && state is Solved) cubit.edit();
            },
            child: state is Solved ? Result(state) : Entry(state),
          );
        },
      );
}

class PageFrame extends StatelessWidget {
  final String label, title, formula;
  final List<Widget> children;
  const PageFrame(
    this.label,
    this.title,
    this.formula,
    this.children, {
    super.key,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: IconButton(
        tooltip: 'История расчётов',
        icon: const Icon(Icons.history),
        onPressed: () {
          final store = context.read<CalculatorCubit>().store;
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => HistoryScreenProvider(store: store),
            ),
          );
        },
      ),
      backgroundColor: ink,
      foregroundColor: Colors.white,
      centerTitle: true,
      title: const FittedBox(child: Text(author)),
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 510),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: [ink, Color(0xff14595e)],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ЛР 05   /   ВАРИАНТ 07      •      $label',
                        style: const TextStyle(
                          color: Color(0xff8fe4cc),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SelectableText(
                        formula,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class Entry extends StatelessWidget {
  final CalculatorState state;
  const Entry(this.state, {super.key});
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CalculatorCubit>();
    final consent = state.consent, submitted = state.checked;
    return PageFrame('ВВОД', 'Квадратное уравнение', 'ax² + bx + c = 0', [
      const Text(
        'Коэффициенты',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: ink),
      ),
      if (state is WriteError)
        const Text('Не удалось сохранить данные. Повторите попытку.'),
      const Text('Для дробей подойдёт точка или запятая.'),
      for (int i = 0; i < 3; i++)
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: TextFormField(
            keyboardType: const TextInputType.numberWithOptions(
              signed: true,
              decimal: true,
            ),
            textInputAction: i < 2
                ? TextInputAction.next
                : TextInputAction.done,
            decoration: InputDecoration(
              errorText: submitted ? cubit.error(i) : null,
              labelText: 'Коэффициент ${"abc"[i]}',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            initialValue: state.fields[i],
            onChanged: (v) => cubit.change(i, v),
          ),
        ),
      Material(
        color: Colors.white,
        child: CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('Согласен на обработку данных'),
          value: consent,
          onChanged: (v) => cubit.agree(v!),
        ),
      ),
      if (submitted && !consent)
        const Text('Подтвердите согласие', style: TextStyle(color: Colors.red)),
      const SizedBox(height: 10),
      FilledButton(
        onPressed: cubit.calculate,
        child: const Padding(
          padding: EdgeInsets.all(14),
          child: Text('Рассчитать'),
        ),
      ),
    ]);
  }
}

String term(double n, String unit) => n == 0
    ? ''
    : ' ${n < 0 ? "−" : "+"} ${n.abs() == 1 && unit.isNotEmpty ? "" : fmt(n.abs())}$unit';

class Result extends StatelessWidget {
  final Solved state;
  const Result(this.state, {super.key});
  @override
  Widget build(BuildContext context) {
    final Solved(:a, :b, :c, :d, :roots) = state;
    final lead = a == 1
        ? ''
        : a == -1
        ? '−'
        : fmt(a);
    return PageFrame(
      'РЕШЕНИЕ',
      'Результат',
      '${lead}x²${term(b, "x")}${term(c, "")} = 0',
      [
        const Text(
          'Дискриминант',
          style: TextStyle(
            color: ink,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        const SizedBox(height: 8),
        const Text('D = b² − 4ac'),
        SelectableText(
          'D = ${fmt(d)}',
          style: const TextStyle(fontSize: 23, color: teal),
        ),
        const Divider(height: 32),
        Text(
          d < 0
              ? 'Действительных корней нет'
              : d == 0
              ? 'Один двойной корень'
              : 'Два действительных корня',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: ink,
          ),
        ),
        if (d >= 0) Text(d == 0 ? 'x = −b / (2a)' : 'x₁,₂ = (−b ± √D) / (2a)'),
        for (int i = 0; i < roots.length; i++)
          SelectableText(
            '${roots.length == 1
                ? "x"
                : i == 0
                ? "x₁"
                : "x₂"} = ${fmt(roots[i])}',
            style: const TextStyle(
              color: teal,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: context.read<CalculatorCubit>().edit,
          child: const Padding(
            padding: EdgeInsets.all(14),
            child: Text('Изменить коэффициенты'),
          ),
        ),
      ],
    );
  }
}
