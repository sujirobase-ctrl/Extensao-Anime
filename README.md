# Tomato BR Plus

Extensão de anime para Aniyomi e aplicativos compatíveis, com validação no Dantotsu 3.2.2 em Android 15. Publicação V1, baseada na versão funcional 14.2020.

O APK está na [release V1](https://github.com/sujirobase-ctrl/Extensao-Anime/releases/tag/V1). Ele mantém a assinatura das versões locais anteriores. O aplicativo pode solicitar confiança na extensão.

A fonte organiza grupos dublados e legendados, temporadas, partes, arcos, OVAs e filmes. A identificação combina índices locais com consultas públicas ao AniList para títulos desconhecidos. O preenchimento de datas usa datas de exibição, quando disponíveis. O login e o desafio CAPTCHA são realizados pelo usuário no fluxo da fonte.

A versão 14.2020 sincroniza o texto do seletor de temporada ao trocar Dublado e Legendado no Dantotsu. Essa integração depende dos componentes internos do Dantotsu 3.2.2 e de Android 10 ou superior. Sem os componentes esperados, conserva o comportamento padrão.

A consulta ao AniList envia o título pesquisado ou ID público da obra e guarda metadados no dispositivo. As credenciais do Tomato não são usadas nessa consulta. A disponibilidade de títulos, áudios e vídeos depende da fonte.

Este repositório contém o código necessário para compilar a extensão sem o APK original. As funcionalidades adicionais estão em Java na raiz. O núcleo recuperado está em 42 arquivos Smali editáveis na pasta core/smali. Smali é a representação textual do bytecode Android. O build monta esse código diretamente e o combina com as classes Java, sem decodificar ou extrair classes de um APK. Consulte core/README.md para a organização do núcleo.

**Compilação no Windows**

Requer Python 3, JDK 21, Android platform 35, Android build-tools e o JAR oficial do Apktool 3.0.3. O JAR é utilizado como biblioteca do compilador Smali e pode ser obtido na [release oficial do Apktool 3.0.3](https://github.com/iBotPeaches/Apktool/releases/tag/v3.0.3). Não é necessário um APK pré-compilado, um DEX de entrada nem o aplicativo Tomato original. A pasta local tools é ignorada pelo Git.

    python build.py --build-tools "$env:ANDROID_SDK_ROOT\build-tools\35.0.0" --android-jar "$env:ANDROID_SDK_ROOT\platforms\android-35\android.jar" --apktool .\tools\apktool.jar

Sem keystore, o comando gera um APK sem assinatura. Para assinar, acrescente --keystore e --key-alias e defina APK_STORE_PASSWORD no ambiente. A senha é lida pelo mecanismo de ambiente do apksigner. A chave das releases não é distribuída. Outra assinatura não atualiza diretamente a instalação da release.

SHA-256 exigido para Apktool 3.0.3

    dbf930b076c6b9be08d57c449cacefc3bdd6b71ebd59b3066fc0e1f5b14f9423

O projeto também foi compilado em uma pasta limpa contendo somente os arquivos do Git, sem APK nem DEX de entrada. O DEX produzido a partir do código completo foi comparado com o da V1 anterior e permaneceu byte a byte idêntico.

**Testes e limites**

Os testes locais cobrem normalização e identificação de títulos e edições. Foram aprovadas 98 verificações na validação. Execute os testes em tests a partir da raiz, com org.json 20240303 no classpath para LiveTest.

No Dantotsu foram testadas trocas consecutivas entre Dublado, Legendado e All Seasons em Chainsaw Man e Kusuriya no Hitorigoto. A reprodução de vários títulos foi validada na versão 14.2019. A validação específica da 14.2020 concentrou-se na atualização visual do seletor.

Metadados ambíguos, alterações na API e indisponibilidade da fonte podem exigir seleção manual. Não é garantida correspondência para todos os títulos. A identificação dinâmica depende de um serviço externo ou dos dados guardados.

Os índices derivados de Anime Offline Database estão sob ODbL 1.0. Consulte LICENSE-data.txt e THIRD_PARTY_NOTICES.md. Esta publicação não atribui uma nova licença ao APK original ou a componentes de terceiros.

O nome de versão do APK é V1. A versão da API de extensão é declarada explicitamente no manifesto, como 14 para anime ou 1.4 para mangá, mantendo os códigos de atualização anteriores. Essa declaração foi conferida no carregador do Dantotsu 3.2.2. Outros clientes que dependam exclusivamente do prefixo numérico do nome de versão podem precisar de adaptação.
