# V1

Primeira publicação do projeto no GitHub.

Base funcional Tomato BR Plus 14.2020. Inclui reconhecimento de nomes e edições, separação de áudio, correção de estado da sessão e atualização visual do seletor no Dantotsu.

O APK apresenta versão V1, mantém o código interno de atualização anterior e declara a API da extensão no manifesto. O código e os dados de execução são idênticos aos da base funcional testada. O carregamento da versão V1 foi conferido no Dantotsu 3.2.2.

A publicação exclui credenciais, sessões, chaves privadas, capturas e registros privados. Os scripts de build passaram a receber caminhos por argumentos e a senha de assinatura pelo ambiente.

Código completo de compilação incluído em Java e Smali. O núcleo de 42 classes é montado diretamente, sem APK original. Build verificado em uma pasta limpa. O código DEX resultante é idêntico ao da V1 anterior.
