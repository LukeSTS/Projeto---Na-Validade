// Tela 1 — Cadastro de produto
// Busca nome, marca e foto pelo código de barras no Open Food Facts.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/produto.dart';
import '../services/apis.dart';
import '../services/armazenamento.dart';
import '../tema.dart';
import '../utils.dart';
import '../widgets/comuns.dart';

class ProdutoScreen extends StatefulWidget {
  final VoidCallback onSalvo;
  const ProdutoScreen({super.key, required this.onSalvo});

  @override
  State<ProdutoScreen> createState() => _ProdutoScreenState();
}

class _ProdutoScreenState extends State<ProdutoScreen> {
  final _form = GlobalKey<FormState>();
  final _codigo = TextEditingController();
  final _nome = TextEditingController();
  final _validadeTexto = TextEditingController();
  final _quantidade = TextEditingController(text: '1');
  final _lote = TextEditingController();

  DateTime? _validade;
  ProdutoEncontrado? _encontrado;
  bool _buscando = false;
  bool _salvando = false;
  String? _mensagem;
  bool _mensagemErro = false;

  @override
  void dispose() {
    _codigo.dispose();
    _nome.dispose();
    _validadeTexto.dispose();
    _quantidade.dispose();
    _lote.dispose();
    super.dispose();
  }

  void _mostrar(String? texto, {bool erro = false}) {
    setState(() {
      _mensagem = texto;
      _mensagemErro = erro;
    });
  }

  Future<void> _buscar() async {
    final codigo = soNumeros(_codigo.text);
    if (codigo.length < 8) {
      _mostrar('Digite um código de barras com pelo menos 8 números.', erro: true);
      return;
    }

    setState(() => _buscando = true);
    _mostrar('Buscando no Open Food Facts...');

    try {
      final produto = await Apis.buscarProduto(codigo);
      if (!mounted) return;
      if (produto == null) {
        setState(() => _encontrado = null);
        _mostrar('Produto não encontrado. Digite o nome manualmente abaixo.', erro: true);
        return;
      }
      setState(() {
        _encontrado = produto;
        _nome.text = produto.nome;
      });
      _mostrar(null);
    } on ApiException catch (e) {
      if (mounted) _mostrar('${e.mensagem} Verifique a internet e tente de novo.', erro: true);
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  Future<void> _escolherData() async {
    final hoje = DateTime.now();
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _validade ?? hoje,
      firstDate: hoje.subtract(const Duration(days: 365)),
      lastDate: hoje.add(const Duration(days: 365 * 5)),
      helpText: 'Data de validade',
    );
    if (escolhida == null) return;
    setState(() {
      _validade = escolhida;
      _validadeTexto.text = formatarData(escolhida);
    });
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;

    setState(() => _salvando = true);
    final produto = Produto(
      id: DateTime.now().millisecondsSinceEpoch,
      codigo: _encontrado?.codigo ?? soNumeros(_codigo.text),
      nome: _nome.text.trim(),
      marca: _encontrado?.marca ?? '',
      foto: _encontrado?.foto ?? '',
      validade: _validade!,
      quantidade: int.parse(_quantidade.text),
      lote: _lote.text.trim(),
    );
    await Armazenamento.adicionarProduto(produto);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${produto.nome} salvo.')),
    );
    widget.onSalvo();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Cabecalho(titulo: 'Novo produto'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              const _AreaCamera(),
              const SizedBox(height: 14),
              CampoComRotulo(
                rotulo: 'Ou digite o código',
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _codigo,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(hintText: 'Ex.: 7891000100103'),
                        onSubmitted: (_) => _buscar(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    BotaoBuscar(carregando: _buscando, onPressed: _buscar),
                  ],
                ),
              ),
              if (_mensagem != null) Mensagem(_mensagem!, erro: _mensagemErro),
              if (_encontrado != null) ...[
                const SizedBox(height: 14),
                _CartaoProduto(produto: _encontrado!),
              ],
              const SizedBox(height: 14),
              Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CampoComRotulo(
                      rotulo: 'Nome do produto',
                      child: TextFormField(
                        controller: _nome,
                        decoration: const InputDecoration(
                          hintText: 'Preenchido pela busca ou digitado',
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Informe o nome do produto.' : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CampoComRotulo(
                            rotulo: 'Data de validade',
                            child: TextFormField(
                              controller: _validadeTexto,
                              readOnly: true,
                              onTap: _escolherData,
                              decoration: const InputDecoration(
                                hintText: 'dd/mm/aaaa',
                                suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                              ),
                              validator: (_) => _validade == null ? 'Escolha a data.' : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CampoComRotulo(
                            rotulo: 'Quantidade',
                            child: TextFormField(
                              controller: _quantidade,
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              validator: (v) {
                                final n = int.tryParse(v ?? '');
                                return (n == null || n < 1) ? 'Mínimo 1.' : null;
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    CampoComRotulo(
                      rotulo: 'Lote (opcional)',
                      child: TextFormField(
                        controller: _lote,
                        decoration: const InputDecoration(hintText: 'Ex.: L2611'),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _salvando ? null : _salvar,
                      style: FilledButton.styleFrom(
                        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Salvar produto'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Área da câmera (apenas visual no protótipo).
class _AreaCamera extends StatelessWidget {
  const _AreaCamera();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          color: Cores.texto,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 220,
              height: 84,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Container(width: 196, height: 2, color: const Color(0xFF3DD6B5)),
            ),
            const SizedBox(height: 10),
            const Text(
              'Aponte a câmera para o código de barras',
              style: TextStyle(fontSize: 13, color: Color(0xFFE6E9E7)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cartão com o produto encontrado no Open Food Facts.
class _CartaoProduto extends StatelessWidget {
  final ProdutoEncontrado produto;
  const _CartaoProduto({required this.produto});

  @override
  Widget build(BuildContext context) {
    final detalhe = [produto.marca, produto.embalagem].where((t) => t.isNotEmpty).join(' · ');

    Widget semFoto() => Container(
          color: const Color(0xFFE9ECEA),
          alignment: Alignment.center,
          child: const Text(
            'Sem foto',
            style: TextStyle(fontSize: 11, color: Cores.textoSuave),
          ),
        );

    return Cartao(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 64,
              height: 64,
              child: produto.foto.isEmpty
                  ? semFoto()
                  : Image.network(
                      produto.foto,
                      fit: BoxFit.contain,
                      semanticLabel: produto.nome,
                      errorBuilder: (_, __, ___) => semFoto(),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  produto.nome,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                if (detalhe.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    detalhe,
                    style: const TextStyle(fontSize: 13, color: Cores.textoSuave),
                  ),
                ],
                const SizedBox(height: 6),
                const Selo('Encontrado no Open Food Facts'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
