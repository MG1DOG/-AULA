import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'tela_principal.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://eokcldicbenchsvhtldq.supabase.co',
    publishableKey: 'sb_publishable_LQXczKtuZBuEdpoReoVBOQ_CN2V85_1',
  );
  runApp(const Aplicativo());
}

class Aplicativo extends StatelessWidget {
  const Aplicativo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "API Nomes IBGE",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.green),
      home: const TelaPrincipal(),
    );
  }
}
