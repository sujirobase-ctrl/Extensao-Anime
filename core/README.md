# Núcleo da extensão

Esta pasta contém o código Smali editável de todas as 42 classes do núcleo. A implementação foi recuperada do APK de referência usado no desenvolvimento, com as correções já aplicadas. O arquivo binário de referência não é necessário para compilar.

As classes estão no pacote eu.kanade.tachiyomi.animeextension.pt.tomatobr. A estrutura inclui a fonte TomatoBR, transporte HTTP, pesquisa, organização de áudio, cache, login, protocolo de CAPTCHA e estado da sessão, além das classes auxiliares e callbacks.

O código adicional Java continua na raiz do repositório. TomatoPlus estende TomatoBR. As classes de títulos, edições, calendário e integração visual também ficam em Java.

O helper build-support/AssembleCore.java usa o compilador Smali incluído no Apktool 3.0.3 para montar estes arquivos em core-out/classes.dex. Em seguida, o build compila o Java e usa D8 para combinar o núcleo com as classes adicionais. Os stubs da API são usados somente na compilação e não são empacotados no APK.

É possível modificar diretamente os arquivos Smali e recompilar. A publicação não apresenta essas classes como uma recuperação completa do Java original. O formato do núcleo é Smali, que preserva a lógica do bytecode. Esse caminho foi escolhido para conservar o comportamento de login, CAPTCHA, reprodução e sessão já validado.

A procedência e os componentes de terceiros são descritos em THIRD_PARTY_NOTICES.md na raiz.
