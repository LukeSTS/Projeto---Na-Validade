# Na Validade — protótipo em Flutter

App de controle de estoque e validade para pequenos comércios, com 3 telas e 2 APIs gratuitas.

## Como rodar (VS Code)

Pré-requisitos: Flutter instalado (`flutter doctor` sem erros) e a extensão **Flutter** no VS Code.

1. Descompacte a pasta `na_validade` e abra-a no VS Code.
2. No terminal, dentro da pasta, gere as pastas de plataforma (só na primeira vez):

   ```
   flutter create --project-name na_validade --platforms android,web .
   ```

   Esse comando não substitui os arquivos que já existem em `lib/`.

3. Baixe as dependências:

   ```
   flutter pub get
   ```

4. **Android:** abra `android/app/src/main/AndroidManifest.xml` e adicione esta linha logo acima de `<application`:

   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```

   Sem ela, as APIs funcionam no modo debug mas falham no APK de release.

5. Rode o app:

   ```
   flutter run -d chrome      # no navegador
   flutter run                # no celular ou emulador conectado
   ```

   Ou aperte F5 no VS Code e escolha o dispositivo na barra inferior.

## Telas e APIs

| Tela | Arquivo | API |
| --- | --- | --- |
| 1. Cadastro de produto | `lib/screens/produto_screen.dart` | Open Food Facts: `GET https://world.openfoodfacts.org/api/v2/product/{codigo}.json` |
| 2. Cadastro do comércio | `lib/screens/comercio_screen.dart` | BrasilAPI: `GET https://brasilapi.com.br/api/cnpj/v1/{cnpj}` |
| 3. Lista de validades | `lib/screens/validades_screen.dart` | Usa os dados salvos no aparelho |

As duas APIs são gratuitas e não pedem cadastro nem chave.

## Estrutura

```
lib/
├── main.dart                  App e menu inferior com as 3 abas
├── tema.dart                  Cores e tema
├── utils.dart                 Datas, CNPJ e contagem de dias
├── models/
│   ├── produto.dart
│   └── comercio.dart
├── services/
│   ├── apis.dart              Chamadas ao Open Food Facts e à BrasilAPI
│   └── armazenamento.dart     Salva/lê dados (shared_preferences)
├── screens/
│   ├── validades_screen.dart  Tela 3 (inicial)
│   ├── produto_screen.dart    Tela 1
│   └── comercio_screen.dart   Tela 2
└── widgets/comuns.dart        Cabeçalho, cartões, rótulos
test/utils_test.dart           Testes das funções de data e CNPJ (flutter test)
```

## Pacotes usados

- `http`: chamadas às APIs
- `shared_preferences`: salvar produtos e comércio no aparelho
- `flutter_localizations`: calendário e textos em português

## Observações

- A área da câmera é só visual. Para ler o código de barras de verdade, dá para adicionar o pacote `mobile_scanner` depois.
- Na lista, o botão "Carregar dados de exemplo" preenche produtos fictícios para a apresentação.
- O prazo de aviso (3, 7 ou 15 dias) escolhido em "Meu comércio" muda o destaque da lista.
- No navegador, algumas fotos do Open Food Facts podem não aparecer por bloqueio do próprio site; nesse caso o app mostra "Sem foto". No celular elas aparecem normalmente.
