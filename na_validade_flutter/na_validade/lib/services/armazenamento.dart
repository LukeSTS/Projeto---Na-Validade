import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/comercio.dart';
import '../models/produto.dart';

/// Salva e lê os dados no próprio aparelho (shared_preferences).
class Armazenamento {
  static const _chaveProdutos = 'naValidade.produtos';
  static const _chaveComercio = 'naValidade.comercio';

  static Future<List<Produto>> lerProdutos() async {
    final prefs = await SharedPreferences.getInstance();
    final texto = prefs.getString(_chaveProdutos);
    if (texto == null) return [];
    try {
      final lista = jsonDecode(texto) as List<dynamic>;
      return lista
          .map((item) => Produto.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> salvarProdutos(List<Produto> produtos) async {
    final prefs = await SharedPreferences.getInstance();
    final texto = jsonEncode(produtos.map((p) => p.toJson()).toList());
    await prefs.setString(_chaveProdutos, texto);
  }

  static Future<void> adicionarProduto(Produto produto) async {
    final produtos = await lerProdutos();
    produtos.add(produto);
    await salvarProdutos(produtos);
  }

  static Future<Comercio?> lerComercio() async {
    final prefs = await SharedPreferences.getInstance();
    final texto = prefs.getString(_chaveComercio);
    if (texto == null) return null;
    try {
      return Comercio.fromJson(jsonDecode(texto) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<void> salvarComercio(Comercio comercio) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_chaveComercio, jsonEncode(comercio.toJson()));
  }
}
