
import 'package:flutter/material.dart';

void main() {
  runApp(const RoyalFarmApp());
}

class RoyalFarmApp extends StatelessWidget {
  const RoyalFarmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Royal Farm',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF245C35),
        ),
      ),
      home: const PejyFandraisana(),
    );
  }
}

class PejyFandraisana extends StatelessWidget {
  const PejyFandraisana({super.key});

  @override
  Widget build(BuildContext context) {
    final menus = [
      ['Akoho fiompy', 'Akoho lahy sy vavy, sary, karazana ary taona', Icons.pets],
      ['Firaisana sy firazanana', 'Fanambadiana sy ray aman-dreny', Icons.family_restroom],
      ['Zanak’akoho', 'Isany, daty foy ary ray aman-dreny', Icons.egg],
      ['Atody sy fanatodizana', 'Isan’ny atody sy ny tantarany', Icons.egg_alt],
      ['Kalandrie', 'Daty lehibe sy asa atao amin’ny fiompiana', Icons.calendar_month],
      ['Vaksiny', 'Daty nanaovana vaksiny sy manaraka', Icons.vaccines],
      ['Aretina sy fitsaboana', 'Aretina, fanafody ary fatrany', Icons.medical_services],
      ['Odin-kankana', 'Firaketana sy fandaharam-potoana', Icons.health_and_safety],
      ['Akoho novidina', 'Daty, mpivarotra ary vidiny', Icons.shopping_cart],
      ['Akoho lafo', 'Daty, mpividy ary vidin’ny varotra', Icons.sell],
      ['Akoho narary', 'Firaketana sy fanaraha-maso', Icons.sick],
      ['Akoho maty', 'Daty sy antony nahafatesana', Icons.warning],
      ['Fitantanana ny fiompiana', 'Sakafo, fandaniana ary fanamarihana', Icons.book],
      ['Ady sy vokatra', 'Fandresena, faharesena ary tantara', Icons.emoji_events],
      ['Tatitra', 'Isan’ny akoho sy antontan’isa', Icons.bar_chart],
      ['Tahiry sy sauvegarde', 'Fitahirizana sy fiarovana ny angona', Icons.backup],
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF245C35),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'ROYAL FARM',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Tongasoa eto amin’ny Royal Farm',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Fitantanana sy firaketana ny fiompiana akoho.',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),
          for (final menu in menus)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: Icon(
                  menu[2] as IconData,
                  color: const Color(0xFF245C35),
                  size: 32,
                ),
                title: Text(
                  menu[0] as String,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(menu[1] as String),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PejyMenu(
                        lohateny: menu[0] as String,
                        fanazavana: menu[1] as String,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class PejyMenu extends StatelessWidget {
  final String lohateny;
  final String fanazavana;

  const PejyMenu({
    super.key,
    required this.lohateny,
    required this.fanazavana,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF245C35),
        foregroundColor: Colors.white,
        title: Text(lohateny),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.construction,
                size: 60,
                color: Color(0xFF245C35),
              ),
              const SizedBox(height: 20),
              Text(
                lohateny,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                fanazavana,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              const Text(
                'Eo am-panamboarana ny fitantanana ato amin’ity pejy ity.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
