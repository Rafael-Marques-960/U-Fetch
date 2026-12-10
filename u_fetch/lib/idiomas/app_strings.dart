import 'package:material_ui/material_ui.dart';

class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  bool get _isPt => locale.languageCode.toLowerCase() == 'pt';

  /// Helper direto para qualquer texto bilingue com operador ternário.
  String ptEn(String pt, String en) => _isPt ? pt : en;

  // App & navigation
  String get appTitle => 'U-Fetch';
  String get langCode => _isPt ? 'PT' : 'EN';
  String get navHome => _isPt ? 'Início' : 'Home';
  String get navNewsList => _isPt ? 'Notícias' : 'News';
  String get navCategories => _isPt ? 'Categorias' : 'Categories';
  String get navFavorites => _isPt ? 'Favoritos' : 'Favorites';
  String get navSettings => _isPt ? 'Definições' : 'Settings';

  // Home & Topic 1 sample navigation
  String get featuredSection => _isPt ? 'Em destaque' : 'Featured';
  String get featuredPill => _isPt ? 'Destaque' : 'Featured';
  String get recentSection => _isPt ? 'Recentes' : 'Recent';
  String get seeAllNews => _isPt ? 'Ver lista de notícias' : 'Open news list';

  String get catTech => _isPt ? 'Tecnologia' : 'Technology';
  String get catBusiness => _isPt ? 'Economia' : 'Business';
  String get catSports => _isPt ? 'Desporto' : 'Sports';

  String get sampleHeroTitle => _isPt
      ? 'Lisboa acolhe centro europeu de computação quântica em 2027'
      : 'Lisbon to host European quantum computing hub in 2027';
  String get sampleHeroSummary => _isPt
      ? 'Novo polo científico liga universidades portuguesas a redes europeias e startups.'
      : 'New science hub connects Portuguese universities to European networks and startups.';
  String get sampleHeroMeta =>
      _isPt ? 'Público · Há 15 min' : 'Público · 15m ago';

  String get sampleCard1Title => _isPt
      ? 'Exportações crescem 6,4% no último trimestre'
      : 'Exports grow 6.4% in the last quarter';
  String get sampleCard1Meta =>
      _isPt ? 'Jornal de Negócios · Há 42 min' : 'Business Journal · 42m ago';
  String get sampleCard1Summary => _isPt
      ? 'Tecnologia e renováveis lideram na UE.'
      : 'Technology and renewables lead across the EU.';

  String get sampleCard2Title => _isPt
      ? 'Seleção garante vaga direta no Europeu'
      : 'National team secures direct spot in the Euros';
  String get sampleCard2Meta =>
      _isPt ? 'A Bola · Há 1 hora' : 'A Bola · 1h ago';
  String get sampleCard2Summary => _isPt
      ? 'Vitória em Braga garante apuramento.'
      : 'Victory in Braga seals qualification.';

  // Detail
  String get articleDetail => _isPt ? 'Notícia' : 'Article';
  String get backToList => _isPt ? 'Regressar à lista' : 'Back to list';
  String get sampleBody => _isPt
      ? 'Ecrã de detalhe provisório para validar o fluxo de navegação entre a lista e o detalhe.'
      : 'Placeholder detail screen to verify navigation between the list and detail view.';

  // Settings
  String get appLanguage => _isPt ? 'Idioma da aplicação' : 'App language';
  String get portuguese => _isPt ? 'Português' : 'Portuguese';
  String get english => _isPt ? 'Inglês' : 'English';
  String get settingsPlaceholderNote => _isPt
      ? 'Preferência guardada localmente.'
      : 'Preference saved locally.';

  // List & search
  String get searchHint =>
      _isPt ? 'Pesquisar notícias...' : 'Search news...';
  String get clearSearch => _isPt ? 'Limpar pesquisa' : 'Clear search';
  String get refresh => _isPt ? 'Atualizar notícias' : 'Refresh news';
  String get categoryLabel => _isPt ? 'Categoria' : 'Category';
  String get languageLabel => _isPt ? 'Idioma' : 'Language';
  String get allOption => _isPt ? 'Todos' : 'All';
  String get noResults => _isPt
      ? 'Nenhuma notícia encontrada.'
      : 'No news articles found.';
  String get tryAnotherFilter => _isPt
      ? 'Experimente outro termo, categoria ou idioma.'
      : 'Try another search term, category, or language.';
  String get clearFilters => _isPt ? 'Limpar filtros' : 'Clear filters';
  String resultsCount(int count) => _isPt
      ? '$count resultado${count == 1 ? '' : 's'} encontrado${count == 1 ? '' : 's'}'
      : '$count result${count == 1 ? '' : 's'} found';

  // Incremental placeholders
  String placeholderFor(String section) => _isPt
      ? 'O ecrã "$section" será implementado nos próximos tópicos.'
      : 'The "$section" screen will be implemented in upcoming topics.';
}
