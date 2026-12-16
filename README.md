# Tomato BR Plus

Extensão de anime para Aniyomi e aplicativos compatíveis, validada no Dantotsu 3.2.2 em Android 15. O APK está na [release V1](https://github.com/sujirobase-ctrl/Extensao-Anime/releases/tag/V1). Mantém a assinatura das versões locais anteriores. O aplicativo pode solicitar confiança na extensão.

A fonte organiza áudio dublado e legendado, temporadas, partes, arcos, OVAs e filmes. A identificação combina índices locais com consultas públicas ao AniList para títulos desconhecidos. O seletor de temporada acompanha a troca de áudio no Dantotsu 3.2.2. Essa integração depende de componentes internos do cliente e de Android 10 ou superior, com comportamento padrão como alternativa.

Todo o código executável da extensão está em Java. O núcleo recuperado está em `core/java` e as funcionalidades adicionais estão nos arquivos Java da raiz. O build compila ambos com javac e D8. Não exige APK original, arquivos Smali, DEX de entrada ou Apktool. Consulte [a organização do núcleo](core/README.md).

**Compilação no Windows**

Requer Python 3, JDK 21, Android platform 35 e Android build-tools. O build baixa dependências de compilação do Maven Central, verificando os SHA-256 fixados em `build-support/dependencies.json`. Elas são fornecidas pelo aplicativo hospedeiro em execução e não são empacotadas na extensão.

```powershell
python build.py --build-tools "$env:ANDROID_SDK_ROOT\build-tools\35.0.0" --android-jar "$env:ANDROID_SDK_ROOT\platforms\android-35\android.jar"
```

Sem keystore, o resultado é `Tomato-BR-Plus-V1-unsigned.apk`. Para assinar, acrescente `--keystore` e `--key-alias` e defina `APK_STORE_PASSWORD` no ambiente. A chave privada da release não é distribuída. Outra assinatura não atualiza diretamente uma instalação assinada com a chave da release.

```powershell
python test.py
```

Os 127 testes JVM cobrem títulos, edições, metadados e componentes do núcleo. O comando baixa a dependência de testes org.json com checksum fixado. A [validação da migração](build-support/VALIDATION.md) registra também comparações com o núcleo anterior e testes no Dantotsu.

**Versão e limites**

Esta atualização mantém o nome V1 e usa versionCode 2021, com API de extensão 14 declarada no manifesto. O código compilado mudou com a migração para Java. Os casos comparados mantiveram os resultados da versão anterior, sem afirmar equivalência para todas as entradas possíveis.

O login e o desafio CAPTCHA são realizados pelo usuário no fluxo da fonte. A sessão existente foi preservada nos testes desta atualização. Um novo login completo com resolução de CAPTCHA não foi repetido nesta validação.

A consulta ao AniList envia o título pesquisado ou ID público da obra e guarda metadados no dispositivo. Credenciais Tomato não são usadas nessa consulta. Metadados ambíguos, alterações na API e indisponibilidade da fonte podem exigir seleção manual. Não é garantida correspondência para todos os títulos.

Os índices derivados de Anime Offline Database estão sob ODbL 1.0. Consulte `LICENSE-data.txt` e [os avisos de terceiros](THIRD_PARTY_NOTICES.md). Esta publicação não atribui uma nova licença à implementação de referência ou a componentes de terceiros.
