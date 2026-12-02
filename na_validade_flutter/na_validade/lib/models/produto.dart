import '../utils.dart';

class Produto {
  final int id;
  final String codigo;
  final String nome;
  final String marca;
  final String foto;
  final DateTime validade;
  final int quantidade;
  final String lote;

  const Produto({
    required this.id,
    required this.codigo,
    required this.nome,
    required this.marca,
    required this.foto,
    required this.validade,
    required this.quantidade,
    required this.lote,
  });

  /// Dias que faltam para vencer. Negativo = vencido.
  int get diasParaVencer => diasAte(validade);

  Map<String, dynamic> toJson() => {
        'id': id,
        'codigo': codigo,
        'nome': nome,
        'marca': marca,
        'foto': foto,
        'validade': dataParaTexto(validade),
        'quantidade': quantidade,
        'lote': lote,
      };

  factory Produto.fromJson(Map<String, dynamic> json) => Produto(
        id: json['id'] as int,
        codigo: json['codigo'] as String? ?? '',
        nome: json['nome'] as String? ?? '',
        marca: json['marca'] as String? ?? '',
        foto: json['foto'] as String? ?? '',
        validade: DateTime.parse(json['validade'] as String),
        quantidade: json['quantidade'] as int? ?? 1,
        lote: json['lote'] as String? ?? '',
      );
}

/// Dados que vêm do Open Food Facts.
class ProdutoEncontrado {
  final String codigo;
  final String nome;
  final String marca;
  final String embalagem;
  final String foto;

  const ProdutoEncontrado({
    required this.codigo,
    required this.nome,
    required this.marca,
    required this.embalagem,
    required this.foto,
  });
}
