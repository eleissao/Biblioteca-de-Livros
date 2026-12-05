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

Referências públicas consultadas em 05/12/2026:

- Friends: https://www.wbstudiotour.com/pt/tour/studio/ — ambiente Central Perk e sofá; inspirações de café, cores quentes e objetos cotidianos.
- Grey's Anatomy: https://abc.com/show/b7d90f97-dbb2-4ab5-b141-f9cbeae53581 — hospital Grey Sloan; inspiração de ambiente médico com azuis e verdes.
- Once Upon a Time: https://d23.com/a-to-z/once-upon-a-time-television/ — Storybrooke e contos; inspiração de livro antigo, floresta e ornamentos.

Os desenhos existentes são vetoriais locais; nenhuma imagem desses sites foi incorporada.

## Validação e limites

Análise estática sem problemas e 16 testes aprovados. Builds debug Android e release Linux gerados. Os testes de importação usam serviço PDF simulado; portanto não comprovam renderização de PDFs reais. A suíte verifica cópia, duplicatas, arquivo inválido, falha de capa, exclusão restrita, progresso, serialização e registro de temas, concorrência e persistência SQLite.

Ainda requer validação interativa: importação pelo seletor em cada plataforma, PDFs reais pequenos/grandes/com imagens/tabelas, zoom, retomada visual, teclado, redimensionamento, cinco temas em diferentes telas e uso Android em dispositivo. Não há Android conectado no ambiente. Não se declara a matriz manual do PLAN concluída.

Limitações: extração não inclui OCR, imagens e diagramação complexa; modo original retoma página, mas não preserva zoom e coordenada exata dentro da página. Falhas de gravação de preferências ainda precisam de tratamento de interface mais abrangente. Esses pontos impedem declarar cobertura integral do plano.

## Executar e distribuir

Na máquina remota:

```sh
cd ~/Livros
export PATH="$HOME/development/flutter/bin:$PATH"
flutter pub get
flutter run -d linux
flutter test
flutter analyze
flutter build apk --debug
flutter build linux
```

Artefatos: `dist/livro-android-debug.apk` e `dist/livro-linux-x64.tar.gz`. Para Linux extraia o arquivo e execute `bundle/livro`, mantendo `lib/` e `data/` junto ao binário. O APK debug serve para instalação e teste; publicação requer assinatura e configuração de release.
