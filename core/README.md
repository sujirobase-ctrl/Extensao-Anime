# Núcleo Java

O pacote `java/eu/kanade/tachiyomi/animeextension/pt/tomatobr` contém a reconstrução em Java do núcleo antes distribuído em 42 arquivos Smali. As classes internas e callbacks agora são expressos no código Java. Não é o código-fonte original recuperado com fidelidade textual, mas uma implementação compilável reconstruída e verificada.

- `TomatoBR` implementa a fonte, detalhes, episódios, vídeos e preferências.
- `TitleMatcher` e `TomatoSearch` tratam correspondência e pesquisa.
- `TomatoAudio` organiza áudio e edições.
- `TomatoFeed` e `TomatoCache` tratam catálogo e cache.
- `TomatoTransport` concentra requisições e respostas JSON.
- `TomatoLogin`, `TomatoLoginProtocol` e `TomatoSession` tratam formulário, CAPTCHA, protocolo e sessão.
- `TomatoEpisodeRows` filtra linhas inválidas e repetidas sem perder episódios durante a paginação.

`TomatoPlus`, na raiz, estende `TomatoBR`. As classes adicionais de títulos, edições, calendário e integração visual também permanecem na raiz.

O build compila todos esses arquivos com javac e converte as classes para DEX com D8. Os stubs da API e as dependências Maven são usados somente na compilação. Não há núcleo binário de entrada nem montagem de Smali.

Ao editar a paginação, preserve o avanço de uma linha por episódio, a deduplicação por ID e a ordem final. `python test.py` inclui verificações para páginas completas de 25 entradas e duplicatas entre páginas.

Consulte os avisos de terceiros e o relatório de validação na raiz e em `build-support`.
