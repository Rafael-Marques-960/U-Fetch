# U-Fetch

Aplicação móvel de consulta de notícias desenvolvida em **Flutter** e **Dart** no âmbito da unidade curricular de **Arquiteturas Móveis** (ISEC — Politécnico de Coimbra, 2026/2027).

O U-Fetch usa a API REST da **GNews** para apresentar notícias em destaque e recentes. Permite consultar notícias por categoria, pesquisar por palavras-chave, filtrar por idioma e abrir o artigo original.

> **Nota final:** 20/20 valores.
---

## Funcionalidades principais

- **Início** com destaque, notícias recentes e atalhos para Categorias e Favoritos.
- **Pesquisa e filtros** com atualização manual, indicação de resultados vazios e opção de tentar novamente em caso de erro.
- **Detalhe da notícia** com imagem, resumo, texto disponível, fonte, autor e data de publicação. Quando o texto está incompleto, a aplicação avisa o leitor e disponibiliza a ligação para o original, se existir.
- **Navegação adaptativa** com barra inferior na vertical e barra lateral na horizontal. Em ecrãs horizontais largos, a lista e o detalhe aparecem lado a lado. Com o teclado aberto em horizontal, o campo de pesquisa mantém-se disponível.
- **Categorias e favoritos** com dados no Supabase e cópia local dos favoritos para consulta offline após uma sincronização.
- **Interface em português e inglês** com seleção inicial pelo idioma do dispositivo e sincronização da preferência com o Supabase.

---

## Arquitetura e tecnologias

- A interface usa Flutter, Dart e Material 3 (`material_ui`). O `OrientationBuilder` adapta a navegação ao espaço disponível.
- O `Navigator` usa as rotas nomeadas em `AppRoutes`. O `AppController` gere o idioma e os favoritos. O `UserDataRepository` liga-os ao Supabase, com preferências e uma cópia dos favoritos em `SharedPreferences`.
- O `NewsApiService` usa `http` para consultar a GNews v4, converte as respostas via `GNewsArticle` e mantém os resultados em memória durante cinco minutos. A atualização manual ignora a cache.
- O `url_launcher` abre o artigo original numa aplicação externa.

```text
u_fetch/lib/
├── main.dart            # Arranque, MaterialApp e configuração de tema/idioma
├── app_routes.dart      # Rotas nomeadas (Navigator)
├── controllers/         # AppController (estado partilhado e idioma)
├── idiomas/             # AppStrings (suporte PT/EN)
├── models/              # GNewsArticle (conversão das respostas GNews)
├── repositories/        # Supabase e cache local de favoritos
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

### 2. Configurar a GNews e o Supabase

Executa os restantes comandos dentro de `u_fetch/`. Se ainda não tens um ficheiro `.env`, cria uma cópia de [`.env.example`](u_fetch/.env.example).

```bash
cp -n .env.example .env
```

Preenche `GNEWS_API_KEY` com a tua chave GNews e `SUPABASE_URL` e `SUPABASE_PUBLISHABLE_KEY` com o URL e a chave publicável do projeto Supabase do grupo. O projeto Supabase precisa de ter autenticação anónima ativa e as tabelas `categories`, `favorites` e `user_settings` configuradas.

O Git ignora o ficheiro `.env`. Mantém a chave pessoal fora do código, do `.env.example` e do ZIP de entrega.

### 3. Executar em Android

```bash
flutter devices
flutter run --dart-define-from-file=.env
```

O Flutter lê o ficheiro `.env` durante a compilação. O Início e a pesquisa funcionam com a GNews mesmo que o Supabase esteja indisponível. Se Categorias ou Favoritos não ligarem, confirma os dois campos `SUPABASE_*` e usa **Tentar novamente** quando a ligação voltar. Se as notícias indicarem chave em falta, verifica `GNEWS_API_KEY`. Após corrigir o ficheiro, termina a execução e volta a executar o comando completo.

Uma alteração de idioma fica guardada no dispositivo e permanece pendente se a sincronização falhar. A app tenta sincronizá-la no próximo arranque e permite repetir a tentativa em **Definições**.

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
