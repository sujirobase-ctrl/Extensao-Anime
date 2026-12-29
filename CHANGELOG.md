# Tomato_V2 (14.2022)

- Migra autenticação para a API v3 do Tomato: login/refresh com `refresh_token` e `device_model`, renovação automática sem `proof` nativo e sessão salva em JSON nas preferências locais.
- Migra episódios para `/v3/seasons/{id}/episodes` (paginação por `offset`/`limit`) e streams para `/v3/episodes/{id}/stream`.
- Adiciona compatibilidade com a API nova de fontes Aniyomi usada por Anikku, Animiru e Dartotsu: `seasonListRequest`/`seasonListParse`, `episodeVideoParse` e `videoUrlParse`.
- No Dartotsu, adiciona uma preferência de login própria e abre o diálogo do Tomato no Activity hospedeiro.
- Em respostas 5xx de catálogo/busca/ficha/episódios, tenta novamente com espera limitada (até 5 tentativas; esperas de 500, 1000, 2000 e 3000 ms) e mantém cache público em memória (15 min) e em disco (até 24 h).
- Usa a busca (`/v2/content/search`, consulta "a") como catálogo alternativo quando o feed continua em 5xx.
- Popular passa a usar os grupos "Em alta" e "Novos episódios" (até 40 itens), ignorando falha individual de ficha; Latest usa "Novos episódios".
- Envia `Connection: close` e `Accept-Encoding: identity` nas requisições para evitar reuso de conexão problemática.
- Melhora mensagens de erro de login e da API sem expor texto bruto, token ou senha.
- Corrige o nome de versão exigido pelos carregadores Anikku, Animiru e Dartotsu (`versionName=14.2022`, `versionCode=2022`); o build usa a versão do manifesto no nome dos APKs.
- Publicada com nova chave de assinatura (`CN=Extension Compatibility Lab`); instalações da V1 precisam ser desinstaladas antes.
- Assets publicados: `Tomato_V2.apk` e `Tomato_V2-source.zip` (padrão `Tomato_VX`).
- 196 verificações JVM aprovadas (34 títulos + 46 edições + 18 sem índices + 98 núcleo). Validado em Anikku 0.2.1, Animiru 0.20.1.2, Dartotsu 1.2.2 e Dantotsu 3.2.2 em Android 12 (API 32).

# Tomato_V1 (Outdated)

Atualização do núcleo para Java, mantendo o nome público V1 e a assinatura anterior, com versionCode 2021.

- Núcleo recuperado convertido de 42 arquivos Smali para 11 fontes Java, incluindo um helper de paginação.
- Compilação integral com javac e D8, sem APK original, Smali ou Apktool.
- Dependências de compilação e testes fixadas por SHA-256.
- 127 verificações JVM aprovadas, 67 comparações com o núcleo anterior e seis comparações de catálogos reais sem diferenças nos casos testados.
- Reprodução conferida no Dantotsu em episódios e filme, nos grupos dublado e legendado. Sessão anterior preservada.

Mantém reconhecimento de nomes e edições, separação de áudio, correção de estado da sessão e atualização visual do seletor. Novo login completo com CAPTCHA não foi repetido naquela validação.

Credenciais, sessões, chaves privadas, capturas e registros privados não são publicados. Consulte o relatório de validação para os casos e limites.
