# U-Fetch — Arquitetura e Divisão de Tarefas (Supabase + SharedPreferences)

Aplicação Flutter para consulta de notícias (API REST GNews), persistência cloud em **Supabase** (em substituição do Firebase) e persistência local em **SharedPreferences**.

## Estrutura prevista em `u_fetch/lib/`

```text
lib/
├── main.dart
├── l10n/                 # Traduções PT / EN
├── models/               # Article, NewsCategory
├── services/             # NewsApiService (GNews), SupabaseService
├── repositories/         # CategoryRepository, FavoritesRepository, SettingsRepository
├── screens/              # Home, Categories, NewsList, ArticleDetail, Favorites, Settings
└── widgets/              # NewsCard, AdaptiveShell (Portrait/Landscape), Empty/Error states
```

---

## Base Partilhada (arranque inicial)
- Dependências em `pubspec.yaml`: `supabase_flutter`, `http`, `shared_preferences`, `url_launcher`, `intl`, `flutter_localizations`.
- Modelos `Article` (`id`, `title`, `description`, `content`, `imageUrl`, `sourceName`, `author`, `publishedAt`, `url`) e `NewsCategory`.
- Tabelas no **Supabase**:
  - `categories` (`id`, `slug`, `name_pt`, `name_en`, `icon`, `active`)
  - `favorites` (`id`, `device_id`, `article_id`, `title`, `description`, `content`, `image_url`, `source_name`, `author`, `published_at`, `url`, `created_at`)

---

## Divisão Equilibrada (50 / 50)

### Rafael Marques (`2024143044`) — UI Core, Home, Categorias & Configurações/i18n
1. **Navegação e Shell Adaptativo (`main.dart`, `app_shell.dart`):**
   - Configurar `Navigator`, `BottomNavigationBar` (*Portrait*) e `NavigationRail` (*Landscape*), tema Material 3 e identidade visual/banner **U-Fetch**.
2. **Ecrã Inicial (`home_screen.dart`):**
   - Secções de notícias **em destaque** e **recentes** (imagem, título, resumo, data) e atalhos para Categorias e Favoritos.
3. **Categorias (`categories_screen.dart`, `category_repository.dart`):**
   - Carregar categorias temáticas do **Supabase** (com cache local em `SharedPreferences` para modo offline) e abrir a lista da categoria selecionada.
4. **Configurações, Idioma e Acessibilidade (`settings_screen.dart`, `l10n/`):**
   - Detetar idioma inicial do dispositivo, permitir troca manual **PT / EN** com atualização imediata da interface, persistir preferência em `SharedPreferences`, e garantir `Semantics` / `tooltip`.

### Diogo Pinto (`2024152576`) — API REST, Lista/Pesquisa, Detalhe & Favoritos
1. **API REST (`news_api_service.dart`):**
   - Integrar **GNews** via `--dart-define=GNEWS_API_KEY=...` (sem chaves no código), mapear para objetos Dart, cache em memória para poupar quota e tratamento robusto de erros/rede.
2. **Lista de Notícias, Pesquisa & Filtros (`news_list_screen.dart`):**
   - Consultar notícias por categoria e por palavras-chave (`q`), filtro por idioma (`pt` / `en`), *pull-to-refresh* e estado claro de *"sem resultados"*.
3. **Detalhe da Notícia (`article_detail_screen.dart`):**
   - Mostrar título, imagem, resumo, conteúdo disponível, fonte, autor e data/hora; botão para abrir a notícia original (`url_launcher`) e botão para adicionar/remover dos favoritos.
4. **Favoritos (`favorites_screen.dart`, `favorites_repository.dart`):**
   - Guardar e recuperar favoritos completos no **Supabase** com cópia local em **`SharedPreferences`** (apresentação garantida entre sessões mesmo sem rede ou se a notícia sair da API).

---

## Fecho conjunto (Domingo 13/12)
- Testar **Portrait / Landscape** e cenários sem internet em todos os ecrãs.
- Escrever o **Relatório Técnico (PDF)**.
- Preparar o ZIP de entrega: eliminar `ios/`, `macos/`, `windows/`, `linux/`, `web/`, correr `flutter clean` e gerar `AMOV.Flutter.2627.2024143044.2024152576.zip`.
