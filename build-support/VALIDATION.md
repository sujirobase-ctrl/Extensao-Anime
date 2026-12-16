# Validação da migração Java

Validação realizada em 16 de dezembro de 2026. A migração substitui o núcleo Smali por 11 arquivos Java. O compilador usa somente fontes Java e dependências de compilação com checksum fixado. O APK de produção não inclui o núcleo anterior, classes de diagnóstico, Smali ou JARs de dependências.

**Testes automatizados**

`python test.py` aprovou 127 verificações JVM, incluindo 29 do núcleo. As demais cobrem títulos, edições e metadados. Os testes do núcleo usam dados sintéticos e domínios reservados `.invalid`.

Uma ferramenta temporária privada comparou 67 resultados do núcleo anterior e do Java no Android. Todos coincidiram. Os casos abrangem normalização, títulos, temporadas, protocolo de login, validação de sessão, cache e parsing de detalhes, episódios e vídeos.

Seis consultas reais também retornaram grupos e listas de episódios iguais nas duas implementações.

| Obra | Entradas comparadas |
| --- | --- |
| Jujutsu Kaisen | 48, dublado e legendado |
| Jujutsu Kaisen 0 | 2, filme nas duas opções de áudio |
| Entertainment District Arc | 22, nas duas opções de áudio |
| Attack on Titan Final Season Part 2 | 12, episódios 76 a 87 |
| Haikyuu!! Land vs Air | 2, OVA |
| Dr. STONE SCIENCE FUTURE Part 3 | 26, episódios 25 a 37 nas duas opções de áudio |

Quatro listas de vídeo também foram obtidas com sucesso para Jujutsu Kaisen e Entertainment District Arc, nos grupos DUB e LEG. O diagnóstico foi removido antes de gerar o APK de produção.

**Dantotsu**

O APK de produção V1, versionCode 2021, foi instalado sobre a versão anterior no MuMu Android 15 com Dantotsu 3.2.2, mantendo a sessão. Foram observados quadros e avanço do player em Jujutsu Kaisen episódio 1 DUB 1080p, LEG 480p e LEG 1080p, e no filme Jujutsu Kaisen 0 DUB e LEG 1080p. Dr. STONE SCIENCE FUTURE Part 3 abriu o episódio 25 DUB e LEG 1080p. A troca do texto do seletor foi conferida sem reabrir a ficha.

A validação de áudio se refere ao grupo selecionado e ao rótulo do player. Não foi realizada gravação de áudio para confirmar o idioma falado.

**Limites**

Não foi repetido um novo login completo com resolução de CAPTCHA. O formulário de login foi aberto e cancelado sem apagar a sessão. Foram comparados o protocolo, as respostas e as regras de sessão, e foi usada a sessão já existente. Os testes não provam equivalência para todas as entradas possíveis nem disponibilidade futura da fonte. O DEX Java é diferente do DEX anterior.

Credenciais, sessões, chaves privadas, logs e capturas de teste ficam fora do repositório e dos anexos da release.

A compilação também passou em uma cópia limpa do índice Git, sem APK, DEX ou JAR de entrada. As dependências foram baixadas com verificação de checksum. O DEX gerado dessas fontes coincidiu com o DEX do APK Java assinado instalado nos testes. Essa comparação é entre duas compilações Java, não com o núcleo Smali anterior.

Gitleaks 8.30.1 não encontrou segredos no conteúdo preparado para publicação. As duas ocorrências da sitekey pública de hCaptcha foram revisadas e excluídas por valor exato na auditoria. A inspeção das strings do APK também não encontrou credenciais, caminhos privados ou classes de diagnóstico.
