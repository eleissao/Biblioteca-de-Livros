# PROJETO: APLICATIVO MULTIPLATAFORMA DE BIBLIOTECA DIGITAL E LEITURA DE LIVROS EM PDF

## 1. OBJETIVO GERAL

Desenvolva um aplicativo de biblioteca digital pessoal para importar, organizar e ler livros em PDF.

O aplicativo deverá funcionar tanto em celulares quanto em computadores, oferecendo uma experiência de leitura confortável, intuitiva, moderna e visualmente agradável.

A ideia é desenvolver um aplicativo semelhante, em praticidade, a plataformas de leitura como Kindle, mas com suporte aos arquivos PDF importados pelo próprio usuário.

O aplicativo deverá permitir:

- Importar livros em PDF do dispositivo.
- Organizar os livros em uma biblioteca pessoal.
- Visualizar as capas dos livros.
- Abrir e ler os documentos dentro do aplicativo.
- Salvar automaticamente o progresso de leitura.
- Retomar a leitura exatamente de onde o usuário parou.
- Ajustar as configurações de leitura.
- Escolher entre diferentes temas visuais.
- Utilizar o aplicativo offline nas funcionalidades principais.

O desenvolvimento será dividido em duas fases:

**FASE 1 — Estrutura funcional:** desenvolvimento da arquitetura, biblioteca, importação de PDFs, leitor, armazenamento, progresso de leitura e configurações básicas.

**FASE 2 — Identidade visual:** desenvolvimento dos temas personalizados, pesquisa de referências, recursos gráficos e refinamento da interface.

A prioridade inicial deverá ser construir um aplicativo funcional e estável. A identidade visual mais elaborada será desenvolvida posteriormente, sem comprometer as funcionalidades já implementadas.

---

## 2. DIRETÓRIO DO PROJETO

A pasta atual em que você está trabalhando será a raiz do projeto e deverá se chamar `livro`.

Todos os arquivos, pastas, configurações, códigos-fonte, recursos gráficos, documentação e demais componentes deverão ser criados diretamente dentro desse diretório.

Instruções obrigatórias:

- Não crie outra pasta chamada `livro` dentro da pasta atual.
- Não coloque partes do projeto em diretórios externos.
- Não crie arquivos desnecessários fora da estrutura do projeto.
- Antes de iniciar, verifique o conteúdo do diretório atual.
- Se estiver vazio, inicialize o projeto Flutter diretamente nele.
- Se já existirem arquivos, analise-os antes de modificar ou substituir qualquer conteúdo.
- Mantenha o projeto organizado e documentado durante todo o desenvolvimento.

O diretório atual deverá conter o projeto completo e ser suficiente para abrir, desenvolver, testar e compilar o aplicativo.

---

## 3. COMPATIBILIDADE COM CELULAR E COMPUTADOR

O aplicativo deverá funcionar em duas plataformas prioritárias:

- **Android:** smartphones e tablets.
- **Linux:** computadores e notebooks.

O desenvolvimento será realizado em um notebook com Linux. Portanto, priorize a compatibilidade com esse ambiente, permitindo executar, testar e utilizar o aplicativo diretamente no computador.

Utilize uma única base de código Flutter, com adaptações específicas de interface e funcionamento para cada plataforma.

Mantenha a arquitetura preparada para uma futura adaptação para Windows, macOS e iOS, se tecnicamente viável, mas não priorize essas plataformas nesta versão.

### 3.1. Interface para celulares

Em dispositivos Android, a interface deverá apresentar:

- Layout otimizado para telas menores.
- Navegação inferior.
- Botões e controles adequados ao toque.
- Biblioteca organizada em grade.
- Leitor adaptado às orientações vertical e horizontal.
- Menus simples e intuitivos.
- Aproveitamento adequado do espaço da tela.

### 3.2. Interface para computadores Linux

Em computadores, a interface deverá apresentar:

- Layout adaptado para telas maiores.
- Melhor aproveitamento do espaço disponível.
- Navegação lateral ou outra disposição adequada.
- Biblioteca com mais livros visíveis simultaneamente.
- Suporte a mouse e teclado.
- Controles de leitura acessíveis.
- Navegação por teclado no leitor.
- Redimensionamento da janela sem prejudicar a interface.
- Seleção de arquivos utilizando o sistema de arquivos do Linux.

### 3.3. Funcionalidades compartilhadas

As funcionalidades principais deverão estar disponíveis nas duas plataformas:

- Importação de PDFs.
- Gerenciamento da biblioteca.
- Visualização das capas.
- Leitura dos documentos.
- Salvamento e recuperação do progresso.
- Configurações do leitor.
- Seleção de temas.
- Armazenamento das preferências.

Verifique a compatibilidade de todas as dependências com Android e Linux antes de utilizá-las.

Não desenvolva duas aplicações independentes com funcionalidades diferentes.

O objetivo é ter um único aplicativo multiplataforma, com uma experiência adaptada a cada dispositivo.

---

## 4. TECNOLOGIAS E ARQUITETURA

Utilize preferencialmente:

- **Flutter:** desenvolvimento multiplataforma.
- **Dart:** linguagem de programação.
- **Riverpod:** gerenciamento de estado.
- **GoRouter:** navegação.
- **SQLite com Drift:** banco de dados local.
- **pdfrx:** visualização e renderização de PDFs, desde que seja compatível com as plataformas e funcionalidades necessárias.
- **Path Provider:** gerenciamento de diretórios e armazenamento.
- **SharedPreferences:** armazenamento de preferências simples.

Antes de adicionar qualquer dependência:

1. Consulte a documentação oficial.
2. Verifique a compatibilidade com a versão instalada do Flutter e Dart.
3. Verifique a compatibilidade com Android e Linux.
4. Confira se a biblioteca está ativa e atende à necessidade.
5. Evite dependências desnecessárias, duplicadas ou abandonadas.
6. Utilize versões estáveis e compatíveis entre si.

Se alguma biblioteca não atender aos requisitos, procure uma alternativa tecnicamente adequada e documente a decisão.

### 4.1. Arquitetura

Adote uma arquitetura organizada e modular, utilizando uma abordagem simplificada de Clean Architecture, com separação entre dados, regras de negócio e apresentação.

Organize o projeto por funcionalidades.

Estrutura inicial sugerida:

```text
livro/
├── android/
├── linux/
├── assets/
│
├── lib/
│   ├── app/
│   │   ├── app.dart
│   │   ├── router/
│   │   └── theme/
│   │
│   ├── core/
│   │   ├── constants/
│   │   ├── errors/
│   │   ├── utils/
│   │   └── services/
│   │
│   ├── features/
│   │   ├── home/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   │
│   │   ├── library/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   │
│   │   ├── reader/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   │
│   │   ├── themes/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   ├── presentation/
│   │   │   └── theme_definitions/
│   │   │
│   │   └── settings/
│   │       ├── data/
│   │       ├── domain/
│   │       └── presentation/
│   │
│   └── main.dart
│
├── test/
├── pubspec.yaml
└── README.md
```

A estrutura poderá ser ajustada conforme as necessidades reais do projeto, desde que mantenha a organização e a separação de responsabilidades.

Não crie camadas, abstrações ou arquivos sem necessidade. Priorize uma arquitetura simples, organizada e de fácil manutenção.

---

# FASE 1 — ESTRUTURA FUNCIONAL

## 5. INTERFACE E NAVEGAÇÃO

Desenvolva uma interface moderna, intuitiva, organizada e responsiva.

A navegação principal deverá possuir quatro seções:

1. Início.
2. Minha biblioteca.
3. Temas.
4. Configurações.

A navegação deverá adaptar sua apresentação conforme o dispositivo.

Em celulares, utilize preferencialmente uma barra de navegação inferior.

Em computadores, utilize uma navegação lateral ou outra disposição que aproveite melhor o espaço.

### 5.1. Página inicial

A página inicial deverá apresentar:

- Saudação ou mensagem de boas-vindas.
- Seção de livros recentes.
- Opção para continuar a última leitura.
- Acesso rápido à biblioteca.
- Informações sobre o progresso dos livros.
- Atalhos para funcionalidades importantes.

A tela deverá ser agradável e não ficar excessivamente carregada.

### 5.2. Minha biblioteca

Essa será a principal área de gerenciamento dos livros.

Deverá permitir:

- Importar arquivos PDF.
- Visualizar os livros importados.
- Exibir as capas.
- Exibir títulos e informações básicas.
- Exibir o progresso de leitura.
- Abrir livros diretamente no leitor.
- Pesquisar livros pelo título.
- Organizar a coleção.
- Remover livros da biblioteca.

A biblioteca deverá possuir estados visuais adequados para quando estiver vazia, carregando arquivos ou apresentando algum erro.

### 5.3. Importação de PDFs

Implemente um sistema confiável de importação.

Ao selecionar um documento:

1. Valide se o arquivo é realmente um PDF.
2. Verifique se pode ser acessado e lido.
3. Copie o arquivo para o armazenamento privado do aplicativo.
4. Registre as informações do livro no banco de dados.
5. Tente extrair informações básicas do documento.
6. Gere uma capa a partir da primeira página, quando possível.
7. Atualize a biblioteca automaticamente.

Não dependa permanentemente do caminho original do arquivo selecionado.

O aplicativo deverá manter sua própria cópia no armazenamento privado, evitando que o livro deixe de funcionar caso o arquivo original seja movido ou apagado pelo usuário.

Considere situações como:

- Arquivo inválido.
- PDF corrompido.
- Falta de permissão.
- Arquivo muito grande.
- Falha durante a cópia.
- Falha na geração da capa.
- Livro já importado.

Apresente mensagens claras ao usuário quando ocorrer algum problema.

Uma falha na geração da capa não deverá impedir a importação de um PDF válido.

### 5.4. Capas dos livros

As capas deverão ser geradas preferencialmente a partir da primeira página do PDF.

Caso a extração não seja possível, utilize uma capa alternativa visualmente agradável.

Armazene as capas localmente para evitar processamento desnecessário sempre que a biblioteca for aberta.

Cada livro deverá possuir uma identificação própria, evitando conflitos entre arquivos com nomes iguais.

---

## 6. LEITOR DE PDF

O leitor é uma das funcionalidades mais importantes do aplicativo.

Ele deverá permitir a leitura dos documentos diretamente no aplicativo, sem precisar abrir outros programas.

### 6.1. Modo PDF original

Implemente um modo que preserve a apresentação original do documento.

Esse modo deverá manter:

- Formatação original.
- Imagens.
- Tabelas.
- Gráficos.
- Colunas.
- Diagramação.
- Numeração das páginas.

O usuário deverá poder:

- Avançar e voltar páginas.
- Visualizar a página atual e o total de páginas.
- Navegar pelo documento.
- Utilizar zoom por pinça no celular.
- Utilizar zoom por mouse ou controles no computador.
- Entrar em tela cheia.
- Ocultar ou exibir os controles.
- Continuar a leitura de onde parou.

A renderização deverá ser otimizada para evitar consumo excessivo de memória, especialmente em PDFs grandes.

### 6.2. Modo de leitura adaptada

Implemente também um modo de leitura adaptada, caso seja tecnicamente viável com as bibliotecas disponíveis.

A finalidade é permitir que o texto dos PDFs seja reorganizado para proporcionar uma leitura mais confortável em telas pequenas e grandes.

Esse modo deverá permitir:

- Ajustar tamanho da fonte.
- Ajustar espaçamento entre linhas.
- Ajustar margens.
- Alterar a cor do texto.
- Alterar a cor do fundo.
- Personalizar a aparência da leitura.

**Atenção técnica:**

Um PDF tradicional preserva seu conteúdo como uma página diagramada. Portanto, não é possível simplesmente aumentar a fonte do documento original como se fosse um arquivo EPUB.

O modo adaptado deverá utilizar extração de texto e reorganização do conteúdo.

Considere que documentos com tabelas, colunas, imagens, elementos gráficos ou digitalizações podem apresentar limitações na extração.

Não apresente esse modo como perfeitamente compatível com todos os PDFs.

Se necessário, disponibilize OCR como possibilidade futura, sem comprometer o funcionamento do modo PDF original.

Caso a implementação completa do modo adaptado não seja viável na primeira versão, priorize um leitor original estável e documente a limitação.

### 6.3. Configurações independentes do leitor

As configurações do leitor deverão ser independentes do tema visual geral do aplicativo.

O usuário poderá, por exemplo:

- Utilizar o tema Friends no aplicativo e leitura escura.
- Utilizar Grey's Anatomy no aplicativo e leitura clara.
- Utilizar Once Upon a Time no aplicativo e um fundo personalizado.

A identidade visual geral não deverá sobrescrever automaticamente as preferências de leitura.

---

## 7. SALVAMENTO AUTOMÁTICO DO PROGRESSO

O aplicativo deverá salvar automaticamente o progresso de cada livro.

Armazene:

- Identificação do livro.
- Página atual.
- Total de páginas, quando disponível.
- Posição de leitura ou rolagem, quando aplicável.
- Percentual de conclusão.
- Data da última leitura.

O progresso deverá ser atualizado:

- Durante a leitura, em intervalos adequados.
- Quando o usuário sair do leitor.
- Quando o aplicativo for para segundo plano.
- Quando o usuário fechar o documento.

Ao abrir novamente o livro, o aplicativo deverá restaurar a leitura na posição em que o usuário parou.

Exemplo: se o usuário parar na página 45, ao abrir novamente aquele livro deverá continuar na página 45.

Não salve o progresso apenas na memória temporária.

Utilize o banco de dados local para garantir persistência entre sessões.

Evite gravações excessivas no banco, mas não permita que o usuário perca seu progresso por falta de salvamento.

Cada livro deverá manter seu próprio progresso, sem interferir nos demais.

---

## 8. BANCO DE DADOS LOCAL

Utilize SQLite com Drift para armazenar as informações necessárias.

### 8.1. Livros

Armazene:

- ID.
- Título.
- Nome original do arquivo.
- Caminho da cópia privada.
- Caminho da capa.
- Número de páginas.
- Data de importação.
- Data da última leitura.

### 8.2. Progresso

Armazene:

- ID do livro.
- Página atual.
- Posição de leitura.
- Percentual de conclusão.
- Data da última atualização.

### 8.3. Preferências

Armazene:

- Tema geral selecionado.
- Configurações de leitura.
- Preferências de apresentação.
- Outras configurações necessárias.

O banco deverá possuir operações bem definidas para inserir, consultar, atualizar e remover livros, atualizar o progresso e consultar preferências.

Implemente corretamente as operações de exclusão.

Ao remover um livro, trate também os arquivos associados, sem apagar arquivos que não pertençam ao aplicativo.

Considere migrações de banco de dados para futuras atualizações.

Verifique o funcionamento do armazenamento tanto no Android quanto no Linux.

---

## 9. CONFIGURAÇÕES

Crie uma página de configurações organizada, contendo:

- Preferência de tema visual.
- Preferências de leitura.
- Tamanho da fonte no modo adaptado.
- Espaçamento entre linhas.
- Margens.
- Informações sobre o espaço utilizado.
- Informações sobre o aplicativo.

As configurações deverão ser persistentes e independentes por dispositivo.

---

# SISTEMA DE TEMAS MODULAR

## 10. ARQUITETURA DOS TEMAS

O sistema de temas deverá ser desenvolvido como um módulo independente e expansível.

Não implemente os temas diretamente nas telas por meio de várias condições espalhadas pelo código.

Evite estruturas repetidas como:

```dart
if (theme == 'friends') {
  // ...
} else if (theme == 'greys_anatomy') {
  // ...
}
```

Em vez disso, desenvolva uma estrutura centralizada de temas, com definições próprias e componentes que consumam essas configurações.

### 10.1. Organização sugerida

```text
lib/features/themes/
├── data/
├── domain/
├── presentation/
│
└── theme_definitions/
    ├── friends/
    │   ├── colors.dart
    │   ├── typography.dart
    │   ├── decorations.dart
    │   └── assets/
    │
    ├── greys_anatomy/
    │   ├── colors.dart
    │   ├── typography.dart
    │   ├── decorations.dart
    │   └── assets/
    │
    ├── once_upon_a_time/
    │   ├── colors.dart
    │   ├── typography.dart
    │   ├── decorations.dart
    │   └── assets/
    │
    ├── light/
    │   ├── colors.dart
    │   ├── typography.dart
    │   └── decorations.dart
    │
    └── dark/
        ├── colors.dart
        ├── typography.dart
        └── decorations.dart
```

A estrutura poderá ser ajustada conforme a implementação, mas a separação de cada tema deverá ser mantida.

### 10.2. Configurações de cada tema

Cada tema deverá possuir suas próprias definições para:

- Paleta de cores.
- Fundo principal.
- Fundo secundário.
- Cores de texto.
- Botões.
- Destaques.
- Cartões.
- Tipografia.
- Ícones.
- Elementos decorativos.
- Imagens e ilustrações.
- Aparência dos componentes.

Crie um sistema centralizado de tokens visuais e configurações.

As telas e componentes deverão utilizar esses tokens, sem precisar conhecer os detalhes internos de cada tema.

### 10.3. Registro centralizado

Implemente um registro central de temas.

Cada tema deverá possuir:

- ID único.
- Nome.
- Descrição.
- Identidade visual.
- Paleta de cores.
- Configurações tipográficas.
- Recursos gráficos.
- Informações para exibição na tela de seleção.

O sistema deverá permitir adicionar novos temas futuramente sem precisar modificar individualmente todas as telas do aplicativo.

A inclusão de um novo tema deverá exigir, preferencialmente, apenas a criação de sua definição e o registro no sistema central.

Não implemente temas adicionais além dos cinco definidos neste projeto.

Entretanto, deixe a arquitetura preparada para receber futuramente temas inspirados em outras séries, filmes, livros, jogos e estilos artísticos, além de possíveis temas personalizados pelo usuário.

Essa modularidade não deverá resultar em uma arquitetura excessivamente complexa.

---

# FASE 2 — IDENTIDADE VISUAL E TEMAS PERSONALIZADOS

## 11. TEMAS DISPONÍVEIS

Implemente cinco temas iniciais:

1. Friends.
2. Grey's Anatomy.
3. Once Upon a Time.
4. Claro tradicional.
5. Escuro tradicional.

Os três temas inspirados em séries deverão possuir identidades visuais próprias.

Não basta trocar algumas cores do aplicativo. Cada tema deverá apresentar uma composição visual que remeta claramente à série correspondente.

### 11.1. Tema Friends

Desenvolva uma identidade visual inspirada no universo da série Friends.

Utilize como referências:

- Central Perk.
- Sofá laranja.
- Moldura amarela da porta.
- Apartamentos dos personagens.
- Cafeteria.
- Cenários e objetos característicos.
- Atmosfera descontraída e acolhedora.

A identidade visual deverá transmitir uma sensação aconchegante, divertida e nostálgica.

Utilize uma paleta inspirada nos cenários, objetos e elementos visuais da série.

Não transforme o aplicativo em uma simples tela laranja ou em uma reprodução de pôsteres.

Crie elementos gráficos próprios que transmitam a identidade de Friends.

### 11.2. Tema Grey's Anatomy

Desenvolva uma identidade visual inspirada no universo de Grey's Anatomy.

Utilize como referências:

- Grey Sloan Memorial Hospital.
- Uniformes cirúrgicos.
- Centro cirúrgico.
- Ambientes hospitalares.
- Elementos médicos.
- Equipamentos e objetos relacionados à medicina.
- Paleta de azuis, verdes e tons neutros.

A identidade deverá transmitir elegância, modernidade e sofisticação.

Evite um visual excessivamente clínico ou frio.

O tema deverá ser visualmente agradável e adequado para um aplicativo de leitura.

### 11.3. Tema Once Upon a Time

Desenvolva uma identidade visual inspirada no universo de Once Upon a Time.

Utilize como referências:

- Storybrooke.
- Floresta Encantada.
- Livros de contos de fadas.
- Magia.
- Elementos medievais.
- Castelos.
- Florestas.
- Objetos mágicos.
- Elementos visuais associados aos contos de fadas.

A identidade deverá transmitir uma atmosfera mágica, misteriosa e elegante.

Explore referências como:

- Livros antigos.
- Florestas encantadas.
- Detalhes dourados.
- Texturas de papel.
- Elementos ornamentais.
- Elementos medievais.

O resultado deverá ter uma identidade visual própria, não apenas um fundo escuro com alguns detalhes dourados.

### 11.4. Tema claro tradicional

Desenvolva um tema claro convencional, com:

- Fundo claro.
- Texto escuro.
- Boa legibilidade.
- Contraste adequado.
- Aparência limpa e organizada.

### 11.5. Tema escuro tradicional

Desenvolva um tema escuro convencional, com:

- Fundo escuro.
- Texto claro.
- Contraste adequado.
- Destaques visuais equilibrados.
- Conforto para utilização em ambientes com pouca iluminação.

---

## 12. PESQUISA DE REFERÊNCIAS VISUAIS

Antes de implementar os três temas inspirados em séries, realize uma pesquisa na internet.

Não desenvolva as identidades visuais apenas com base em suposições.

Pesquise referências públicas relacionadas a:

- Cenários.
- Objetos.
- Paletas de cores.
- Elementos decorativos.
- Identidade visual.
- Atmosfera.
- Materiais promocionais.
- Imagens de ambientes e objetos característicos.

Utilize referências visuais de cada série para compreender sua identidade.

A pesquisa deverá servir como base para a criação de elementos gráficos originais.

### Direitos autorais

Não copie diretamente pôsteres, logotipos, artes promocionais ou materiais protegidos.

Não utilize imagens protegidas como se fossem elementos gráficos originais do aplicativo.

Crie ilustrações, texturas, padrões, decorações e composições próprias, inspiradas na atmosfera e nos elementos visuais das séries.

Sempre que possível, utilize recursos gráficos originais ou licenciados adequadamente.

Documente brevemente as referências utilizadas e as decisões visuais adotadas.

---

## 13. TELA DE SELEÇÃO DE TEMAS

Crie uma página específica para selecionar os temas.

Essa tela deverá apresentar os cinco temas disponíveis.

Cada tema deverá possuir:

- Nome.
- Imagem ou ilustração representativa.
- Pequena descrição.
- Prévia da paleta de cores.
- Indicação do tema atualmente selecionado.

A apresentação deverá ser visualmente atraente e organizada.

### 13.1. Pré-visualização

Antes de aplicar um tema, permita que o usuário visualize como o aplicativo ficará.

A prévia deverá demonstrar elementos reais da interface, como:

- Página inicial.
- Biblioteca.
- Cartões de livros.
- Barra de navegação.
- Botões.
- Cabeçalhos.
- Elementos decorativos.

Não apresente apenas uma amostra de cores.

O usuário deverá conseguir entender como o tema altera a aparência geral do aplicativo.

### 13.2. Aplicação do tema

Ao confirmar a seleção:

- A aparência geral deverá ser atualizada.
- Todas as telas compatíveis deverão utilizar o novo tema.
- A preferência deverá ser salva localmente.
- O tema deverá continuar selecionado ao fechar e abrir o aplicativo.
- A troca deverá ocorrer sem reiniciar o aplicativo, sempre que possível.

### 13.3. Aplicação global

Os temas deverão afetar de maneira consistente:

- Página inicial.
- Biblioteca.
- Barra de navegação.
- Cabeçalhos.
- Botões.
- Cartões.
- Ícones.
- Configurações.
- Elementos decorativos.

Não deixe algumas telas com o tema novo e outras com a aparência antiga.

### 13.4. Independência das configurações do leitor

Mesmo quando o usuário selecionar um tema personalizado, as configurações de leitura deverão continuar independentes.

O tema Friends, por exemplo, poderá alterar a aparência do aplicativo, mas não deverá obrigar o usuário a ler com fundo laranja.

O mesmo deverá ocorrer com Grey's Anatomy e Once Upon a Time.

---

## 14. RECURSOS GRÁFICOS E FUNCIONAMENTO OFFLINE

O aplicativo deverá funcionar sem depender de conexão com a internet para suas funcionalidades principais.

Os temas deverão possuir seus recursos gráficos essenciais armazenados localmente.

Não dependa de imagens carregadas de sites externos para montar a interface.

Após a instalação, os temas deverão continuar funcionando offline.

Otimize imagens, ilustrações e texturas para evitar que o aplicativo fique excessivamente pesado.

---

# QUALIDADE, SEGURANÇA E PREVENÇÃO DE ERROS

## 15. REGRAS OBRIGATÓRIAS DE DESENVOLVIMENTO

A qualidade e a estabilidade do projeto são prioridades.

Não desenvolva o aplicativo de maneira apressada, criando telas apenas para aparentar que as funcionalidades estão prontas.

Implemente cada funcionalidade de verdade.

### 15.1. Análise antes da implementação

Antes de escrever código:

1. Analise o ambiente de desenvolvimento.
2. Verifique a distribuição e a versão do Linux.
3. Verifique a versão do Flutter.
4. Verifique a versão do Dart.
5. Verifique se o Android SDK está configurado.
6. Verifique se o ambiente consegue compilar aplicativos Android.
7. Verifique se o ambiente possui as ferramentas necessárias para compilar aplicativos desktop Linux.
8. Verifique as dependências disponíveis.
9. Planeje a estrutura do projeto.
10. Identifique possíveis incompatibilidades.

Não presuma que ferramentas ou dependências estão instaladas.

Se alguma ferramenta estiver ausente, informe o problema e procure uma solução adequada antes de prosseguir.

Não execute comandos destrutivos no sistema operacional.

Não altere configurações globais do Linux sem necessidade e sem informar o usuário.

### 15.2. Implementação incremental

Não crie todo o aplicativo de uma só vez sem verificar o funcionamento das partes.

Desenvolva por etapas.

Após cada etapa importante:

- Analise o código produzido.
- Verifique imports.
- Verifique tipos.
- Verifique referências entre arquivos.
- Verifique dependências.
- Execute as verificações disponíveis.
- Corrija os erros encontrados.
- Só então avance.

Evite criar muitos arquivos simultaneamente sem verificar se estão integrados corretamente.

### 15.3. Código limpo e organizado

Evite:

- Código duplicado.
- Funções excessivamente grandes.
- Classes com muitas responsabilidades.
- Imports não utilizados.
- Dependências desnecessárias.
- Variáveis sem utilização.
- Referências inexistentes.
- Código temporário esquecido.
- Componentes duplicados.
- Condições espalhadas para controlar os temas.
- Soluções improvisadas que prejudiquem a manutenção.

Utilize nomes claros e consistentes.

Comente o código quando isso realmente ajudar a compreender decisões ou comportamentos importantes.

### 15.4. Tratamento de erros

Implemente tratamento de erros nas operações importantes, principalmente:

- Importação de PDFs.
- Acesso aos arquivos.
- Cópia dos documentos.
- Geração de capas.
- Leitura dos PDFs.
- Salvamento do progresso.
- Operações no banco de dados.
- Carregamento de configurações.
- Alteração de temas.

Não deixe erros importantes passarem silenciosamente.

Apresente mensagens compreensíveis ao usuário e registre informações técnicas úteis para diagnóstico.

Não exponha informações sensíveis ou caminhos internos desnecessários nas mensagens apresentadas.

### 15.5. Preservação do código validado

Não reescreva partes que já estejam funcionando sem uma justificativa técnica.

Ao corrigir um problema:

- Identifique a causa.
- Modifique o menor conjunto de arquivos necessário.
- Preserve funcionalidades existentes.
- Verifique se a correção não provocou regressões.
- Execute novamente os testes relacionados.

Não remova funcionalidades para contornar erros sem antes procurar uma solução adequada.

Não substitua implementações funcionais por versões simplificadas apenas para fazer o projeto compilar.

### 15.6. Segurança e armazenamento

Trate os arquivos importados como dados externos não confiáveis.

Valide os documentos antes de processá-los.

Evite operações destrutivas sem necessidade.

Não apague arquivos externos ao aplicativo.

Garanta que as operações de importação, remoção e atualização não deixem registros inconsistentes no banco de dados.

### 15.7. Desempenho

Considere que o aplicativo poderá trabalhar com muitos livros e documentos grandes.

Evite carregar todos os PDFs integralmente na memória.

Utilize renderização sob demanda, cache de capas e estratégias adequadas de carregamento.

Evite travamentos durante importação, geração de capas e navegação entre páginas.

### 15.8. Compatibilidade entre plataformas

Teste separadamente Android e Linux.

Não considere que uma funcionalidade funciona nas duas plataformas apenas porque funciona em uma delas.

Verifique:

- Importação de arquivos.
- Diretórios de armazenamento.
- Banco de dados.
- Renderização de PDFs.
- Navegação.
- Redimensionamento da interface.
- Controles de mouse, teclado e toque.
- Persistência de dados.

Se houver diferenças técnicas entre as plataformas, implemente adaptações específicas sem duplicar desnecessariamente a lógica de negócio.

---

## 16. TESTES OBRIGATÓRIOS

Não considere uma funcionalidade concluída apenas porque o código foi escrito.

Execute testes e verificações reais.

### 16.1. Testes da biblioteca

- Importar um PDF válido.
- Importar mais de um PDF.
- Visualizar livros importados.
- Pesquisar livros.
- Abrir um livro.
- Remover um livro.
- Verificar se a remoção também trata corretamente os arquivos privados.
- Fechar e reabrir o aplicativo e verificar se os livros continuam disponíveis.

### 16.2. Testes de PDF

- Abrir um PDF pequeno.
- Abrir um PDF grande.
- Abrir um documento com imagens.
- Abrir um documento com tabelas.
- Verificar navegação entre páginas.
- Verificar zoom.
- Testar arquivos inválidos ou corrompidos.
- Verificar o comportamento quando a geração da capa falhar.

### 16.3. Testes de progresso

- Abrir um livro.
- Avançar algumas páginas.
- Sair do leitor.
- Fechar o aplicativo.
- Abrir novamente.
- Verificar se o progresso foi restaurado corretamente.

Repita o teste com diferentes livros para garantir que cada documento mantém seu próprio progresso.

### 16.4. Testes de banco de dados

- Inserção.
- Consulta.
- Atualização.
- Remoção.
- Persistência.
- Recuperação após reinicialização.

### 16.5. Testes de temas

- Alternar entre claro e escuro.
- Alternar entre os cinco temas.
- Verificar se a preferência é persistida.
- Verificar se todas as telas respeitam o tema.
- Verificar se a troca não causa erros visuais.
- Verificar se o leitor mantém suas próprias configurações.

### 16.6. Testes de interface

- Verificar diferentes tamanhos de tela.
- Verificar textos longos.
- Verificar estados vazios.
- Verificar carregamentos.
- Verificar mensagens de erro.
- Verificar acessibilidade e legibilidade.
- Redimensionar a janela no Linux.
- Verificar a interface em diferentes resoluções.

### 16.7. Testes multiplataforma

Execute os testes em Android e Linux sempre que o ambiente permitir.

Não declare compatibilidade com uma plataforma sem ter realizado pelo menos a compilação e as verificações correspondentes.

Se não houver dispositivo Android ou ambiente de execução disponível para teste real, informe essa limitação.

---

# CONTROLE DAS DUAS FASES

## 17. CONCLUSÃO DA FASE 1

A Fase 1 só poderá ser considerada concluída quando:

- O projeto estiver organizado.
- O aplicativo compilar para Android.
- O aplicativo compilar para Linux.
- A navegação funcionar.
- A biblioteca funcionar.
- A importação de PDFs funcionar.
- Os arquivos forem armazenados corretamente.
- As capas forem geradas ou substituídas por alternativas.
- O leitor PDF original funcionar.
- O progresso for salvo e restaurado.
- O banco de dados persistir corretamente.
- As configurações forem armazenadas.
- Os temas claro e escuro convencionais funcionarem.
- Os testes principais forem executados.
- Os erros encontrados forem corrigidos ou devidamente documentados.

Não comece a Fase 2 antes de cumprir esses requisitos.

Se algum requisito não puder ser concluído, informe exatamente qual é o problema, sua causa e o que falta para resolvê-lo.

Não declare a Fase 1 concluída se houver funcionalidades essenciais quebradas.

## 18. CONCLUSÃO DA FASE 2

Após a validação da Fase 1:

1. Realize a pesquisa visual das séries.
2. Defina a identidade de cada tema.
3. Implemente os temas de maneira modular.
4. Desenvolva a tela de seleção.
5. Implemente a pré-visualização.
6. Garanta a aplicação global dos temas.
7. Preserve a independência das configurações do leitor.
8. Otimize os recursos gráficos.
9. Execute testes de todos os temas.
10. Corrija problemas visuais e funcionais.
11. Verifique o funcionamento dos temas em Android e Linux.

A Fase 2 deverá preservar integralmente as funcionalidades validadas na Fase 1.

Não sacrifique a estabilidade do aplicativo para adicionar elementos visuais.

---

## 19. FLUXO DE TRABALHO OBRIGATÓRIO

Trabalhe de maneira organizada e mantenha o usuário informado.

### Antes de implementar

- Analise o projeto.
- Verifique o ambiente.
- Apresente um planejamento das etapas.
- Identifique dependências e possíveis riscos.
- Explique brevemente a arquitetura escolhida.
- Apresente como pretende garantir a compatibilidade com Android e Linux.

### Durante o desenvolvimento

- Trabalhe em etapas pequenas e verificáveis.
- Informe quais funcionalidades foram implementadas.
- Informe quais testes foram executados.
- Informe quais problemas foram encontrados.
- Não esconda erros.
- Não declare testes como aprovados sem executá-los.
- Não invente resultados de testes.
- Não avance sobre problemas críticos ainda não resolvidos.

### Se encontrar uma dificuldade técnica

1. Investigue a causa.
2. Consulte a documentação oficial.
3. Avalie alternativas.
4. Escolha a solução mais estável.
5. Implemente a correção.
6. Teste novamente.

Se uma funcionalidade não puder ser implementada corretamente, explique a limitação em vez de criar uma implementação falsa ou incompleta.

---

## 20. VERIFICAÇÕES E COMPILAÇÕES

Ao terminar cada fase, execute as verificações disponíveis.

Primeiro, execute:

```bash
flutter pub get
flutter analyze
flutter test
```

Execute também as compilações:

**Android:**

```bash
flutter build apk --debug
```

**Linux:**

```bash
flutter build linux
```

Antes de compilar para Linux, verifique se as ferramentas de desenvolvimento desktop necessárias estão instaladas, incluindo as dependências de compilação exigidas pelo Flutter.

Se alguma ferramenta estiver ausente, informe o que falta e apresente as instruções adequadas para instalá-la na distribuição Linux identificada.

Não instale pacotes ou altere configurações do sistema sem informar o usuário.

Se houver testes específicos, execute-os também.

Corrija os erros e avisos relevantes encontrados.

Não considere o projeto validado apenas porque `flutter pub get` foi executado com sucesso.

A compilação, análise estática, testes e funcionamento das funcionalidades precisam ser considerados separadamente.

Se algum comando não puder ser executado por falta de ferramentas ou configuração do ambiente, informe isso claramente.

---

## 21. ENTREGA FINAL

Ao concluir o projeto, apresente um relatório contendo:

1. Funcionalidades implementadas.
2. Tecnologias utilizadas.
3. Estrutura da arquitetura.
4. Organização dos módulos.
5. Funcionamento do sistema de temas.
6. Compatibilidade com Android e Linux.
7. Testes realizados e seus resultados.
8. Problemas encontrados e como foram resolvidos.
9. Limitações conhecidas.
10. Instruções para executar o projeto.
11. Instruções para gerar uma versão APK.
12. Instruções para gerar uma versão desktop Linux.

Se o ambiente permitir, gere também:

- APK para instalação e teste no Android.
- Versão desktop para Linux, com executável e arquivos necessários para execução.

Para Linux, disponibilize a pasta de distribuição com o executável e suas dependências necessárias.

Não informe que os arquivos foram gerados se as respectivas compilações não tiverem sido concluídas com sucesso.

O código-fonte deverá permanecer organizado e funcional dentro da pasta `livro`.

---

## 22. INSTRUÇÃO FINAL

A prioridade deste projeto é construir um aplicativo realmente funcional, estável, organizado e agradável de utilizar.

Não priorize velocidade de implementação em detrimento da qualidade.

Não crie apenas uma demonstração visual.

Não utilize dados fictícios para simular funcionalidades que ainda não foram implementadas.

Não deixe botões sem funcionamento.

Não deixe telas incompletas apresentadas como se estivessem prontas.

Não ignore erros de compilação, análise ou execução.

Não modifique funcionalidades já validadas sem necessidade.

Antes de finalizar qualquer etapa, verifique se o que foi desenvolvido realmente atende ao que foi solicitado.

Seja criterioso com a arquitetura, as dependências, a persistência dos dados, o desempenho e a experiência do usuário.

### IMPORTANTE SOBRE A EXECUÇÃO

Neste primeiro momento, não implemente o aplicativo inteiro.

Comece analisando o ambiente e o diretório atual.

Em seguida:

1. Verifique a distribuição e a versão do Linux.
2. Verifique a configuração do Flutter e do Dart.
3. Verifique a possibilidade de compilar para Android.
4. Verifique a possibilidade de executar e compilar para Linux desktop.
5. Apresente a arquitetura proposta.
6. Apresente o planejamento detalhado da Fase 1.
7. Identifique possíveis limitações técnicas e dependências.
8. Aguarde minha aprovação do planejamento antes de iniciar a implementação.

Após minha aprovação, desenvolva a Fase 1 por etapas, verificando cada parte antes de avançar.

Somente depois que a Fase 1 estiver concluída e validada, avance para a Fase 2.

**O objetivo final é entregar um único aplicativo multiplataforma de biblioteca digital e leitura de PDFs, completo, confiável, expansível e com uma identidade visual bem desenvolvida, funcionando tanto em celulares Android quanto em computadores Linux.**
