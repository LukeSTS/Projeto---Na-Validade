class Comercio {
  final String cnpj;
  final String razaoSocial;
  final String nomeFantasia;
  final String situacao;
  final String endereco;
  final String responsavel;

  /// Quantos dias antes do vencimento o app avisa (3, 7 ou 15).
  final int diasAviso;

  const Comercio({
    required this.cnpj,
    required this.razaoSocial,
    required this.nomeFantasia,
    required this.situacao,
    required this.endereco,
    this.responsavel = '',
    this.diasAviso = 7,
  });

  Comercio copiaCom({String? responsavel, int? diasAviso}) => Comercio(
        cnpj: cnpj,
        razaoSocial: razaoSocial,
        nomeFantasia: nomeFantasia,
        situacao: situacao,
        endereco: endereco,
        responsavel: responsavel ?? this.responsavel,
        diasAviso: diasAviso ?? this.diasAviso,
      );

  Map<String, dynamic> toJson() => {
        'cnpj': cnpj,
        'razaoSocial': razaoSocial,
        'nomeFantasia': nomeFantasia,
        'situacao': situacao,
        'endereco': endereco,
        'responsavel': responsavel,
        'diasAviso': diasAviso,
      };

  factory Comercio.fromJson(Map<String, dynamic> json) => Comercio(
        cnpj: json['cnpj'] as String? ?? '',
        razaoSocial: json['razaoSocial'] as String? ?? '',
        nomeFantasia: json['nomeFantasia'] as String? ?? '',
        situacao: json['situacao'] as String? ?? '',
        endereco: json['endereco'] as String? ?? '',
        responsavel: json['responsavel'] as String? ?? '',
        diasAviso: json['diasAviso'] as int? ?? 7,
      );
}
