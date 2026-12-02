// Tela 2 — Cadastro do comércio
// Busca razão social, nome fantasia, endereço e situação pelo CNPJ na BrasilAPI.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/comercio.dart';
import '../services/apis.dart';
import '../services/armazenamento.dart';
import '../tema.dart';
import '../utils.dart';
import '../widgets/comuns.dart';

class ComercioScreen extends StatefulWidget {
  final VoidCallback onSalvo;
  const ComercioScreen({super.key, required this.onSalvo});

  @override
  State<ComercioScreen> createState() => _ComercioScreenState();
}

class _ComercioScreenState extends State<ComercioScreen> {
  final _cnpj = TextEditingController();
  final _responsavel = TextEditingController();

  Comercio? _empresa;
  int _diasAviso = 7;
  bool _buscando = false;
  String? _mensagem;
  bool _mensagemErro = false;

  @override
  void initState() {
    super.initState();
    _carregarSalvo();
  }

  @override
  void dispose() {
    _cnpj.dispose();
    _responsavel.dispose();
    super.dispose();
  }

  Future<void> _carregarSalvo() async {
    final salvo = await Armazenamento.lerComercio();
    if (salvo == null || !mounted) return;
    setState(() {
      _empresa = salvo;
      _diasAviso = salvo.diasAviso;
      _cnpj.text = formatarCnpj(salvo.cnpj);
      _responsavel.text = salvo.responsavel;
    });
  }

  void _mostrar(String? texto, {bool erro = false}) {
    setState(() {
      _mensagem = texto;
      _mensagemErro = erro;
    });
  }

  Future<void> _buscar() async {
    final cnpj = soNumeros(_cnpj.text);
    if (cnpj.length != 14) {
      _mostrar('O CNPJ precisa ter 14 números.', erro: true);
      return;
    }

    setState(() => _buscando = true);
    _mostrar('Buscando na BrasilAPI...');

    try {
      final dados = await Apis.buscarCnpj(cnpj);
      if (!mounted) return;
      if (dados == null) {
        setState(() => _empresa = null);
        _mostrar('CNPJ não encontrado. Confira os números.', erro: true);
        return;
      }
      setState(() {
        _empresa = dados;
        _cnpj.text = formatarCnpj(cnpj);
      });
      _mostrar(null);
    } on ApiException catch (e) {
      if (mounted) _mostrar('${e.mensagem} Verifique a internet e tente de novo.', erro: true);
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  Future<void> _salvar() async {
    final empresa = _empresa;
    if (empresa == null) {
      _mostrar('Busque o CNPJ antes de salvar.', erro: true);
      return;
    }
    await Armazenamento.salvarComercio(
      empresa.copiaCom(responsavel: _responsavel.text.trim(), diasAviso: _diasAviso),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Comércio salvo.')),
    );
    widget.onSalvo();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Cabecalho(titulo: 'Meu comércio'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              CampoComRotulo(
                rotulo: 'CNPJ',
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _cnpj,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9./-]')),
                        ],
                        decoration: const InputDecoration(hintText: '00.000.000/0001-00'),
                        onSubmitted: (_) => _buscar(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    BotaoBuscar(carregando: _buscando, onPressed: _buscar),
                  ],
                ),
              ),
              if (_mensagem != null) Mensagem(_mensagem!, erro: _mensagemErro),
              if (_empresa != null) ...[
                const SizedBox(height: 14),
                _CartaoEmpresa(empresa: _empresa!),
              ],
              const SizedBox(height: 14),
              CampoComRotulo(
                rotulo: 'Responsável',
                child: TextField(
                  controller: _responsavel,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(hintText: 'Seu nome'),
                ),
              ),
              const SizedBox(height: 14),
              CampoComRotulo(
                rotulo: 'Avisar quando faltar',
                child: Row(
                  children: [
                    for (final dias in const [3, 7, 15]) ...[
                      if (dias != 3) const SizedBox(width: 8),
                      Expanded(
                        child: _OpcaoAviso(
                          dias: dias,
                          selecionada: _diasAviso == dias,
                          onTap: () => setState(() => _diasAviso = dias),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _salvar,
                style: FilledButton.styleFrom(
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Salvar comércio'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OpcaoAviso extends StatelessWidget {
  final int dias;
  final bool selecionada;
  final VoidCallback onTap;
  const _OpcaoAviso({required this.dias, required this.selecionada, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selecionada,
      inMutuallyExclusiveGroup: true,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          backgroundColor: selecionada ? Cores.primariaClara : Cores.superficie,
          foregroundColor: selecionada ? Cores.primaria : Cores.texto,
          side: BorderSide(
            color: selecionada ? Cores.primaria : Cores.borda,
            width: selecionada ? 2 : 1,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        child: Text('$dias dias'),
      ),
    );
  }
}

class _CartaoEmpresa extends StatelessWidget {
  final Comercio empresa;
  const _CartaoEmpresa({required this.empresa});

  @override
  Widget build(BuildContext context) {
    return Cartao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Selo('Dados da BrasilAPI'),
              const Spacer(),
              if (empresa.situacao.isNotEmpty)
                Text(
                  'Situação: ${empresa.situacao}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Cores.sucesso,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          _Dado(rotulo: 'Razão social', valor: empresa.razaoSocial, destaque: true),
          const SizedBox(height: 10),
          _Dado(
            rotulo: 'Nome fantasia',
            valor: empresa.nomeFantasia.isEmpty ? '(sem nome fantasia)' : empresa.nomeFantasia,
          ),
          const SizedBox(height: 10),
          _Dado(rotulo: 'Endereço', valor: empresa.endereco),
        ],
      ),
    );
  }
}

class _Dado extends StatelessWidget {
  final String rotulo;
  final String valor;
  final bool destaque;
  const _Dado({required this.rotulo, required this.valor, this.destaque = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(rotulo, style: const TextStyle(fontSize: 12, color: Cores.textoSuave)),
        const SizedBox(height: 2),
        Text(
          valor,
          style: TextStyle(
            fontSize: 15,
            fontWeight: destaque ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
