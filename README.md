# Livro

Biblioteca digital e leitor de PDF offline para Android e Linux, em um único código Flutter.

## O que faz

- Importa PDFs pelo seletor de arquivos do sistema, valida o arquivo, copia para o armazenamento privado do aplicativo e gera a capa da primeira página.
- Detecta arquivos repetidos pelo hash SHA-256 e oferece abrir o livro que já está na biblioteca.
- Organiza a estante com busca por título, progresso por livro e exclusão que remove apenas os arquivos do aplicativo.
- Lê o PDF no layout original, com zoom, navegação por página, tela cheia e controles que somem para deixar a leitura limpa.
- Oferece modo adaptado, que extrai o texto e permite escolher fonte, tamanho, entrelinha, margens e cores.
- Inclui cinco temas: claro, escuro, Friends, Grey's Anatomy e Once Upon a Time.
- Funciona sem internet. Nenhum dado sai do dispositivo.

## Requisitos

- Flutter 3.50.2 e Dart 3.14.2.
- Android SDK para gerar o APK.
- Para o Linux, os pacotes de desenvolvimento do GTK 3 e as ferramentas de build.

## Android

```bash
flutter pub get
flutter build apk --debug
```

O APK fica em `build/app/outputs/flutter-apk/app-debug.apk`. Com um aparelho conectado, use `flutter run` para instalar e abrir.

## Linux

Instale as dependências do sistema uma vez:

```bash
sudo apt update
sudo apt install -y clang cmake ninja-build libgtk-3-dev libstdc++-12-dev
```

Depois, ligue o suporte a desktop e rode o aplicativo:

```bash
flutter config --enable-linux-desktop
flutter run -d linux
```

Para criar o binário de release:

```bash
flutter build linux --release
```

## Estrutura

- `lib/app`: inicialização, rotas, shell responsivo, temas e providers do Riverpod.
- `lib/core`: caminhos, cópia e remoção de arquivos, leitura de PDF, importação, erros e formatadores.
- `lib/data`: banco SQLite com Drift, tabelas e repositórios.
- `lib/features`: telas separadas por funcionalidade (início, biblioteca, leitor, temas, ajustes).
- `lib/shared`: fundo, capa, cabeçalho, cartões e prévia de tema usados em várias telas.

### Temas

Cada tema é um `AppTokens` em `lib/app/theme/themes/`, registrado em `lib/app/theme/theme_registry.dart`. As telas leem cores, formas e fontes do tema ativo e não verificam qual tema está selecionado. Para adicionar outro tema, basta criar a definição e incluir na lista do registro. Os desenhos de fundo e os emblemas são formas vetoriais em `lib/app/theme/motifs.dart`, desenhadas com `CustomPainter`.

As preferências do modo adaptado ficam em `lib/features/reader/reader_settings.dart` e são independentes do tema do aplicativo.

## Armazenamento

O aplicativo guarda tudo em pastas privadas:

```text
<appSupport>/books/<uuid>.pdf
<appSupport>/covers/<uuid>.jpg
<appSupport>/library.sqlite
```

O caminho do arquivo escolhido na importação não é usado depois da cópia. Mover ou apagar o PDF original não afeta a biblioteca. Ao excluir um livro, o aplicativo remove o PDF interno, a capa e a linha do banco, e nunca toca no arquivo original.

## Modo adaptado

O modo adaptado reorganiza o texto extraído do PDF para facilitar a leitura em telas estreitas. Ele funciona melhor em livros de uma coluna com texto selecionável.

Limitações conhecidas:

- Duas ou mais colunas podem ser lidas fora de ordem.
- Tabelas, fórmulas e notas de rodapé perdem a posição original.
- Imagens e gráficos não aparecem no texto extraído.
- Digitalizações sem camada de texto ficam vazias. Reconhecimento de texto por OCR não faz parte desta versão.

Quando o texto não pode ser extraído, o leitor oferece o modo original.

## Testes

```bash
flutter test
```

Os testes cobrem o registro de temas, a serialização das preferências de leitura e o fluxo de importação: cópia do arquivo, capa, duplicata, arquivo inválido, falha de capa, exclusão restrita aos arquivos do app e gravação de progresso.

## Fontes

O aplicativo inclui Inter, Literata, Nunito e Cormorant Garamond. As quatro famílias usam a SIL Open Font License 1.1. Os textos das licenças estão em `assets/fonts/`.
