import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/comercio_screen.dart';
import 'screens/produto_screen.dart';
import 'screens/validades_screen.dart';
import 'tema.dart';

void main() {
  runApp(const NaValidadeApp());
}

class NaValidadeApp extends StatelessWidget {
  const NaValidadeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Na Validade',
      debugShowCheckedModeBanner: false,
      theme: temaApp(),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const Inicio(),
    );
  }
}

/// Estrutura com o menu inferior. Cada aba é recriada ao ser aberta,
/// então a lista de validades sempre lê os dados mais recentes.
class Inicio extends StatefulWidget {
  const Inicio({super.key});

  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  int _aba = 0;

  void _irPara(int aba) => setState(() => _aba = aba);

  @override
  Widget build(BuildContext context) {
    final Widget tela = switch (_aba) {
      0 => ValidadesScreen(onNovoProduto: () => _irPara(1)),
      1 => ProdutoScreen(onSalvo: () => _irPara(0)),
      _ => ComercioScreen(onSalvo: () => _irPara(0)),
    };

    return Scaffold(
      body: SafeArea(child: tela),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _aba,
        onDestinationSelected: _irPara,
        backgroundColor: Colors.white,
        indicatorColor: Cores.primariaClara,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month, color: Cores.primaria),
            label: 'Validades',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner_outlined),
            selectedIcon: Icon(Icons.qr_code_scanner, color: Cores.primaria),
            label: 'Produto',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront, color: Cores.primaria),
            label: 'Comércio',
          ),
        ],
      ),
    );
  }
}
