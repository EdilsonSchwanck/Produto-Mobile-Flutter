# Produtos

Aplicativo Flutter para gestão de produtos, integrado à Produto API com autenticação JWT.

## Executar

Com a API em `http://localhost:5294`:

```
flutter pub get
flutter run
```

No emulador Android o app usa `http://10.0.2.2:5294`. Para outro endereço, como em um celular físico:

```
flutter run --dart-define=API_URL=http://IP_DO_COMPUTADOR:5294
```

HTTP sem TLS só é permitido em debug e profile. O build de release para Android exige uma API em HTTPS.

## Arquitetura

MVVM, com os BLoCs no papel de ViewModel:

- `lib/core`: rede, sessão, armazenamento seguro, formatação e tema
- `lib/data`: modelos e repositórios (Model)
- `lib/viewmodels`: BLoCs, eventos e estados (ViewModel)
- `lib/views`: telas e widgets (View)

As camadas dependem de interfaces (`ApiClient`, `TokenStorage`, `SessaoService`, `AuthRepository`, `ProdutoRepository`), e as implementações são montadas em `lib/main.dart`.

O token fica no `flutter_secure_storage` (Keystore no Android, Keychain no iOS). Uma resposta 401 apaga o token e volta ao login.

## Testes

```
flutter test
```
## Atualizar Produto

para atualizar um produto e só clicar em cima do card da tabela, aonde retorna o produto.