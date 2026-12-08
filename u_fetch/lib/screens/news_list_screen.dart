import 'package:material_ui/material_ui.dart';

import '../app_routes.dart';
import '../controllers/app_controller.dart';
import '../idiomas/app_strings.dart';
import '../sample_news.dart';
import '../widgets/sample_news_card.dart';
import 'article_detail_screen.dart';

class NewsListScreen extends StatefulWidget {
  const NewsListScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends State<NewsListScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final strings = AppStrings(controller.locale);
    final items = [
      for (final sample in SampleNews.values)
        SampleNewsItem(sample.article(strings), strings),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(strings.navNewsList)),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final split =
              MediaQuery.orientationOf(context) == Orientation.landscape &&
              constraints.maxWidth >= 700;
          final list = ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = items[index];
              return SampleNewsCard(
                item: item,
                controller: controller,
                compact: split,
                selected: split && index == _selectedIndex,
                onTap: split
                    ? () => setState(() => _selectedIndex = index)
                    : () => Navigator.pushNamed(
                        context,
                        AppRoutes.articleDetail,
                        arguments: item.article,
                      ),
              );
            },
          );
          if (!split) return list;

          final selected = items[_selectedIndex].article;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 10, child: list),
              Expanded(
                flex: 11,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 16, 16, 16),
                  child: Card(
                    child: ArticleContent(
                      key: ValueKey(selected.id),
                      controller: controller,
                      article: selected,
                      compact: true,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
