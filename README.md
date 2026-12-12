<p align="center"><img src="bin/assets/logo.png" alt="StivenLVDK" width="460"></p>

# StivenLVDK

> [!IMPORTANT]
> **Para jogar, baixe o `StivenLVDK-vX.Y.zip` em [Releases](https://github.com/Stiven0101/StivenLVDK/releases/latest)**, na parte *Assets*.
> O botão verde **Code → Download ZIP** e o *Source code* trazem só o código-fonte, **sem o `vodka.exe`, o `larp.exe` e as DLLs**, e o jogo não abre.

**StivenLVDK reúne as melhores features do Larp e do VODKA em uma coisa só, otimizada e toda em português, com a geração de quadros liberada em até 6x nas placas RTX 2000 e 3000.**

Feito para RTX séries 2000/3000/4000/5000, com suporte experimental a placas AMD. Traz um launcher próprio, em preto e rosa, onde você escolhe o gerador de quadros, o multiplicador e o console, e ajusta todas as opções gráficas antes de jogar.

> [!WARNING]
> **O suporte a placas AMD é experimental.** O launcher detecta a placa sozinho: NVIDIA abre o núcleo VODKA, AMD abre o núcleo do Larp. Ainda não testamos numa AMD de verdade, e o próprio Larp tem relatos de crashes em AMD, de ruas pretas e de sombras quadriculadas. Placas Intel não são suportadas. Placas GTX não têm suporte oficial: o launcher avisa e deixa marcado o FSR 3 FG em 2x para quem quiser tentar.

> **Não inclui arquivos do jogo.** Você precisa da sua própria pasta do jogo (a que tem `game_scarlett_master.exe`).

## Como jogar

1. Extraia o `StivenLVDK-vX.Y.zip` em qualquer pasta.
2. Abra **`StivenLVDK Launcher.exe`**. Na primeira vez ele pede a pasta do jogo.
3. Escolha o gerador de quadros, o multiplicador e Series S ou X, e clique em **JOGAR**.
4. Na primeira abertura o jogo compila os shaders ("Compilando pipelines"). Essa vez demora e engasga mais; depois fica normal.

Dentro do jogo: **F10** abre as configurações (em português) e **F9** mostra FPS e memória.

O F10 tem o visual novo do Larp: **Q / E** trocam de aba, **Enter** escolhe, **Espaço** volta a opção ao padrão, **F** volta a aba inteira, **Esc** volta, e as setas mudam a opção na hora. No controle: LB/RB, A, X, Y e B, e com o controle ligado o jogo mostra os botões dele e esconde o cursor do mouse. A tecla **M** troca para o menu clássico, que tem também a página de Controles (trocar teclas).

### Atualizar da versão anterior

Baixe o **`StivenLVDK-update-vX.Y.zip`**, feche o jogo e o launcher, e copie o conteúdo da pasta `copie-para-dentro-da-StivenLarp` para dentro da sua pasta, substituindo os arquivos. Saves e configurações continuam. Vindo de uma versão mais antiga? Aplique antes os updates das versões que faltam, em ordem, ou baixe o pacote completo.

### Atualizar da StivenLarp v1.x

A v2.0 troca o núcleo (sai o `larp.exe`, entra o `vodka.exe`). Baixe o **`StivenLVDK-update-v2.0.zip`** da [Release v2.0](https://github.com/Stiven0101/StivenLVDK/releases/tag/v2.0) e siga o `COMO-ATUALIZAR.txt` que vem dentro dele: ele lista o que apagar da versão antiga antes de copiar os arquivos novos. Saves e configurações continuam. Ou baixe o pacote completo numa pasta nova e copie para ela a sua pasta `data\` e o `game-dir.txt`.

### Saves

Na aba **Jogar** do launcher, o bloco **SAVES** mostra seus jogos salvos, abre a pasta do savegame e importa o save de outra pasta do StivenLVDK, StivenLarp, Larp ou VODKA. O save atual vira backup em `data\7952987A\saves-backup` antes da troca.

### Se algo der errado

O jogo grava logs na pasta `logs\` a cada abertura. Mande essa pasta para quem for te ajudar.

O Windows pode avisar na primeira vez, porque o `.exe` não tem assinatura digital. Clique em *Mais informações* e depois em *Executar assim mesmo*.

## Geradores de quadros

| Opção | Placas | Multiplicador |
|---|---|---|
| **MFG Super Motion** (recomendado): DLSS Frame Generation liberado pelo dlssg_sm86 | NVIDIA RTX 20 e 30 | 2x a 6x (4x recomendado) |
| &nbsp;&nbsp;Estilo *Fluidez alta, imagem mais limpa* (recomendado) | Preset A (modelo completo) | |
| &nbsp;&nbsp;Estilo *Fluidez Máxima* | Preset C (FG Lite), movimento mais liso | |
| **DLSS FG nativo**: o Frame Generation da própria placa, sem mods. A melhor opção para quem tem RTX 40/50 | RTX 40 e 50 (padrão nas RTX 50) | RTX 50 até 6x com driver 595.97 ou mais novo, RTX 40 2x |
| **FSR 3 FG** | NVIDIA RTX 20 a 50 e AMD (experimental) | 2x |
| **MVFG**: o gerador do Larp | AMD (experimental) | 2x a 6x |

O launcher detecta a placa, abre o núcleo certo (VODKA em NVIDIA, Larp em AMD) e mostra só o que ela suporta.

No launcher, a aba **Correções realizadas** lista tudo o que foi corrigido na build, incluindo erros do VODKA e do Larp, e a aba **Orientações** reúne as dicas para o jogo rodar liso.

## Gráficos Avançados

No launcher, a aba **Gráficos Avançados** traz as mesmas opções gráficas do F10 (resolução, upscaler, sombras, texturas, água…), separadas em abas por categoria. Cada mudança é salva na hora no `data\7952987A\settings.ini`, que é o mesmo arquivo que o jogo e o F10 usam.

## Requisitos

- Windows 10 (2004 ou mais novo) ou Windows 11, e um processador com AVX2.
- Para o MFG Super Motion: NVIDIA RTX 20 ou 30, driver recente e **Agendamento de GPU acelerado por hardware ligado** (Configurações > Sistema > Vídeo > Gráficos, depois reinicie o PC). O launcher avisa se estiver desligado.
- **Arquivo de paginação do Windows no Disco Local C:**, de preferência num SSD NVMe junto com o jogo. O launcher mostra como trocar na primeira abertura e na aba **Orientações**.
- 16 GB de RAM funcionam, mas ficam no limite: feche navegador e Discord antes de jogar.
- Dica: no Painel de Controle da NVIDIA, aumente o *Tamanho do cache do sombreador* para 10 GB ou Ilimitado.

## O que tem aqui

- Launcher gráfico (`bin/launcher.ps1`), aberto por `StivenLVDK Launcher.exe` (fonte em `bin/assets/launcher-exe.cs`).
- `bin/placa.ps1`: descobre se a placa é NVIDIA ou AMD pelo código do fabricante.
- `bin/launch.ps1`: abre o `vodka.exe` (NVIDIA) ou o `larp-amd/larp.exe` (AMD) com o gerador escolhido e o tema rosa do menu.
- `bin/vodka.exe` (na Release): o [VODKA v0.6.3](https://github.com/skuza-oss/vodka) compilado pelo StivenLVDK. As mudanças (6x, menus em português, o visual novo do F10 portado do Larp e o título da janela) estão em `bin/licencas-vodka/fonte-stivenlarp/`, e a receita da compilação em `BUILD.txt`. Nada de qualidade de imagem foi alterado.
- `bin/larp-amd/larp.exe` (na Release): o [Larp v1.3.1 para AMD](https://github.com/larpcity/larp) recompilado com o visual e os ajustes de controle do StivenLVDK (`bin/larp-amd/stivenlvdk-larp.patch`). Não é uma build oficial do LarpCity.
- Configurações otimizadas em `data/7952987A/settings.ini`, e "Restaurar padrão" no launcher para voltar a elas.

## Créditos

Feito por **Stiven Melo**, fã da franquia Grand Theft Auto desde 2006.

- **VODKA**, de skuza, código aberto (GPL-3.0): <https://github.com/skuza-oss/vodka>
- **Larp (LarpCity)**, o projeto que deu origem a tudo, código aberto (GPL-3.0-or-later): <https://github.com/larpcity/larp>
- **MFG Super Motion / dlssg_sm86**, de sdli1995, licença MIT (`bin/sm86/licencas/`).
- **VI-Ultrawide**, de outcome, incluído no VODKA.
- **NVIDIA Streamline e DLSS**, da NVIDIA. **AMD FidelityFX (FSR)**, da AMD.

## Licença

GPL-3.0, a mesma do VODKA e do Larp (veja `LICENSE`). Os componentes de terceiros seguem as próprias licenças.

Projeto de fã, sem nenhuma ligação com a Rockstar Games ou a Take-Two Interactive.
