# Verificação do código completo

O projeto foi compilado a partir de uma cópia limpa dos arquivos versionados. Antes da compilação, foi conferido que essa cópia não continha APK nem DEX pré-compilado.

Foram montadas 42 classes Smali do núcleo. As classes Java foram compiladas e combinadas com o núcleo pelo D8. O APK sem assinatura foi gerado com sucesso usando apenas esses arquivos e as ferramentas externas indicadas no README.

O arquivo classes.dex resultante foi comparado com o do APK V1 já publicado. Os bytes foram idênticos.

SHA-256 do DEX comparado

    1936656ce8cd67f9b18767c147f9390145d83bb479f46f9820f4aa13009d9b12

Essa verificação demonstra a preservação do código executável. O APK sem assinatura gerado localmente não é necessariamente idêntico em todos os bytes ao APK assinado da release. Assinatura e formatação do arquivo de licença podem diferir.

O núcleo completo e os demais arquivos preparados também foram revisados com Gitleaks 8.30.1, sem achados. A chave privada de assinatura permanece fora do repositório.
