import 'package:material_ui/material_ui.dart';

import '../services/news_api_service.dart';

class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  bool get _isPt => locale.languageCode.toLowerCase() == 'pt';

  String ptEn(String pt, String en) => _isPt ? pt : en;

  String get appTitle => 'U-Fetch';
  String get langCode => _isPt ? 'PT' : 'EN';
  String get navHome => _isPt ? 'Início' : 'Home';
  String get navNewsList => _isPt ? 'Notícias' : 'News';
  String get navCategories => _isPt ? 'Categorias' : 'Categories';
  String get navFavorites => _isPt ? 'Favoritos' : 'Favorites';
  String get navSettings => _isPt ? 'Definições' : 'Settings';

  String get featuredSection => _isPt ? 'Em destaque' : 'Featured';
  String get featuredPill => _isPt ? 'Destaque' : 'Featured';
  String get recentSection => _isPt ? 'Recentes' : 'Recent';
  String get seeAllNews => _isPt ? 'Ver lista de notícias' : 'Open news list';

  String get catTech => _isPt ? 'Tecnologia' : 'Technology';
  String get catBusiness => _isPt ? 'Economia' : 'Business';
  String get catSports => _isPt ? 'Desporto' : 'Sports';
  String get catWorld => ptEn('Mundo', 'World');
  String get catNation => ptEn('País', 'Nation');
  String get catEntertainment => ptEn('Entretenimento', 'Entertainment');
  String get catScience => ptEn('Ciência', 'Science');
  String get catHealth => ptEn('Saúde', 'Health');

  String get newsAll => ptEn('Todos', 'All');
  String get newsCategory => ptEn('Categoria', 'Category');
  String get newsLanguage => ptEn('Idioma', 'Language');
  String get searchNews => ptEn('Pesquisar notícias…', 'Search news…');
  String get submitNewsSearch => ptEn('Pesquisar', 'Search');
  String get clearNewsSearch => ptEn('Limpar pesquisa', 'Clear search');
  String get clearNewsFilters => ptEn('Limpar filtros', 'Clear filters');
  String get loadingNews => ptEn('A carregar notícias', 'Loading news');
  String get refreshNews => ptEn('Atualizar notícias', 'Refresh news');
  String get retryNews => ptEn('Tentar novamente', 'Try again');
  String newsResults(int count) => count == 1
      ? ptEn('1 resultado encontrado', '1 result found')
      : ptEn('$count resultados encontrados', '$count results found');
  String get noNews => ptEn('Sem resultados encontrados', 'No results found');
  String noNewsFor(String keywords) => ptEn(
    'Não foram encontradas notícias para "$keywords" com os filtros atuais.',
    'No articles matched "$keywords" with the current filters.',
  );

  String newsError(Object? error) => switch (error) {
    NewsFailure.missingKey => ptEn(
      'A chave GNews ainda não está configurada.',
      'The GNews API key has not been configured.',
    ),
    NewsFailure.rejectedKey => ptEn(
      'O GNews rejeitou a chave da API.',
      'GNews rejected the API key.',
    ),
    NewsFailure.tooManyRequests => ptEn(
      'Demasiados pedidos seguidos ao GNews. Espera uns segundos e tenta novamente.',
      'Too many requests to GNews in a row. Wait a few seconds and try again.',
    ),
    NewsFailure.dailyLimit => ptEn(
      'Atingiste o limite diário da GNews. A quota renova às 00h00 UTC.',
      'You reached the daily GNews request limit. The quota resets at 00:00 UTC.',
    ),
    NewsFailure.unverifiedEmail => ptEn(
      'Verifica o e-mail da tua conta GNews e tenta novamente.',
      'Verify the email address on your GNews account and try again.',
    ),
    NewsFailure.accessDenied => ptEn(
      'A GNews recusou o acesso. Verifica a conta e a chave da API.',
      'GNews denied access. Check your account and API key.',
    ),
    NewsFailure.network => ptEn(
      'Não foi possível contactar o GNews. Verifica a ligação.',
      'Could not reach GNews. Check your connection.',
    ),
    _ => ptEn(
      'Não foi possível carregar as notícias.',
      'Could not load the news.',
    ),
  };

  String get sampleHeroTitle => _isPt
      ? 'Lisboa acolhe centro europeu de computação quântica em 2027'
      : 'Lisbon to host European quantum computing hub in 2027';
  String get sampleHeroSummary => _isPt
      ? 'Novo polo científico liga universidades portuguesas a redes europeias e startups.'
      : 'New science hub connects Portuguese universities to European networks and startups.';

  String get sampleCard1Title => _isPt
      ? 'Exportações crescem 6,4% no último trimestre'
      : 'Exports grow 6.4% in the last quarter';
  String get sampleCard1Summary => _isPt
      ? 'Tecnologia e renováveis lideram na UE.'
      : 'Technology and renewables lead across the EU.';

  String get sampleCard2Title => _isPt
      ? 'Seleção garante vaga direta no Europeu'
      : 'National team secures direct spot in the Euros';
  String get sampleCard2Summary => _isPt
      ? 'Vitória em Braga garante apuramento.'
      : 'Victory in Braga seals qualification.';

  String get articleDetail => _isPt ? 'Notícia' : 'Article';
  String get sampleHeroBody => ptEn(
    'O centro deverá abrir em 2027. O projeto prevê espaço para equipas de investigação e acesso partilhado a equipamento de computação quântica por universidades e empresas.',
    'The hub is expected to open in 2027. The project includes space for research teams and shared access to quantum computing equipment for universities and companies.',
  );
  String get sampleCard1Body => ptEn(
    'As exportações subiram 6,4% no último trimestre. Os setores da tecnologia e das energias renováveis lideraram as vendas para os restantes países da União Europeia.',
    'Exports rose by 6.4% in the last quarter. The technology and renewable energy sectors led sales to other European Union countries.',
  );
  String get sampleCard2Body => ptEn(
    'A seleção venceu em Braga e assegurou um lugar no Europeu. O resultado evitou a necessidade de disputar o play-off de apuramento.',
    'The national team won in Braga and secured a place at the Euros. The result meant the team would avoid a qualifying play-off.',
  );

  String get saveFavorite => ptEn('Guardar nos favoritos', 'Save to favorites');
  String get removeFavorite =>
      ptEn('Remover dos favoritos', 'Remove from favorites');
  String get noFavorites => ptEn('Ainda sem favoritos', 'No favorites yet');
  String get emptyFavoritesHint => ptEn(
    'Guarda as notícias que mais te interessam para as leres mais tarde.',
    'Save the stories that interest you and read them later.',
  );
  String get exploreNews => ptEn('Explorar notícias', 'Explore news');
  String get favoritesCloud => ptEn('Na nuvem', 'In the cloud');
  String get favoritesSavedOnline =>
      ptEn('Guardados na nuvem', 'Saved in the cloud');
  String get favoritesOffline => ptEn('Offline', 'Offline');
  String get favoritesSavedLocally =>
      ptEn('A mostrar a cópia offline', 'Showing the offline copy');
  String get favoritesLocalError => ptEn(
    'Não foi possível guardar a cópia offline.',
    'Could not save the offline copy.',
  );
  String authorByline(String name) => ptEn('Por $name', 'By $name');
  String get openOriginal =>
      ptEn('Abrir notícia original', 'Open original story');
  String get originalOpenError => ptEn(
    'Não foi possível abrir a notícia original.',
    'Could not open the original story.',
  );
  String get sampleArticleNotice =>
      ptEn('Notícia de exemplo.', 'Sample news story.');
  String get articleSourceNotice => ptEn(
    'Abre o artigo original para ler o texto completo.',
    'Open the original story to read the full text.',
  );
  String get favoritesLoadError => ptEn(
    'Não foi possível carregar os favoritos.',
    'Could not load favorites.',
  );
  String get favoriteUpdateError => ptEn(
    'Não foi possível atualizar os favoritos.',
    'Could not update favorites.',
  );
  String get favoriteRemoved =>
      ptEn('Artigo removido dos favoritos', 'Article removed from favorites');
  String get undo => ptEn('Desfazer', 'Undo');
  String get remove => ptEn('Remover', 'Remove');
  String get openOriginalShort => ptEn('Abrir original', 'Open original');
  String get retry => ptEn('Tentar novamente', 'Try again');

  String get appLanguage => _isPt ? 'Idioma da aplicação' : 'App language';
  String get portuguese => _isPt ? 'Português' : 'Portuguese';
  String get english => _isPt ? 'Inglês' : 'English';
  String get languageSyncNote => ptEn(
    'A preferência fica guardada neste dispositivo e sincroniza quando o Supabase está disponível.',
    'The preference is saved on this device and syncs when Supabase is available.',
  );
  String get languageSyncPending => ptEn(
    'Idioma guardado neste dispositivo. Sincronização pendente.',
    'Language saved on this device. Sync pending.',
  );

  String categoriesAvailable(int count) => ptEn(
    '$count categorias disponíveis · sincronizado na nuvem',
    '$count categories available · synced in the cloud',
  );
  String get refreshCategories =>
      ptEn('Atualizar categorias', 'Refresh categories');
  String get categoriesError => ptEn(
    'Não foi possível carregar as categorias. Verifica a ligação.',
    'Could not load the categories. Check your connection.',
  );
  String get noCategories =>
      ptEn('Ainda não há categorias.', 'There are no categories yet.');

  String placeholderFor(String section) => _isPt
      ? 'O ecrã "$section" será implementado nos próximos tópicos.'
      : 'The "$section" screen will be implemented in upcoming topics.';
}
