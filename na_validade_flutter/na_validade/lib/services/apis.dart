import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../models/comercio.dart';
import '../models/produto.dart';

/// Erro de rede ou de servidor ao consultar uma API.
class ApiException implements Exception {
  final String mensagem;
  const ApiException(this.mensagem);

  @override
  String toString() => mensagem;
}

class Apis {
  static const _tempoLimite = Duration(seconds: 15);

  /// Open Food Facts (gratuita, sem cadastro)
  /// GET https://world.openfoodfacts.org/api/v2/product/{codigo}.json
  /// Retorna null se o produto não estiver na base.
  static Future<ProdutoEncontrado?> buscarProduto(String codigo) async {
    final uri = Uri.https(
      'world.openfoodfacts.org',
      '/api/v2/product/$codigo.json',
      {'fields': 'product_name,product_name_pt,brands,quantity,image_front_small_url'},
    );

    // O Open Food Facts pede um User-Agent identificando o app.
    // No navegador (Flutter Web) esse cabeçalho não pode ser alterado.
    final cabecalhos = kIsWeb
        ? <String, String>{}
        : {'User-Agent': 'NaValidade/1.0 (trabalho academico)'};

    final http.Response resposta;
    try {
      resposta = await http.get(uri, headers: cabecalhos).timeout(_tempoLimite);
    } catch (_) {
      throw const ApiException('Sem conexão com o Open Food Facts.');
    }

    if (resposta.statusCode == 404) return null;
    if (resposta.statusCode != 200) {
      throw ApiException('Open Food Facts respondeu ${resposta.statusCode}.');
    }

    final dados = jsonDecode(utf8.decode(resposta.bodyBytes)) as Map<String, dynamic>;
    final produto = dados['product'] as Map<String, dynamic>?;
    if (dados['status'] != 1 || produto == null) return null;

    String texto(String chave) => (produto[chave]?.toString() ?? '').trim();
    final nome = texto('product_name_pt').isNotEmpty
        ? texto('product_name_pt')
        : texto('product_name');

    return ProdutoEncontrado(
      codigo: codigo,
      nome: nome.isNotEmpty ? nome : 'Produto sem nome cadastrado',
      marca: texto('brands'),
      embalagem: texto('quantity'),
      foto: texto('image_front_small_url'),
    );
  }

  /// BrasilAPI (gratuita, sem cadastro)
  /// GET https://brasilapi.com.br/api/cnpj/v1/{cnpj}
  /// Retorna null se o CNPJ não existir.
  static Future<Comercio?> buscarCnpj(String cnpj) async {
    final uri = Uri.https('brasilapi.com.br', '/api/cnpj/v1/$cnpj');

    final http.Response resposta;
    try {
      resposta = await http.get(uri).timeout(_tempoLimite);
    } catch (_) {
      throw const ApiException('Sem conexão com a BrasilAPI.');
    }

    if (resposta.statusCode == 404 || resposta.statusCode == 400) return null;
    if (resposta.statusCode != 200) {
      throw ApiException('BrasilAPI respondeu ${resposta.statusCode}.');
    }

    final d = jsonDecode(utf8.decode(resposta.bodyBytes)) as Map<String, dynamic>;
    String texto(String chave) => (d[chave]?.toString() ?? '').trim();

    final rua = [texto('descricao_tipo_de_logradouro'), texto('logradouro')]
        .where((p) => p.isNotEmpty)
        .join(' ');
    final ruaNumero = [rua, texto('numero')].where((p) => p.isNotEmpty).join(', ');
    final endereco =
        '$ruaNumero — ${texto('bairro')}, ${texto('municipio')}/${texto('uf')}';

    return Comercio(
      cnpj: cnpj,
      razaoSocial: texto('razao_social'),
      nomeFantasia: texto('nome_fantasia'),
      situacao: texto('descricao_situacao_cadastral'),
      endereco: endereco,
    );
  }
}
