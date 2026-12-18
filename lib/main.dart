import 'package:material_ui/material_ui.dart';

void main() => runApp(const Gallery());

class Gallery extends StatelessWidget {
  const Gallery({super.key});

  static const names = [
    'Рассвет',
    'Бирюзовая бухта',
    'Сиреневые дали',
    'Лесная долина',
    'Закат',
    'Звёздная ночь',
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Пейзажи • ЛР 2',
      home: Scaffold(
        backgroundColor: const Color(0xfff6f5f0),
        appBar: AppBar(
          backgroundColor: const Color(0xff173530),
          foregroundColor: Colors.white,
          centerTitle: true,
          title: const FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('Томилов Никита Павлович'),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 24, 20, 4),
                      child: Text(
                        'ЛАБОРАТОРНАЯ  02    /    ВАРИАНТ  07',
                        style: TextStyle(
                          color: Color(0xff316658),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: Text(
                        'От рассвета до ночи',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff173530),
                        ),
                      ),
                    ),
                    // Каждый контейнер содержит одну картинку из папки assets.
                    for (int i = 0; i < names.length; i++)
                      Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 6,
                        ),
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Stack(
                            alignment: Alignment.bottomLeft,
                            children: [
                              Image.asset(
                                'assets/${i + 1}.png',
                                width: double.infinity,
                                height: 116,
                                fit: BoxFit.cover,
                                alignment: const Alignment(0.45, 0),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Text(
                                  '0${i + 1}   ${names[i]}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    shadows: [
                                      Shadow(
                                        blurRadius: 6,
                                        color: Colors.black,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
