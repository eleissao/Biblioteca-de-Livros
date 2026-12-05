# Cobertura do PLAN.Md

O projeto existente foi preservado em `/home/eleissa/Livros`. Não foi renomeado para evitar quebrar o ambiente já usado. A arquitetura mantém apresentação por funcionalidade, serviços de PDF/arquivos/importação, repositórios Drift e tokens de tema centralizados.

## Implementado no código existente

- Android e Linux na mesma base Flutter, Riverpod, GoRouter e SQLite/Drift.
- Início, biblioteca com busca e ordenação, importação, capas locais e exclusão.
- Cópia privada, SHA-256 para duplicatas, assinatura PDF e validação pelo renderizador.
- Leitor original com zoom, páginas, teclado, tela cheia e controles ocultáveis.
- Extração de texto por página, ajustes de fonte, margens, entrelinha e cores independentes.
- Progresso por livro e preferências persistidos no SQLite.
- Cinco temas com tokens, tipografia local e desenhos vetoriais originais.
- Ajustes de leitura, armazenamento e informações do aplicativo.

## Correções desta continuação

- Import do provider de localização inicial no roteador: removido erro de análise.
- Navegação grava última aba e inicialização restaura essa preferência.
- Troca de tema exige confirmação e mostra componentes da interface com o tema candidato.
- Modo adaptado salva e restaura rolagem dentro da página.
- Eventos do visualizador original oculto não alteram a página do modo adaptado.
- Flush de progresso aguarda gravação em andamento e o último valor pendente.
- Instaladas ferramentas de build Linux: clang, CMake, Ninja e desenvolvimento GTK.
- Testes adicionais de concorrência da gravação e persistência após reabrir SQLite.

## Pesquisa de identidade visual

Referências públicas consultadas em 05/12/2026.

- **Friends** usa creme de cafeteria, laranja do sofá, uma moldura amarela, marcas de xícara e cartões arredondados. [Central Perk no Warner Bros. Studio Tour](https://www.wbstudiotour.com/tour/studio/)
- **Grey's Anatomy** usa azul acinzentado, verde cirúrgico e uma grade discreta com traçado de monitor cardíaco. [Grey Sloan Memorial Hospital na página oficial da ABC](https://abc.com/show/b7d90f97-dbb2-4ab5-b141-f9cbeae53581)
- **Once Upon a Time** usa papel envelhecido, tipografia de livro, verde de floresta e detalhes dourados, com pinheiros e uma silhueta de castelo. [Storybrooke e os contos no arquivo da Disney](https://d23.com/a-to-z/once-upon-a-time-television/)

Os desenhos vetoriais originais e as fontes são renderizados localmente. A prévia usa dados de demonstração, componentes da interface e navegação entre Início e Biblioteca. O tema só é aplicado após a confirmação e a gravação no SQLite. Se a gravação falhar, o diálogo permite tentar novamente.

Os testes da Fase 2 exercitam os cinco temas, contraste dos pares de cores de texto e fundo, aplicação em Início, Biblioteca e Ajustes, navegação em layouts estreito e largo, cancelamento, falha de gravação, reabertura do banco e independência das preferências de leitura.

## Validação da Fase 2

`flutter analyze` passou e os 20 testes automatizados passaram. No Ubuntu 24.04 x64, compilei a versão debug e executei o aplicativo com o contêiner sem rede. Verifiquei a troca dos cinco temas, a prévia, o redimensionamento da janela e a restauração do tema após reabrir o aplicativo. Também importei pelo seletor um PDF de três páginas com imagem e tabela, conferi a capa, abri os modos original e adaptado e retomei a página salva.

No emulador Android 16 ARM64, instalei o APK debug e testei com modo avião e texto ampliado. Verifiquei a navegação da prévia, o cancelamento, a aplicação dos cinco temas, a restauração do tema após reabrir, a importação do mesmo PDF pelo seletor do sistema e a abertura nos modos original e adaptado.

## Correção do modo adaptado

A extração agora usa as coordenadas do PDF para ordenar de cima para baixo, reunir as palavras de uma mesma linha e separar os parágrafos pelo espaço vertical. O teste de regressão usa PDFium e confere texto com acentos, linhas do mesmo parágrafo, a ordem visual e uma página vazia. A análise estática passou e a suíte passou com 21 testes.

Importei dois PDFs de teste no Ubuntu 24.04 x64 (contêiner sem rede) e no emulador Android 16 ARM64 (modo avião e texto ampliado). Nos dois ambientes, conferi o texto corrido na primeira página e nas páginas avançadas abaixo. Também confirmei que o PDF ilustrado retomou a página avançada ao reabrir o aplicativo.

| PDF de teste | Linux | Android |
| --- | --- | --- |
| Texto com 320 páginas, 298 kB | 269 | 258 |
| Texto, imagens e tabelas com 180 páginas, 55 MB | 152 | 146 |

## Limites da validação

A suíte de importação usa um serviço PDF simulado para testar cópia, duplicatas, arquivos inválidos, falha de capa e exclusão restrita. A validação do modo adaptado amostrou as páginas indicadas acima. A matriz completa de zoom e dispositivos físicos continua pendente.

A extração do modo adaptado trabalha com texto selecionável. Imagens e a disposição original das tabelas continuam disponíveis no modo original. O modo original retoma a página com o zoom padrão. O tratamento de falhas ao salvar as preferências do leitor ainda precisa de revisão.

## Executar e distribuir

Na máquina remota:

```sh
cd ~/Livros
export PATH="$HOME/development/flutter/bin:$PATH"
flutter pub get
flutter run -d linux
flutter test
flutter analyze
ANDROID_USER_HOME="$HOME/.android/livro" flutter build apk --release
flutter build linux --release
```

Os instaladores ficam em [`instaladores/`](../instaladores/). A versão 1.0.2 inclui um APK universal Android e um pacote `.deb` para Debian 12 amd64. No Debian, execute `sudo apt install ./instaladores/livro_1.0.2_amd64.deb` e abra o app com `livro`. O APK usa uma chave de desenvolvimento mantida fora do repositório em `~/.android/livro/debug.keystore` para preservar a assinatura entre builds.

O APK 1.0.2 atualiza a instalação da versão 1.0.1. A atualização sobre uma instalação da 1.0.0 exige a chave de assinatura da versão anterior.
