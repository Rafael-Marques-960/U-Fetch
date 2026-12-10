# U-Fetch

Aplicação móvel multiplataforma de consulta e gestão de notícias desenvolvida em **Flutter** / **Dart** no âmbito da unidade curricular de **Arquiteturas Móveis** (ISEC — Politécnico de Coimbra, 2026/2027).

Permite explorar notícias em destaque e recentes através de uma API REST externa, filtrar por categoria, palavras-chave e idioma, guardar favoritos com persistência na nuvem e alternar toda a interface entre Português e Inglês.

---

## Funcionalidades principais

- **Descoberta de notícias:** ecrã inicial com destaques, notícias recentes e atalhos rápidos para categorias e favoritos.
- **Navegação adaptativa:** `Navigator` com rotas nomeadas e shell responsiva (`NavigationBar` em *Portrait* e `NavigationRail` em *Landscape* via `OrientationBuilder`).
- **Pesquisa e filtros:** consulta por categoria, pesquisa por palavras-chave, filtro por idioma suportado e atualização manual (*refresh*).
- **Detalhe da notícia:** apresentação de título, resumo, conteúdo disponível, metadados da fonte, abertura do artigo original no navegador e gestão de favoritos.
- **Persistência na nuvem e local:** categorias e favoritos persistidos em **Supabase**; preferência de idioma guardada localmente com `SharedPreferences`.
- **Suporte bilingue (`PT` / `EN`):** seleção automática do idioma do dispositivo no primeiro arranque e alternância dinâmica na interface.

---

## Arquitetura e Tecnologias

- **UI:** Flutter, Dart, Material 3 (`material_ui`), `OrientationBuilder`
- **Navegação e Estado:** `Navigator` (rotas nomeadas em `AppRoutes`), `ChangeNotifier` (`AppController`)
- **Persistência e Integração:** `SharedPreferences`, `http`, `url_launcher`, **Supabase**
- **Recursos:** `flutter_launcher_icons` (ícone oficial da aplicação a partir do Figma)

```text
u_fetch/lib/
├── main.dart            # Arranque, MaterialApp e configuração de tema/idioma
├── app_routes.dart      # Rotas nomeadas (Navigator)
├── controllers/         # AppController (estado partilhado e idioma)
├── idiomas/             # AppStrings (suporte PT/EN)
├── theme/               # AppTheme (tokens de cor e estilos do Figma)
├── screens/             # Home, NewsList, ArticleDetail, Categories, Favorites, Settings
└── widgets/             # AppShell (NavigationBar/NavigationRail) e cartões reutilizáveis
```

---

## Como executar

### Pré-requisitos
- **Flutter SDK** instalado e configurado no `PATH`
- **Android Studio** / **Android SDK** (ou emulador/dispositivo físico Android)

### Passos
1. Clonar o repositório:
   ```bash
   git clone https://github.com/Rafael-Marques-960/U-Fetch.git
   ```
2. Entrar na pasta do projeto Flutter e instalar as dependências:
   ```bash
   cd U-Fetch/u_fetch
   flutter pub get
   ```
3. Executar a aplicação num emulador ou dispositivo Android:
   ```bash
   flutter run
   ```

### Análise estática e testes
```bash
cd U-Fetch/u_fetch
flutter analyze
flutter test
```

---

## Autores
- **Rafael Tavares Marques** (`2024143044`)
- **Diogo Filipe da Silva Pinto** (`2024152576`)
