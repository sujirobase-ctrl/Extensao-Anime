# Componentes e dados de terceiros

O núcleo foi recuperado do APK de referência Aniyomi Tomato BR 14.2014, usado no desenvolvimento. Sua reconstrução Java, já com as correções, está incluída em core/java. O build não usa o APK. A autoria da implementação de referência e os direitos de terceiros não são substituídos por esta publicação. Não foi atribuída uma licença nova ao núcleo recuperado.

Os índices derivam de Anime Offline Database, do manami-project, versão 2026-27, sob ODbL 1.0. A licença está em LICENSE-data.txt.

https://github.com/manami-project/anime-offline-database/releases/tag/2026-27

O calendário e os metadados dinâmicos usam informações do AniList. Android, Aniyomi, Dantotsu, OkHttp, Kotlin e demais bibliotecas pertencem aos respectivos projetos. Os stubs de compilação e os JARs Maven não são distribuídos como bibliotecas de execução. As coordenadas e checksums de OkHttp, Okio, Kotlin, RxJava, JetBrains Annotations e org.json estão em build-support/dependencies.json. org.json é utilizado apenas nos testes JVM.

O APK contém uma sitekey pública do widget hCaptcha usada pelo login da implementação de referência. A documentação diferencia o identificador público do cliente do segredo de verificação mantido no servidor.

https://docs.hcaptcha.com/
