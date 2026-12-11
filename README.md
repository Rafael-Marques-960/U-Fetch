# U-Fetch

Aplicação móvel de consulta de notícias desenvolvida em **Flutter** e **Dart** no âmbito da unidade curricular de **Arquiteturas Móveis** (ISEC — Politécnico de Coimbra, 2026/2027).

O U-Fetch usa a API REST da **GNews** para apresentar notícias em destaque e recentes. Permite consultar notícias por categoria, pesquisar por palavras-chave, filtrar por idioma e abrir o artigo original.

---

## Funcionalidades principais

- **Início** com destaque, notícias recentes e atalhos para Categorias e Favoritos.
- **Pesquisa e filtros** com atualização manual, indicação de resultados vazios e opção de tentar novamente em caso de erro.
- **Detalhe da notícia** com imagem, resumo, texto disponível, fonte, autor e data de publicação. Quando o texto está incompleto, a aplicação avisa o leitor e disponibiliza a ligação para o original, se existir.
- **Navegação adaptativa** com barra inferior na vertical e barra lateral na horizontal. Na lista de notícias, a pesquisa e os filtros deslocam-se com os resultados quando a altura disponível é reduzida.
- **Interface em português e inglês** com seleção inicial pelo idioma do dispositivo e preferência guardada localmente.

Os ecrãs de Categorias e Favoritos e a integração com o Supabase estão em desenvolvimento. Já é possível escolher uma categoria diretamente na lista de notícias.

---

## Arquitetura e tecnologias

- A interface usa Flutter, Dart e Material 3 (`material_ui`). O `OrientationBuilder` adapta a navegação ao espaço disponível.
- O `Navigator` usa as rotas nomeadas em `AppRoutes`. O `AppController` gere o idioma e guarda a preferência com `SharedPreferences`.
- O `NewsApiService` usa `http` para consultar a GNews v4, converte as respostas em objetos `Article` e mantém os resultados em memória durante cinco minutos. A atualização manual ignora a cache.
- O `url_launcher` abre o artigo original numa aplicação externa.

```text
u_fetch/lib/
├── main.dart            # Arranque, MaterialApp e configuração de tema/idioma
├── app_routes.dart      # Rotas nomeadas (Navigator)
├── controllers/         # AppController (estado partilhado e idioma)
├── idiomas/             # AppStrings (suporte PT/EN)
├── models/              # Article (dados da notícia e conversão JSON)
├── services/            # NewsApiService (GNews, cache e tratamento de erros)
├── theme/               # AppTheme (cores e estilos do Figma)
├── screens/             # Home, NewsList, ArticleDetail, Categories, Favorites, Settings
└── widgets/             # AppShell (NavigationBar/NavigationRail) e cartões reutilizáveis
```

---

## Como executar

É necessário ter o **Flutter SDK** no `PATH` com uma versão de Dart compatível com `^3.14.0`, o **Android SDK**, um emulador ou dispositivo Android e uma chave da [GNews](https://gnews.io/).

### 1. Preparar o projeto

Se recebeste o projeto num ZIP, extrai-o, abre a pasta que contém o `pubspec.yaml` e executa apenas `flutter pub get`. Para obter o projeto a partir do GitHub, usa os três comandos seguintes.

```bash
git clone https://github.com/Rafael-Marques-960/U-Fetch.git
cd U-Fetch/u_fetch
flutter pub get
```

### 2. Configurar a GNews

Executa os restantes comandos dentro de `u_fetch/`. Se ainda não tens um ficheiro `.env`, cria uma cópia de [`.env.example`](u_fetch/.env.example).

```bash
cp -n .env.example .env
```

Abre o ficheiro `.env` e substitui `your_gnews_api_key_here` pelo valor da tua chave em `GNEWS_API_KEY`. Podes manter os valores de exemplo do Supabase nesta versão.

O Git ignora o ficheiro `.env`. Mantém a chave pessoal fora do código, do `.env.example` e do ZIP de entrega.

### 3. Executar em Android

```bash
flutter devices
flutter run --dart-define-from-file=.env
```

O Flutter lê a chave durante a compilação. Se aparecer **Chave da API em falta**, confirma o valor de `GNEWS_API_KEY`, termina a execução e volta a executar o comando completo. Com `flutter run` sem a opção `--dart-define-from-file`, a aplicação não recebe a chave do ficheiro.

### Gerar o APK de release

```bash
flutter build apk --release --dart-define-from-file=.env
```

O APK fica em `build/app/outputs/flutter-apk/app-release.apk`. O manifesto principal declara a permissão `android.permission.INTERNET`. Uma chave incluída na compilação pode ser extraída do APK, por isso evita publicar um APK com a tua chave pessoal.

### Análise estática e testes

Os testes usam respostas HTTP simuladas e podem ser executados sem uma chave válida.

```bash
flutter analyze
flutter test
```

---

## Autores

- **Rafael Tavares Marques** (`2024143044`)
- **Diogo Filipe da Silva Pinto** (`2024152576`)
