import 'package:flutter/material.dart';

import '../tema.dart';

/// "NA VALIDADE" + título da tela.
class Cabecalho extends StatelessWidget {
  final String titulo;
  const Cabecalho({super.key, required this.titulo});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'NA VALIDADE',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Cores.primaria,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 4),
          Semantics(
            header: true,
            child: Text(
              titulo,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Cores.texto,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rótulo pequeno acima de um campo.
class CampoComRotulo extends StatelessWidget {
  final String rotulo;
  final Widget child;
  const CampoComRotulo({super.key, required this.rotulo, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          rotulo,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Cores.textoSuave,
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

/// Etiqueta arredondada (ex.: "Dados da BrasilAPI").
class Selo extends StatelessWidget {
  final String texto;
  const Selo(this.texto, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Cores.primariaClara,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Cores.primaria,
        ),
      ),
    );
  }
}

/// Mensagem de status abaixo de um campo (erro ou informação).
class Mensagem extends StatelessWidget {
  final String texto;
  final bool erro;
  const Mensagem(this.texto, {super.key, this.erro = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Semantics(
        liveRegion: true,
        child: Text(
          texto,
          style: TextStyle(
            fontSize: 13,
            color: erro ? Cores.perigo : Cores.textoSuave,
          ),
        ),
      ),
    );
  }
}

/// Cartão branco com borda.
class Cartao extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const Cartao({super.key, required this.child, this.padding = const EdgeInsets.all(14)});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Cores.superficie,
        border: Border.all(color: Cores.borda),
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );
  }
}

/// Botão com indicador de carregamento.
class BotaoBuscar extends StatelessWidget {
  final bool carregando;
  final VoidCallback onPressed;
  const BotaoBuscar({super.key, required this.carregando, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: carregando ? null : onPressed,
      child: carregando
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
          : const Text('Buscar'),
    );
  }
}
