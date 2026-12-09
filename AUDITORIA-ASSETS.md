# Auditoria de assets — Echoes of Divinity

**Data:** 2026-12-09 · **Branch:** `rewrite/biblia-steam` · **Autor da auditoria:** Muse (3 frentes em paralelo)
**Motivo:** Murilo: o visual está "saturado de I.A., cenário feio, sem vida e profundidade". Antes da Fase 2 de verdade, separar TODOS os assets: o que abandonar, refazer ou reaproveitar.

**Relatórios-fonte (detalhe completo):**
- `~/workspace/echoes-audit/uso-e-orfanos.md` — uso real no código/cenas + áudio/licenças
- `~/workspace/echoes-audit/visual-cenario.md` — fundos, tiles, props, VFX de cenário
- `~/workspace/echoes-audit/visual-personagens.md` — personagens, inimigos, NPCs, UI, VFX

**Paleta de referência (Bíblia Vol. I §7):** cinzas, bronze, branco mármore, ouro velho, roxo do Eco, vermelho profundo, azul frio. Nada saturado, nada cartunesco. Cores dos Ecos decididas: **Ordem = dourado, Memória = azul/turquesa, Liberdade = roxo**.

---

## 1. Resumo executivo — de onde vem a "cara de IA"

Não é um asset só. São **quatro tiques repetidos** em tudo que foi gerado por IA e nunca passou por uma passada de paleta:

1. **Ciano elétrico em tudo** — Hoplita antigo, Sentinela, Criança dos Ecos, hermes-dash, neon-impact, ability-icons, inventory-slot. Um ou dois acentos seriam "azul frio"; em oito lugares vira identidade de jogo mobile.
2. **Roxo/magenta neon** — capa do `v4`, runas do Guardião do Eco, sigilo da Memória. O roxo da Bíblia é violeta profundo e raro; aqui aparece como luz neon.
3. **Cinco céus de mundos diferentes** — cada sala tem um parallax de um mundo visual distinto (lua roxa, céu ciano, mar tropical, floresta verde). É por isso que o jogo lê como "desconectado".
4. **Código de cores dos Ecos contraditório** — o HUD está certo (Memória azul, Liberdade roxa), mas os sigilos e o `echo_portal.gd` estão trocados, e o tríptico confunde os símbolos. O jogador não aprende o código porque o próprio jogo discorda de si.

**O que NÃO é problema:** a qualidade de desenho do elenco principal e dos fundos principais. Arauto rework, Oráculo, Harpia, Estela, Entrada e Limiar são bons e só precisam de ajuste de paleta. O jogo não precisa de um re-desenho geral — precisa de **uma passada de paleta, um céu único, um piso refeito e 2 refações** (Sentinela e sigilos/tríptico).

### Números

| | Arquivos | Tamanho |
|---|---:|---:|
| Total em `assets/` | 684 | 50,77 MB |
| Em uso na demo | 378 | 20,91 MB |
| Em uso só fora da demo (Scriptorium) | 33 | 0,98 MB |
| Em uso só em cenas mortas / não instanciadas / preload sem wiring | 13 | 8,82 MB |
| Dúvida (só ferramenta/legado — fontes `-v1`, ver §4) | 10 | 12,77 MB |
| **Órfãos confirmados** | **250** | **7,29 MB** |
| Áudio em uso | 22/24 | 12,37 MB |

---

## 2. Tabela consolidada de vereditos

Legenda: 🔴 ABANDONAR (tirar do runtime — mover para `artifacts/`, não apagar do histórico) · 🟠 REFAZER · 🟢 REAPROVEITAR (com ajuste mínimo quando indicado) · 🟡 Manter como referência (fora do runtime).

### 2.1 Cenário — fundos

| Grupo | Uso | Veredito | Direção |
|---|---|---|---|
| Entrada `chamber-awakening-faceless-framed-640` | demo | 🟢 REAPROVEITAR | Melhor fundo do jogo; só clarear levemente a faixa do piso. É a referência de composição. |
| Nave `gardens-fallen-colossus-framed-640` | demo | 🟠 REFAZER (parcial) | Manter o colosso; refazer os ~35% inferiores (vazio preto): chão de pedra, entulho, capim seco dourado, fio de luz fria. |
| Santuário `sanctuary-last-herald-arena-framed-640` | demo | 🟠 REFAZER (parcial) | Subir a luz sobre o touro e o piso; cortar ~30% das correntes; separar planos por valor. Por último na ordem. |
| Scriptorium `archive-memory-background-framed-640` | fora da demo | 🟠 REFAZER | Pedra cinza (não preta), faixas roxas → violeta fosco, ponto de luz quente no códice, segundo plano de estante. |
| Limiar `freedom-threshold-background-framed-640` | demo | 🟢 REAPROVEITAR | Melhor em profundidade (3 planos). Dessaturar o azul do céu ~15%. |
| Parallax `chamber-lunar-ruins` (lua roxa) | demo | 🔴 ABANDONAR | Substituir pelo céu único (§5.1). |
| Parallax `chamber-gritty-ruins` (lua branca) | demo | 🔴 ABANDONAR | Substituir por silhueta de ruínas cinza-azulada, sem lua. |
| Parallax `gardens-dead-ruins-midground-v2` (céu ciano) | demo | 🔴 ABANDONAR | Pior choque de paleta do jogo. Substituir por ruínas frias na escala do colosso. |
| Parallax `abyss-ruins-parallax-320` (turquesa) | demo | 🔴 ABANDONAR | "Mar tropical" atrás do Santuário. Substituir pelo céu único. |
| Parallax `gardens-fates-ruins` (floresta verde) | fora da demo | 🔴 ABANDONAR | Parece outro jogo. Substituir por estantes/ruínas na paleta do Scriptorium. |
| Parallax `jardins-mortos-moon` (pack Anokolisa, livre) | demo | 🟢 REAPROVEITAR | **Promover a céu único do jogo** — um só céu noturno nas 5 salas, variando só a cor da luz por sala. |
| Parallax `sanctuary-last-herald-arena-v1` (estudo 320×180) | demo | 🔴 ABANDONAR como parallax | Manter o arquivo como estudo; a camada é redundante com o fundo principal. |

### 2.2 Cenário — tiles e props

| Grupo | Uso | Veredito | Direção |
|---|---|---|---|
| Piso `chamber-funerary-floor-v1` (5 salas) | demo | 🟠 REFAZER | **Maior retorno do jogo.** Pedra mais clara com variação entre lajes; trocar a faixa de grama verde saturada por musgo seco oliva/bronze ou poeira dourada. Hoje depende de shader em runtime para ficar legível. |
| `archive-platform-kit-v1` | demo | 🟢 REAPROVEITAR | Melhor tile. Dessaturar levemente o roxo da pedra. |
| `chamber-platform-kit` | órfão | 🔴 ABANDONAR | Musgo verde + ferrugem laranja, sem uso. |
| `chamber-ruins-atlas` | órfão | 🔴 ABANDONAR | Só o sistema antigo usa. |
| `neon-wall-64` | órfão | 🔴 ABANDONAR | Filete roxo neon. O nome já entrega. |
| `stone-floor-64` | só cena morta | 🔴 ABANDONAR | Só o jogo antigo usa. |
| `greek-ruin-archive-kit-v1` | demo | 🟢 REAPROVEITAR | **O vocabulário de props do jogo** (4 das 5 salas). Limpar risquinhos ciano/roxo; concentrar o brilho de Eco num só ponto por peça. |
| `gardens-foreground-ruin-v1` | demo | 🟢 REAPROVEITAR | Melhor primeiro plano — é ele que dá a profundidade que os fundos não têm. Baixar ~10% o laranja do capim. |
| `rootbound-reliquary-altar-v1` (+ animados) | demo | 🟢 REAPROVEITAR | Melhor "luz com significado" do jogo. Nada a mudar. |
| `chamber-east-threshold-v1` (porta da Entrada) | demo | 🟠 REFAZER | Retângulo quase preto que duplica a porta do fundo. Reconstruir como arco de pedra iluminado, na linguagem do arco do fundo. |
| `chamber-severed-crown-landmark-v1` | demo | 🟢 REAPROVEITAR | Clarear levemente a pedra da mão. |
| `divine-ruin-prop-kit-v1` | demo | 🟢 REAPROVEITAR | Remover os anéis laranja flutuando sobre os bustos; clarear a pedra ~10%. |
| `archive-book-piles-v1` | fora da demo | 🔴 ABANDONAR | Lombadas rosa/vermelhas vivas — "prateleira de loja de doces". Refazer em couro fosco (marrons, cinzas, fio de ouro). |
| Relíquias pequenas (8, Retro Diffusion) | demo | 🟢 REAPROVEITAR | Pequenas, escuras, foscas — funcionam. Só tirar a faixinha de musgo verde da base do selo do juramento. |
| Animados `props/animated/` (4 props) | demo | 🟢 REAPROVEITAR | Func
...[truncated 10931 chars]ionam. Exceção: chama do `promethean-censer` é ciano saturado — trocar por dourado quente ou azul frio dessaturado (só a chama, não o incensário). |
| `cyan-torch-64`, `obsidian-pillar-64`, `echo-altar`, `chamber-crown-memory-fragment-v1` | órfãos | 🔴 ABANDONAR | Conjunto provisório neon, já substituído. |
| `art/awake-chamber-map-v2` | referência | 🟡 Manter como referência | Mapa de layout. Não promover. |
| `art/broken-pantheon-v1` | referência | 🟡 Manter como referência | A imagem mais saturada do repositório — é exatamente o visual reclamado. Nunca como fundo. |

### 2.3 Personagens, inimigos, NPCs, UI, VFX

| Grupo | Uso | Veredito | Direção |
|---|---|---|---|
| Protagonista `vessel_rework/stage_1` (102 frames) | demo | 🟢 REAPROVEITAR + melhorias | **Identidade intocável.** Limpar o ruído do cabelo (3–4 tons, clusters limpos), desenhar o rosto (dois olhos + sombra), ciano → azul frio dessaturado, clarear o torso (bronze/ouro nos ombros e cinto), redesenhar o arco do ataque (fio branco + rastro azul frio), diferenciar o `rest_kneel`. |
| Protagonista antigo `ritual/` + `ritual_v5/` | órfãos | 🔴 ABANDONAR | Outro personagem (cavaleiro encapuzado), animação estática. Mover para `artifacts/`. |
| Protagonista antigo `ritual_v4/` | órfão | 🟡 Manter como referência de técnica | É a aula de pixel art que o `stage_1` precisa: clusters limpos, 3 tons por volume, filete dourado. Não copiar a capa roxa nem as runas ciano. |
| Último Arauto `last_herald_rework` (107 frames) | demo | 🟢 REAPROVEITAR | **É a régua de todo o resto — o único que já parece pronto para a Steam.** Só limpar o fragmento solto no `portrait/0.png`. |
| Último Arauto `last_herald_authorial` (55) | órfão | 🟡 Referência/splash | Lindo como pôster, pesado como sprite. Guardar para tela de boss/intro/arte do Steam. |
| Hoplita `hoplite/` (antigo, 33) | órfão | 🔴 ABANDONAR | Roxo elétrico + ciano neon — o pior do elenco. |
| Hoplita `hoplite_rework/` (33) | demo | 🟢 REAPROVEITAR | A prova de que o problema é paleta, não desenho. Dar 2–3 frames de idle (hoje é 1 só) e um frame de antecipação distinto no ataque. |
| Sentinela de Mármore `marble_sentinel/character_sheet` | demo | 🟠 REFAZER | Robô de circuitos ciano onde a Bíblia pede estátua. Manter silhueta/poses/morte em escombros; corpo em mármore branco com rachaduras de bronze; **uma só** fissura de Eco no peito (apagada em idle, acesa no ataque = telegraph); remover a máscara dourada. |
| `sentinel/` (frames extraídos, 19) | órfão | 🔴 ABANDONAR | Sobra de extração sem uso. |
| Estátua Vigia `vigil_statue/character_sheet` | só cena não instanciada | 🔴 ABANDONAR como está | A folha é byte-idêntica à da Sentinela — não é um personagem novo. Se a Vigia existir um dia, nasce do zero (figura de mármore velada, sem arma). |
| Minotauro `minotaur/` (42) + `ui/minotaur/` (3) | órfãos | 🔴 ABANDONAR | Pack de terceiros (Mino v1.1), chama laranja, fora do runtime. Mover para `artifacts/`. |
| Criança dos Ecos `npcs/echo-child-v1` | demo | 🟢 REAPROVEITAR | NPC mais carismático do jogo. Trocar as rachaduras ciano neon por azul frio dessaturado (ou ouro velho). |
| Oráculo Cega `enemy_archetypes/blind_oracle` | fora da demo | 🟢 REAPROVEITAR | **A referência de como usar roxo sem parecer neon.** Só puxar o roxo do sigilo um tom para violeta. |
| Harpia de Mármore `enemy_archetypes/marble_harpy` | demo | 🟢 REAPROVEITAR | Tirar os pontinhos ciano das asas; clarear a cauda. |
| Portador da Estela `enemy_archetypes/stele_bearer` | demo | 🟢 REAPROVEITAR | A estela é perfeita, não se toca. Redesenhar só a cabeça da criatura (rosto legível, menos verde) e clarear o torso. |
| Guardião do Eco `echo-guardian.png` | dúvida | 🔴 ABANDONAR do runtime | Ilustração linda, zero uso, o mais neon do repositório. Guardar em `artifacts/` como conceito. |
| `player-sheet-64.png`, `ritual-attack-10.png` | órfãos | 🔴 ABANDONAR | Arquivos mortos. |
| Sigilos `echo-order-sigil` | demo | 🟢 REAPROVEITAR | Sol dourado correto e lindo. Nada a mudar. |
| Sigilos `echo-memory-sigil` + `echo-freedom-sigil` | demo | 🟠 REFAZER (recolorir) | **Cores trocadas:** Memória é olho roxo, Liberdade é asa ciano — o inverso do cânone. Recolorir (olho → azul, asa → roxo) ou trocar os conteúdos. Não redesenhar. Inclui corrigir `echo_portal.gd` (mesma troca no código). |
| Tríptico `echo-choice-stone-triptych-v1` | demo | 🟠 REFAZER (painéis 2 e 3) | Painel 1 (Ordem) correto; painel 2 mistura olho+asa; painel 3 (anel dourado) lê como Ordem de novo. Redesenhar 2 (só o olho, azul) e 3 (asa roxa), manter a moldura de pedra. |
| Título/moldura/brasão (`divinity-title`, `funerary-hud-frame`, `last-herald-broken-prison-crest`) | demo / órfão (brasão) | 🟢 REAPROVEITAR | Nada a mudar. O brasão está órfão — ver decisão D2. |
| Ícones `ability-icons.png` | órfão | ⚠️ DECIDIR (D2) | Três ícones bons, todos em azul elétrico. Recolorir um por Eco — mas o arquivo não é usado: ligar primeiro ou abandonar. |
| Slot `inventory-slot.png` | órfão | ⚠️ DECIDIR (D2) | Centro ciano chapado parece placeholder. Escurecer o centro — mas o arquivo não é usado. |
| VFX `ritual-cleave`, `athena-rupture` | demo | 🟢 REAPROVEITAR | Os dois melhores efeitos do jogo. |
| VFX `hermes-dash` | demo | 🟢 REAPROVEITAR | Dessaturar o ciano para azul frio/teal. |
| VFX `hades-revelation` | órfão | 🟢 REAPROVEITAR (guardar) | Sem uso hoje — reservar para a revelação de um Eco (não apagar). |
| VFX `neon-impact-sheet`, `cyan-sword-slash-sheet` | órfãos | 🔴 ABANDONAR | O nome já entrega; o segundo é redundante com o `ritual-cleave`. |

### 2.4 Áudio — reaproveitar (quase) tudo

22/24 arquivos em uso; **nenhum áudio sem fonte/licença documentada**. Ver `ATTRIBUTIONS.md`.

| Grupo | Veredito |
|---|---|
| Músicas alkakrab (`ambient-temple`, `boss-confrontation`, `echo-impact` .ogg) | 🟢 REAPROVEITAR — pack gratuito para uso comercial, crédito mantido por cortesia. |
| SFX livres (`exemplos assets/`) — SwordSwoosh, hit, passos, pulo, dash, UI, herald-hurt/defeat, vessel-* | 🟢 REAPROVEITAR — fontes confirmadas pelo titular. |
| Samples domínio público (echo-order/memory/freedom, stone-*) | 🟢 REAPROVEITAR |
| `item_pickup.wav`, `locked_door.wav` | 🔴 ABANDONAR do runtime (órfãos, 0,18 MB) — e corrigir o `ATTRIBUTIONS.md`, que afirma (errado) que são usados. |
| `archive-dark-ambient.ogg`, `wind-crypt-ambient.ogg` (4,18 MB) | 🟡 Manter por enquanto — só tocam em cenas mortas; decidir junto com o destino das cenas mortas (D4). |

**Não há nada para refazer no áudio.** Os sons livres são o modelo do que "reaproveitar" significa nesta auditoria.

---

## 3. Alertas (fora da tabela de vereditos)

1. **Export quebrado à vista:** 8 arquivos em uso no runtime estão na `exclude_filter` de `export_presets.cfg` (preset Windows Desktop) — 7 parallax da demo + `divine-ruin-prop-kit-v1.png`. A lista parece anterior ao rewrite. **Verificar antes de exportar** (e limpar a lista quando as camadas de parallax forem aposentadas).
2. **Scriptorium inalcançável:** 33 arquivos só existem no Scriptorium (Oráculo Cega + fundos/props do Arquivo), mas **nenhuma saída de sala leva até ele** no fluxo atual — só por mapa/save. Decidir o destino dele (D3) antes de gastar retrabalho no fundo do Arquivo.
3. **Cenas mortas:** `herald_approach`, `broken_agora`, `root_crypt`, `votive_ossuary`, `wind_crypt`, `processional_bridge`, `memory_annex`, `echo_child_reencounter` nunca são instanciadas — 7 arquivos (8,77 MB, incluindo 2 OGGs de ambiente) só existem por elas. Decidir (D4).
4. **Fontes `-v1` (11,30 MB):** os 5 fundos originais 1280 px só existem como entrada de `tools/build_pixel_backgrounds.gd`. Não são lixo — são a arte-fonte. Decisão: manter no repo ou arquivar fora dele (D5).
5. **`rest_kneel/` (5 frames) está preloaded mas sem wiring** — depende do ritual de descanso da Parte A (sistemas, pendente).
6. **A Estátua Vigia existe como cena nunca instanciada** — criada na Fase 2/C, não colocada em nenhuma sala.
7. **`ATTRIBUTIONS.md` desatualizado em 1 ponto:** afirma que `item_pickup.wav` e `locked_door.wav` são usados — não são.
8. **`artifacts/` e `exemplos assets/` não existem neste clone** (só na máquina do Murilo) — a limpeza para `artifacts/` precisa acontecer lá ou o diretório precisa ser criado aqui.

---

## 4. Ordem de execução sugerida

1. **Céu único (parallax)** — aposentar as 5 camadas e adotar o `jardins-mortos-moon` em todas as salas, com a cor da luz variando por sala. Maior retorno; metade da reclamação some.
2. **Piso** — refazer o `chamber-funerary-floor-v1` (pedra mais clara, fim da faixa verde). Afeta as 5 salas ao mesmo tempo.
3. **Paleta em lote + código de cores dos Ecos** — ciano elétrico → azul frio em Criança dos Ecos, hermes-dash, Harpia, protagonista (cabelo/arco) e props; recolorir os 2 sigilos, 2 painéis do tríptico e corrigir o `echo_portal.gd`.
4. **Nave + Scriptorium** — os dois fundos que mais precisam de retrabalho parcial.
5. **Refazer a Sentinela de Mármore** (seguir o Arauto rework).
6. **Melhorias pontuais do protagonista** — rosto, limpeza de ruído, contraste do torso, `rest_kneel` distinto.
7. **Threshold da Entrada + livros do Scriptorium** — dois props pequenos com retorno alto.
8. **Limpeza de órfãos** — mover para `artifacts/` tudo que é ABANDONAR e sem uso (250 arquivos, 7,29 MB). O runtime fica menor e ninguém reutiliza um asset errado por acidente.
9. **Santuário** — por último entre os fundos: funciona, só precisa de luz e de menos correntes.

## 5. Decisões do Murilo (nada abaixo é executado sem ele responder)

- **D1 — Órfãos:** mover os 250 órfãos (7,29 MB) para `artifacts/` (preserva o histórico) ou apagar de vez?
- **D2 — UI órfã:** `ability-icons`, `inventory-slot` e o brasão do Arauto: ligar no HUD/inventário (e aí recolorir) ou abandonar junto com os órfãos?
- **D3 — Scriptorium:** manter fora da demo por enquanto (e adiar o retrabalho do fundo dele) ou reconectar a sala ao fluxo (precisa de uma saída — hoje não existe nenhuma)?
- **D4 — Cenas mortas:** arquivar `world/*` mortas (e os 2 OGGs de ambiente) ou manter por enquanto?
- **D5 — Fontes `-v1` (11,30 MB):** manter no repo como arte-fonte ou arquivar fora do repo?
- **D6 — Começar por onde:** autorizar a execução na ordem do §4 (começando pelo céu único + piso), ou outra prioridade?

## 6. Referências internas a seguir (o que já está certo)

- **Fundo:** Entrada — composição com foco, luz dourada guiando o olho, piso legível.
- **Profundidade:** Limiar — três planos, lua, névoa, abismo.
- **Props:** kit grego + ruína de primeiro plano + altar rootbound — mármore branco, bronze, ouro velho.
- **Personagem régua:** Último Arauto rework — pedra/bronze, telegraphs legíveis, fase 2 dourada.
- **Uso de roxo:** Oráculo Cega — violeta comedida e com função.
- **Luz com significado:** braseiro do altar — dourado quente = segurança/checkpoint. O resto do mundo é cinza; só o Eco e o altar têm cor.
- **Áudio:** os sons livres documentados — nada a refazer, só manter o crédito.
