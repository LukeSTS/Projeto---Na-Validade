// Tela 3 — Lista de validades
// Lê os produtos salvos, ordena pela data de validade e destaca o que vence
// dentro do prazo de aviso definido no cadastro do comércio.

import 'package:flutter/material.dart';

import '../models/produto.dart';
import '../services/armazenamento.dart';
import '../tema.dart';
import '../utils.dart';
import '../widgets/comuns.dart';

enum Situacao { vencido, proximo, emDia }

enum Filtro { todos, proximo, vencido }

class ValidadesScreen extends StatefulWidget {
  final VoidCallback onNovoProduto;
  const ValidadesScreen({super.key, required this.onNovoProduto});

  @override
  State<ValidadesScreen> createState() => _ValidadesScreenState();
}

class _ValidadesScreenState extends State<ValidadesScreen> {
  List<Produto> _produtos = [];
  int _aviso = 7;
  Filtro _filtro = Filtro.todos;
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final produtos = await Armazenamento.lerProdutos();
    final comercio = await Armazenamento.lerComercio();
    produtos.sort((a, b) => a.diasParaVencer.compareTo(b.diasParaVencer));
    if (!mounted) return;
    setState(() {
      _produtos = produtos;
      _aviso = comercio?.diasAviso ?? 7;
      _carregando = false;
    });
  }

  Situacao _situacao(int dias) {
    if (dias < 0) return Situacao.vencido;
    if (dias <= _aviso) return Situacao.proximo;
    return Situacao.emDia;
  }

  String _textoPrazo(int dias) {
    if (dias < 0) return 'Vencido há ${-dias} ${dias == -1 ? 'dia' : 'dias'}';
    if (dias == 0) return 'Vence hoje';
    if (dias <= _aviso) return 'Vence em $dias ${dias == 1 ? 'dia' : 'dias'}';
    return 'Em $dias dias';
  }

  Future<void> _remover(Produto produto) async {
    final restantes = _produtos.where((p) => p.id != produto.id).toList();
    await Armazenamento.salvarProdutos(restantes);
    if (!mounted) return;
    setState(() => _produtos = restantes);
  }

  /// Produtos fictícios para apresentar o protótipo (datas relativas a hoje).
  Future<void> _carregarExemplos() async {
    final hoje = DateTime.now();
    final base = hoje.millisecondsSinceEpoch;
    const exemplos = [
      ('Presunto fatiado 200g', 5, -2),
      ('Iogurte natural 170g', 12, -1),
      ('Leite integral 1L', 18, 2),
      ('Pão de forma 500g', 8, 3),
      ('Queijo muçarela 500g', 4, 6),
      ('Biscoito de maizena 400g', 24, 14),
      ('Café torrado 500g', 30, 79),
    ];
    final produtos = [
      for (var i = 0; i < exemplos.length; i++)
        Produto(
          id: base + i,
          codigo: '',
          nome: exemplos[i].$1,
          marca: '',
          foto: '',
          validade: DateTime(hoje.year, hoje.month, hoje.day + exemplos[i].$3),
          quantidade: exemplos[i].$2,
          lote: '',
        ),
    ];
    await Armazenamento.salvarProdutos(produtos);
    await _carregar();
  }

  @override
  Widget build(BuildContext context) {
    final vencidos = _produtos.where((p) => _situacao(p.diasParaVencer) == Situacao.vencido).length;
    final proximos = _produtos.where((p) => _situacao(p.diasParaVencer) == Situacao.proximo).length;
    final emDia = _produtos.length - vencidos - proximos;

    final visiveis = _produtos.where((p) {
      final s = _situacao(p.diasParaVencer);
      return switch (_filtro) {
        Filtro.todos => true,
        Filtro.proximo => s == Situacao.proximo,
        Filtro.vencido => s == Situacao.vencido,
      };
    }).toList();

    return Scaffold(
      backgroundColor: Cores.fundo,
      floatingActionButton: FloatingActionButton(
        onPressed: widget.onNovoProduto,
        tooltip: 'Cadastrar produto',
        backgroundColor: Cores.primaria,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add, size: 28),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Cabecalho(titulo: 'Validades'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: _CaixaResumo(
                    numero: vencidos,
                    rotulo: 'Vencidos',
                    fundo: Cores.perigoClara,
                    corNumero: Cores.perigo,
                    corRotulo: const Color(0xFF7A1F16),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CaixaResumo(
                    numero: proximos,
                    rotulo: 'Até $_aviso dias',
                    fundo: Cores.alertaClara,
                    corNumero: Cores.alerta,
                    corRotulo: const Color(0xFF7A3606),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CaixaResumo(
                    numero: emDia,
                    rotulo: 'Em dia',
                    fundo: Cores.primariaClara,
                    corNumero: Cores.primaria,
                    corRotulo: Cores.primariaEscura,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chipFiltro(Filtro.todos, 'Todos'),
                _chipFiltro(Filtro.proximo, 'Até $_aviso dias'),
                _chipFiltro(Filtro.vencido, 'Vencidos'),
              ],
            ),
          ),
          Expanded(child: _corpo(visiveis)),
        ],
      ),
    );
  }

  Widget _chipFiltro(Filtro filtro, String rotulo) {
    final selecionado = _filtro == filtro;
    return ChoiceChip(
      label: Text(rotulo),
      selected: selecionado,
      showCheckmark: false,
      onSelected: (_) => setState(() => _filtro = filtro),
      backgroundColor: Cores.superficie,
      selectedColor: Cores.texto,
      labelStyle: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: selecionado ? Colors.white : Cores.texto,
      ),
      side: BorderSide(color: selecionado ? Cores.texto : Cores.borda),
      shape: const StadiumBorder(),
    );
  }

  Widget _corpo(List<Produto> visiveis) {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_produtos.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Nenhum produto cadastrado ainda.',
                style: TextStyle(fontSize: 14, color: Cores.textoSuave),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: widget.onNovoProduto,
                child: const Text('Cadastrar o primeiro produto'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: _carregarExemplos,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  foregroundColor: Cores.texto,
                  side: const BorderSide(color: Cores.borda),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Carregar dados de exemplo'),
              ),
            ],
          ),
        ),
      );
    }

    if (visiveis.isEmpty) {
      return const Center(
        child: Text(
          'Nenhum produto neste filtro.',
          style: TextStyle(fontSize: 14, color: Cores.textoSuave),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
      itemCount: visiveis.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final p = visiveis[i];
        final dias = p.diasParaVencer;
        return _ItemProduto(
          produto: p,
          situacao: _situacao(dias),
          textoPrazo: _textoPrazo(dias),
          onRemover: () => _remover(p),
        );
      },
    );
  }
}

class _CaixaResumo extends StatelessWidget {
  final int numero;
  final String rotulo;
  final Color fundo;
  final Color corNumero;
  final Color corRotulo;

  const _CaixaResumo({
    required this.numero,
    required this.rotulo,
    required this.fundo,
    required this.corNumero,
    required this.corRotulo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$numero',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: corNumero),
          ),
          const SizedBox(height: 2),
          Text(rotulo, style: TextStyle(fontSize: 12, color: corRotulo)),
        ],
      ),
    );
  }
}

class _ItemProduto extends StatelessWidget {
  final Produto produto;
  final Situacao situacao;
  final String textoPrazo;
  final VoidCallback onRemover;

  const _ItemProduto({
    required this.produto,
    required this.situacao,
    required this.textoPrazo,
    required this.onRemover,
  });

  @override
  Widget build(BuildContext context) {
    final (fundo, borda, pilulaFundo, pilulaTexto) = switch (situacao) {
      Situacao.vencido => (
          const Color(0xFFFFF7F6),
          const Color(0xFFF4C7C2),
          Cores.perigo,
          Colors.white,
        ),
      Situacao.proximo => (
          const Color(0xFFFFFAF3),
          const Color(0xFFF3D3AE),
          Cores.alertaClara,
          Cores.alerta,
        ),
      Situacao.emDia => (
          Cores.superficie,
          Cores.borda,
          Cores.primariaClara,
          Cores.primaria,
        ),
    };

    final detalhe = '${produto.quantidade} un · vence ${formatarData(produto.validade)}'
        '${produto.lote.isNotEmpty ? ' · lote ${produto.lote}' : ''}';

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
      decoration: BoxDecoration(
        color: fundo,
        border: Border.all(color: borda),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  produto.nome,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(detalhe, style: const TextStyle(fontSize: 13, color: Cores.textoSuave)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: pilulaFundo,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              textoPrazo,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: pilulaTexto),
            ),
          ),
          IconButton(
            onPressed: onRemover,
            tooltip: 'Remover ${produto.nome}',
            icon: const Icon(Icons.close, size: 18),
            color: Cores.textoSuave,
          ),
        ],
      ),
    );
  }
}
