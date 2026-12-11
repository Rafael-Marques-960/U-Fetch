# U-Fetch

## Executar o projeto

Na pasta `u_fetch`, criar o ficheiro local `supabase.local.json` com estes três campos. Usar o URL e a chave publicável do projeto Supabase do grupo e uma chave da conta GNews.

```json
{
  "SUPABASE_URL": "https://PROJECT_REF.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_...",
  "GNEWS_API_KEY": "..."
}
```

```sh
flutter pub get
flutter run -d chrome --dart-define-from-file=supabase.local.json
```

No Android, escolher o dispositivo apresentado por `flutter devices` e substituir `chrome` pelo respetivo identificador. Também é possível preencher os três campos num ficheiro `.env` a partir de `.env.example` e executar `flutter run --dart-define-from-file=.env`. O Supabase precisa de ter autenticação anónima ativa e as tabelas do projeto configuradas. Depois de alterar os parâmetros, reiniciar a execução do Flutter.

Para arrancar a app apenas com Supabase, pode usar-se `assets/config/supabase.local.json` com os dois campos `SUPABASE_*` e executar `flutter run -d chrome`. A chave GNews fica fora dos assets e do Git. A app indica quando falta configurar o acesso às notícias.

## Consultar notícias

A partir do início, abrir a lista de notícias. Submeter palavras-chave, escolher a categoria e o idioma e usar **Atualizar** para pedir novos resultados. Tocar num artigo abre o detalhe, onde é possível consultar o conteúdo recebido, visitar a fonte original e guardar o artigo nos favoritos.

O Início e a pesquisa usam a GNews e continuam disponíveis se o Supabase falhar. Os ecrãs de Categorias e Favoritos permitem repetir a ligação ao Supabase.

Os parâmetros de compilação podem ser recuperados de uma aplicação cliente. Para uma distribuição pública, a chave GNews deve ficar num serviço que faça os pedidos em nome da app. Em desenvolvimento, utilizar uma chave própria. [Documentação GNews](https://docs.gnews.io/)

## Verificar

```sh
flutter analyze
flutter test
```

Os testes de notícias utilizam respostas HTTP controladas para reproduzir resultados, listas vazias e falhas. Um pedido com uma chave válida verifica separadamente a disponibilidade e a quota da conta GNews.
