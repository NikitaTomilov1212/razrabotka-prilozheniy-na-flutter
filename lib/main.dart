import 'dart:math';

import 'package:material_ui/material_ui.dart';

const ink = Color(0xff172c46);
const teal = Color(0xff006d65);
const author = 'Томилов Никита Павлович';
void main() => runApp(const Lab());

class Lab extends StatelessWidget {
  const Lab({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Корни уравнения • ЛР 3',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: teal, primary: teal),
      scaffoldBackgroundColor: const Color(0xfff1f5f7),
    ),
    home: const Entry(),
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
                        'ЛР 03   /   ВАРИАНТ 07      •      $label',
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

double? parse(String s) =>
    double.tryParse(s.trim().replaceAll(',', '.').replaceAll('−', '-'));

class Entry extends StatefulWidget {
  const Entry({super.key});
  @override
  State<Entry> createState() => _EntryState();
}

class _EntryState extends State<Entry> {
  final form = GlobalKey<FormState>();
  final values = [0.0, 0.0, 0.0];
  bool consent = false, submitted = false;
  void submit() {
    setState(() => submitted = true);
    if (!form.currentState!.validate() || !consent) return;
    form.currentState!.save();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Result(values[0], values[1], values[2]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Form(
    key: form,
    autovalidateMode: submitted
        ? AutovalidateMode.onUserInteraction
        : AutovalidateMode.disabled,
    child: PageFrame('ВВОД', 'Квадратное уравнение', 'ax² + bx + c = 0', [
      const Text(
        'Коэффициенты',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: ink),
      ),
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
              labelText: 'Коэффициент ${"abc"[i]}',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            validator: (s) {
              final x = parse(s ?? '');
              if (x == null || !x.isFinite) return 'Введите число';
              if (i == 0 && x == 0) return 'a не может быть нулём';
              if (x.abs() > 1e100 || (x != 0 && x.abs() < 1e-100)) {
                return 'Модуль числа вне диапазона 10⁻¹⁰⁰…10¹⁰⁰';
              }
              return null;
            },
            onSaved: (s) => values[i] = parse(s!)!,
          ),
        ),
      Material(
        color: Colors.white,
        child: CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('Согласен на обработку данных'),
          value: consent,
          onChanged: (v) => setState(() => consent = v!),
        ),
      ),
      if (submitted && !consent)
        const Text('Подтвердите согласие', style: TextStyle(color: Colors.red)),
      const SizedBox(height: 10),
      FilledButton(
        onPressed: submit,
        child: const Padding(
          padding: EdgeInsets.all(14),
          child: Text('Рассчитать'),
        ),
      ),
    ]),
  );
}

String fmt(double n) {
  if (n == 0) return '0';
  final parts = n.toStringAsPrecision(12).split('e');
  if (parts.first.contains('.')) {
    parts[0] = parts.first.replaceFirst(RegExp(r'\.?0+$'), '');
  }
  return parts.join('e');
}

String term(double n, String unit) => n == 0
    ? ''
    : ' ${n < 0 ? "−" : "+"} ${n.abs() == 1 && unit.isNotEmpty ? "" : fmt(n.abs())}$unit';

class Result extends StatelessWidget {
  final double a, b, c;
  const Result(this.a, this.b, this.c, {super.key});
  @override
  Widget build(BuildContext context) {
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
          onPressed: () => Navigator.pop(context),
          child: const Padding(
            padding: EdgeInsets.all(14),
            child: Text('Изменить коэффициенты'),
          ),
        ),
      ],
    );
  }
}
