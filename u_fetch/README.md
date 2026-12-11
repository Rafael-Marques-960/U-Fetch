# U-Fetch para Android

Na pasta que contém o `pubspec.yaml`, instala as dependências e cria o ficheiro de configuração local, caso ainda não exista.

```bash
flutter pub get
cp -n .env.example .env
```

No `.env`, substitui o valor de `GNEWS_API_KEY` pela tua chave da [GNews](https://gnews.io/). Mantém a chave fora do repositório e do ZIP de entrega.

Com um emulador ou dispositivo Android disponível, executa o comando completo para carregar a chave.

```bash
flutter run --dart-define-from-file=.env
```

O [README do repositório](../README.md) inclui os pré-requisitos, a arquitetura, os testes e as instruções de compilação do APK.
