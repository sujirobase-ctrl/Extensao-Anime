# Tomato BR Plus

Extensão de anime para Aniyomi e aplicativos compatíveis, com suporte à API v3 do Tomato.

## Downloads

- **[Tomato_V2](https://github.com/sujirobase-ctrl/Extensao-Anime/releases/tag/Tomato_V2)** — versão atual. `versionName=14.2022`, `versionCode=2022`. Arquivos: `Tomato_V2.apk` e `Tomato_V2-source.zip`.
- **[Tomato_V1 (Outdated)](https://github.com/sujirobase-ctrl/Extensao-Anime/releases/tag/V1)** — publicação anterior (`V1` / 2021). Não carrega em Anikku, Animiru e Dartotsu por causa do nome de versão e usa a API antiga do Tomato.

O Tomato_V2 usa uma chave de assinatura nova (`CN=Extension Compatibility Lab`), diferente da V1 (`CN=Tomato local debug`). Se você tem a V1 instalada, desinstale-a antes de instalar a V2. O pacote e o ID da fonte não mudam.

## O que o Tomato_V2 adapta

- Login e renovação v3 (`POST /v3/auth/login`, `POST /v3/auth/refresh`) com `refresh_token`, `device_model` e access token JWT. A renovação não exige o `proof` nativo. A sessão fica em JSON nas preferências locais do aplicativo e é renovada automaticamente perto de expirar ou após 401/403.
- Temporadas em `/v3/seasons/{id}/episodes` (paginação por `offset`/`limit`) e streams em `/v3/episodes/{id}/stream`.
- Compatibilidade com a API nova de fontes Aniyomi usada por Anikku, Animiru e Dartotsu: `seasonListRequest`/`seasonListParse`, `episodeVideoParse` e `videoUrlParse`, além dos métodos antigos. No Dartotsu, o login fica em **Entrar no Tomato → Abrir login**.
- Quando o Tomato responde 5xx em catálogo, busca, ficha ou episódios, a extensão tenta novamente com espera limitada (até 5 tentativas, 6,5 s no total). Respostas públicas de feed, busca e ficha ficam em cache em memória (15 min) e em disco (até 24 h). Se o feed continuar indisponível, a fonte monta um catálogo alternativo com a busca (`/v2/content/search`).
- O catálogo inicial (Popular) usa os grupos "Em alta" e "Novos episódios" (até 40 itens, normalmente ~23), evitando dezenas de fichas extras; uma ficha individual que falhe é ignorada sem derrubar a lista. "Latest" usa apenas "Novos episódios".
- Recursos anteriores preservados: separação de áudio dublado/legendado, temporadas, arcos, partes, OVAs e filmes, identificação de títulos/edições, consulta ao AniList e ajuste visual de temporadas específico do Dantotsu.

## Compatibilidade validada (emulador Android 12, API 32)

- **Anikku 0.2.1:** feed, busca, ficha, episódios e player; renovação automática da sessão.
- **Animiru 0.20.1.2:** feed, busca, ficha, episódios e player; a fonte aparece depois de habilitar Português (Brasil) no filtro de fontes do aplicativo.
- **Dartotsu 1.2.2 (serviço Extensions):** busca, ficha, episódios por áudio, seleção de servidor e player; diálogo de login aberto a partir das configurações da extensão.
- **Dantotsu 3.2.2:** ficha, episódios, servidores 1080p/720p e player; renovação automática da sessão.
- **Testes JVM (`python test.py`):** 34 verificações de títulos, 46 de edições, 18 sem índices locais e 98 do núcleo (196 no total).

O Tomato pode devolver HTTP 500 de forma intermitente (instabilidade do próprio serviço, observada em janelas curtas). Com retentativas, cache e catálogo alternativo a fonte costuma se recuperar sozinha; se a instabilidade persistir, aparece `Tomato temporariamente indisponível...` e basta tocar em **Retry**.

O login e o hCaptcha são feitos pelo usuário no próprio aparelho. Credenciais, sessões, keystores e chaves privadas não são publicados.

## Compilação no Windows

Requer Python 3, JDK 21, Android platform 36 e Android build-tools 36 (testado com `36.0.0` e `android-36`). O build baixa dependências de compilação do Maven Central, verificando os SHA-256 fixados em `build-support/dependencies.json`. Elas são fornecidas pelo aplicativo hospedeiro em execução e não são empacotadas na extensão.

```powershell
python build.py --build-tools "$env:ANDROID_SDK_ROOT\build-tools\36.0.0" --android-jar "$env:ANDROID_SDK_ROOT\platforms\android-36\android.jar"
```

Sem keystore, o resultado é `Tomato-BR-Plus-14.2022-unsigned.apk`. Para assinar, acrescente `--keystore` e `--key-alias` e defina `APK_STORE_PASSWORD` no ambiente; o resultado é `Tomato-BR-Plus-14.2022.apk`. O APK assinado é publicado na release como `Tomato_V2.apk` (padrão `Tomato_VX`, com X = número da versão da release) e o zip do código-fonte como `Tomato_V2-source.zip`. A chave privada da release não é distribuída. Outra assinatura não atualiza diretamente uma instalação assinada com a chave anterior.

```powershell
python test.py
```

O comando baixa a dependência de testes org.json com checksum fixado. A [validação da migração](build-support/VALIDATION.md) registra as comparações históricas com o núcleo anterior.

## Versão e limites

Esta é a versão `14.2022` (`versionCode` 2022) com API de extensão 14 declarada no manifesto. Todo o código executável está em Java: o núcleo recuperado está em `core/java` e as funcionalidades adicionais nos arquivos Java da raiz. Consulte [a organização do núcleo](core/README.md).

A consulta ao AniList envia o título pesquisado ou ID público da obra e guarda metadados no dispositivo. Credenciais Tomato não são usadas nessa consulta. Metadados ambíguos, alterações na API e indisponibilidade da fonte podem exigir seleção manual; não há garantia de correspondência para todos os títulos.

Os índices derivados de Anime Offline Database estão sob ODbL 1.0. Consulte `LICENSE-data.txt` e [os avisos de terceiros](THIRD_PARTY_NOTICES.md). Esta publicação não atribui uma nova licença à implementação de referência ou a componentes de terceiros.
