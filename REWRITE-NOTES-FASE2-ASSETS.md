# Echoes of Divinity — Notas da Fase 2 (Assets)

Branch: `fase2/assets` (base `2db7cbe` de `rewrite/biblia-steam`).
Agente: assets (movimento, protagonista, Arauto, inimigos, 1 inimigo novo).
Ferramentas: `tools/fase2_assets_build.py` (gerador procedural, idempotente),
`tools/fase2_assets_validate.py` (validador sem Godot — 0 erros, 0 avisos).
Regerar: `python3 tools/fase2_assets_build.py` (re-escreve os mesmos arquivos).

Decisões de Murilo respeitadas: protagonista sem nome; Arauto = primeiro chefe,
Eco da Ordem; Memória=azul, Liberdade=roxo; demo 25–45 min + Steam.
Paleta (lei): cinzas, bronze, branco mármore, dourado antigo, roxo dos Ecos,
vermelho profundo, azul frio. Nada saturado, nada cartunesco. Sprites novos com
filtro nearest (`texture_filter = 1` nas cenas, como as existentes).

## 1. Movimento do protagonista — sensação (código)

Arquivos: `godot/scripts/player.gd`, `godot/scripts/player/player_presentation_clock.gd`.

### Mudança de número (registrada — única)
- **`COYOTE_TIME` 0.12 → 0.08** (`player.gd`). Motivo: a Bíblia é lei aqui —
  Vol. XXIII, Cap. 35: coyote "cerca de **80 ms**". A Fase 1 tinha 120 ms
  (50% acima do canônico). `JUMP_BUFFER_TIME` continua 0.12 (120 ms, Cap. 34).
  Hit stop não mudou (0.038–0.086 s no contato = 2–5 frames a 60 fps, dentro
  do Cap. 8: pequeno 2f, médio 3–4f, pesado 5–8f). Testes usam as constantes por
  símbolo (`player.COYOTE_TIME`), não literais — nenhuma asserção quebra.
- Nenhuma mudança em dano/HP/velocidade de nada.

### O que mudou ao redor (sem tocar nos números canônicos)
- **Pouso com peso** (`player.gd::_on_landed(fall_speed)`): a intensidade do
  `landed` (antes fixa em 4.0) agora escala com a velocidade da queda,
  4.0 → 9.0 (9.0 já era o teto usado pela Manifestação Divina — seguro para a
  câmera). Poeira: 5 → 11 lascas e dispersão maior em quedas longas; squash
  mais fundo (0.86 → 0.80 em Y). `LANDING_TIME` (0.13 s) intacto.
- **Quadro de ápice ligado** (`player_presentation_clock.gd`): o `apex/0.png`
  existia no set autoral e nunca era exibido. Agora RISE/FALL usam `apex`
  quando não há visual de mobilidade e `|velocity.y| < 70` — o corpo suspende
  um instante no topo do salto antes de cair.
- **Terceiro quadro de pouso**: `land/2.png` (idle com squash 0.92) — a
  sequência era [impacto, agachamento fundo] e cortava seco para o idle; agora
  há um assentamento entre os dois. Já ligado em `VESSEL_ANIMATIONS`.

## 2. Protagonista — estendido, identidade intacta

- **`vessel_rework/stage_1/rest_kneel/` (5 quadros, novos)**: ajoelhar para o
  ritual de descanso (Bíblia §6.4). Derivados de `idle/0.png` por squash
  progressivo sobre os pés (1.00 → 0.78) + inclinação à frente (0° → 6°), base
  alinhada ao piso. Identidade (cabelos brancos, capa, espada) intacta.
  **Fiação pendente (coordenador/agente do descanso)**: os quadros já estão em
  `VESSEL_ANIMATIONS["rest_kneel"]` em `player.gd`, mas nenhum estado REST
  existe — o ritual hoje só chama `rest_at_checkpoint()` (vira IDLE). Para
  ligar: criar o estado/transição no descanso e selecionar `"rest_kneel"` no
  `player_presentation_clock.gd` (mesmo padrão do `stage_2_rite`).
- **`land/2.png`**: ver §1. Já ligado.
- Nada do set `vessel_rework` existente foi redesenhado ou apagado.

## 3. Último Arauto — quadros que faltavam

Técnica: derivação procedural (Python + PIL/numpy) dos frames de
`last_herald_rework/` — squash/inclinação com pivô nos pés, recorte, recolor
ciano→dourado preservando luminosidade. Estilo e escala idênticos ao set
runtime (128×128, mesma base de pés). **NÃO alterei `last_herald.gd`**.

### Novos diretórios (todos em `assets/sprites/last_herald_rework/`)
| Diretório | Quadros | Conteúdo / técnica |
|---|---|---|
| `enter/` | 5 | Ajoelhado → ergue-se (Vol. XIV, Cap. 17). 0=`death/1` (ajoelhado, cabeça baixa), 1=`death/0` (começa a erguer), 2–3=`idle/0` com squash 0.90/0.96 + inclinação 4°/2°, 4=`idle/0`. Base dos pés alinhada. |
| `roar/` | 7 | Rugido. `idle/0–3` com inclinação para trás 0°→7° e estiramento 1.00→1.06; quadros 3–4 (active) com o peito ciano→dourado. Encaixa nas bandas já existentes em `last_herald.gd` (`ATTACK_FRAME_BANDS["roar"]`: startup 0–2, active 3–4, recovery 5–6). |
| `death_kneel/` | 4 | Derrota canônica: para, põe a arma no chão, ajoelha — sem colapso (Vol. V, Cap. 20; Vol. XIV, Cap. 17). 0=`idle/0` (para, olha), 1=`death/0` (ajoelha, arma no chão), 2=`death/1` (ajoelha mais fundo), 3=`death/2` + brasa dourada no peito (o Eco abandona o corpo). |
| `idle_p2/` | 8 | Fase 2 sem o machado: cabeça de aço apagada (apagamento seletivo — só o aço frio some; braço/punho quentes sobrevivem), brasa dourada no punho, runas do peito ciano→dourado. |
| `walk_p2/` | 8 | Idem; inclui apagar o borrão de movimento do machado nos quadros 5–7. |
| `cleave_p2/` | 7 | Fase 2: **lâmina de Eco dourada** — a lâmina de aço vira ouro mantendo a silhueta exata (a leitura do golpe não muda) + ciano→dourado no corpo. Decisão: na Fase 2 ele luta com o Eco, não com a arma (Vol. XXII, Cap. 15); a lâmina de luz é o Eco como arma. |
| `charge_p2/` | 8 | Idem. |
| `rupture_p2/` | 8 | Idem; o corpo de energia ciano vira dourado (suavizado 20% para não saturar). |
| `hurt_p2/` | 4 | Idem (machado dourado no recuo). |

### Fiação pendente — EXATO (coordenador; outro agente mexe em `last_herald.gd`)
Em `godot/scripts/last_herald.gd`:
1. `_ready()`, lista de carregamento (linha ~157): incluir
   `"enter"`, `"roar"`, `"death_kneel"`, `"idle_p2"`, `"walk_p2"`,
   `"cleave_p2"`, `"charge_p2"`, `"rupture_p2"`, `"hurt_p2"` ao lado de
   `["idle", "walk", "cleave", "charge", "rupture", "hurt", "death"]`.
   (`FrameAnimationLibrary.load_sequence` carrega por diretório — nenhum
   preload novo é necessário.)
2. **Entrada**: `awaken()` hoje só põe `decision_cooldown = 1.0` e vai para
   NEUTRAL. Criar `State.ENTERING` (novo valor no enum `State`): em `awaken()`,
   entrar em ENTERING por ~1,0 s exibindo `_animations["enter"]` (one-shot,
   cadência 1,0 s), depois NEUTRAL. Enquanto ENTERING, não atacar nem andar.
3. **Rugido**: `_update_sprite()`, ramo `State.ROAR`: trocar
   `frames = _animations["idle"]` por `frames = _animations["roar"]`.
   As bandas `ATTACK_FRAME_BANDS["roar"]` já existem e casam (7 quadros).
4. **Derrota canônica**: `_update_sprite()`, ramo `State.DEFEATED`: trocar
   `frames = _animations["death"]` por `frames = _animations["death_kneel"]`.
   **Atenção ao teste**: `last_herald_contract_test.gd` exige o quadro final
   de `death[3]` (prostrado) a 0,78 × DEATH_DURATION — ao trocar a arte, o
   teste precisa ser atualizado para `death_kneel[3]` (ajoelhado) pelo agente
   dos testes/coordenador. A sequência `death/` antiga fica no disco.
5. **Fase 2**: `_update_sprite()`: quando `phase_two` for verdadeiro, usar
   `_animations["idle_p2"]` / `["walk_p2"]` / `["cleave_p2"]` /
   `["charge_p2"]` / `["rupture_p2"]` / `["hurt_p2"]` nos mesmos ramos onde
   hoje se usa `idle`/`walk`/`cleave`/`charge`/`rupture`/`hurt`. Nenhuma
   mudança de timing: mesmos quadros por animação, mesmas bandas.
- O set `last_herald_authorial/` (dourado/vermelho, outro desenho) NÃO foi
  usado: é outro estilo e quebraria a consistência com o set runtime.
- O set `minotaur/` (288×160) também não foi usado (escala/estilo diferentes).

## 4. Inimigos — rework

### Hoplita — paleta corrigida + telegraph (o maior problema de paleta do jogo)
- **`assets/sprites/hoplite_rework/` (33 quadros, novos)**: o set original é
  neon saturado (escudo roxo-magenta, rachaduras ciano elétrico) — fora da
  paleta da Bíblia. Recolor procedural por HSV: roxo/magenta → bronze
  acinzentado (saturação ×0.35), ciano neon → dourado antigo, luminosidade
  preservada, silhueta e animação idênticas. **Substituição documentada**:
  `godot/scripts/hoplite.gd` agora dá preload no `hoplite_rework/`; os
  originais em `assets/sprites/hoplite/` ficam no disco como referência.
  O set `assets/sprites/sentinel/` (órfão, sem uso no código) não foi tocado.
- **Chevron de antecipação** (`hoplite.gd`, criado em código, sem tocar a
  cena): triângulo dourado pulsante (`AttackTelegraphChevron`, z 6) acima da
  lança durante o windup (0–0,38 s, antes do impacto em 0,38 s); apaga no
  golpe. O recuo da lança já existia nos quadros; faltava a cor de aviso.
- Sem mudança de dano/HP/velocidade/alcance do Hoplita.

### Sentinela de Mármore — morte com quadros + telegraph
- **Morte em desmoronamento** (`marble_sentinel.gd`): a folha
  `character_sheet.png` já trazia o desmoronamento na **linha 8** (4 células,
  corpo virando entulho) e o código só fazia dissolve. Agora o estado
  `"defeated"` toca a linha 8 em one-shot durante o dissolve (0,8 s),
  com `state_elapsed` zerado ao morrer. Linhas 3–7 da folha NÃO foram ligadas:
  são variações sutis de idle/respiração, sem significado atribuível com
  segurança — ficam como reserva.
- **Chevron de antecipação** (mesmo padrão do Hoplita): acende entre o
  anúncio do telegraph (0,32 s) e o impacto do soco (0,66 s).
- Sem mudança de dano/HP/velocidade/alcance da Sentinela.

### Oráculo Cego, Portador de Estela, Harpia de Mármore
- Verificados, não alterados: os três já têm telegraphs próprios e legíveis
  (`ForetellSigil` no Oráculo, `SlamTell` no Portador, `tell` na Harpia) e
  paleta dentro da Bíblia (o roxo do Oráculo é o roxo dos Ecos, acento pequeno).
  As pastas `enemy_archetypes/animations/*` já cobrem os estados usados.

## 5. Inimigo novo — Estátua Vigilante (catálogo, Bíblia Vol. V, Cap. 25)

- **Sprite**: `assets/sprites/vigil_statue/character_sheet.png` — mesma folha
  1000×1000 da Sentinela (células 100×100, linhas 0/1/2/8), núcleo ciano →
  dourado antigo, cinzas levemente aquecidos. Gerado por
  `tools/fase2_assets_build.py` (`build_vigil_statue`).
- **Script**: `godot/scripts/vigil_statue.gd` (`class_name VigilStatue`) —
  cópia da Sentinela com o comportamento do **Guardião da Coluna** (Vol. XV,
  Cap. 24): começa `dormant` (mais escura, imóvel, lê como cenário), desperta
  quando o jogador cruza `wake_range` (export, 260 px) ou quando é atingida;
  mais lenta (WALK_SPEED 40 vs 54). Mesmos HP 14 / dano 4 da Sentinela.
  Herda chevron de telegraph e morte em desmoronamento (linha 8).
- **Cena**: `godot/scenes/actors/vigil_statue.tscn` (cópia da cena da
  Sentinela, script + textura apontados para a Vigilante, `texture_filter = 1`).
- **Sem posicionamento**: nenhuma sala foi tocada (fora do escopo deste
  agente) — o level design decide onde instanciar a cena.
- Os outros três do catálogo (Arqueiro de Bronze, Servo Acorrentado,
  Centurião Sem Face) **não foram feitos**: derivar um arqueiro (arco, aljava,
  pose nova) ou um servo acorrentado por manipulação de pixels dos sets
  existentes não chegaria a um resultado bom; um mediano a mais não vale o
  risco de estilo. Ficam pendentes — candidato: gerar com a ferramenta de
  imagem e validar o estilo, ou arte autoral nova.

## Ferramentas e validação

- `tools/fase2_assets_build.py`: gerador (PIL/numpy). Funções principais:
  `transform_about_feet` (squash/inclinação com pivô nos pés),
  `cyan_to_gold` (ciano→dourado preservando luminosidade),
  `gold_blade` (lâmina de Eco na caixa da lâmina),
  `erase_ghost` (apaga o aço frio poupando o braço quente),
  `recolor_hoplite` (HSV roxo→bronze, ciano→dourado).
  Armadilhas encontradas e corrigidas no script: a caixa da lâmina precisa ser
  medida no quadro ORIGINAL (o recolor escurece os brilhos e quebra a
  detecção); o machado do idle/walk é um "fantasma" cinza escuro, não uma
  lâmina clara — exige caixa fixa + apagamento seletivo.
- `tools/fase2_assets_validate.py`: 0 erros, 0 avisos em 108 arquivos —
  GDScript (delimitadores, tabs, preloads/ext_resources existentes), PNGs
  (RGBA, tamanho, quadros não vazios, sem pixels neon >1% e sem magenta
  saturado >5%), guarda de arquivos proibidos (nenhum tocado: salas,
  `game_state.gd`, `echo_manager.gd`, `altar.gd`, HUD, `last_herald.gd`,
  `REWRITE-NOTES.md`, testes).
- `gdparse` não existe nesta VM — não foi possível rodar.
- **Não tocado**: `main`, `fix/cenario-chao-fundos-altar`,
  `rewrite/biblia-steam`. Nenhum push ao GitHub.

## O que só o Godot 4.7 pode validar (playtest)

1. Sensação: coyote 80 ms (antes 120 ms) — o salto deve continuar perdoando
   sem ficar "grudento"; ápice visível no topo do salto; pouso com peso
   proporcional à queda (shake até 9.0 em quedas longas — checar se não é
   forte demais com `shake_intensity` de acessibilidade em 1.0).
2. Leitura em movimento: `enter` (1,0 s ajoelhado→em pé) sem travar a luta;
   `roar` legível (inclinação + peito dourado) na janela 0,62+0,20+0,66 s;
   `death_kneel` (ajoelhado, sem colapso) + ritual do wisp por cima;
   Fase 2 dourada sem machado — checar se a lâmina de Eco lê como arma e se
   o punho com brasa não parece "mão vazia" no idle.
3. Telegraphs: chevrons do Hoplita (0–0,38 s) e da Sentinela (0,32–0,66 s)
   visíveis sem poluir; morte da Sentinela em entulho (linha 8) durante o
   dissolve.
4. Hoplita recolorido: bronze/dourado lendo como guardião da Ordem (não mais
   neon); checar em cena escura (Santuário) se o dourado não some.
5. `rest_kneel` e Estátua Vigilante: só validam quando ligados/posicionados
   (fora deste agente).
6. Rodar o suite de testes: `player_runtime_test.gd` usa as constantes por
   símbolo (ok), mas `capture_player_air_suite.gd` mede `LANDING_TIME` e
   `last_herald_contract_test.gd` exige `death[3]` — este último PRECISA de
   atualização ao ligar `death_kneel` (ver §3.4).

## Pendente (fora deste agente)

- Fiação do Arauto (§3.4) e do `rest_kneel` (§2) — coordenador/outros agentes.
- Atualização de `last_herald_contract_test.gd` para `death_kneel[3]`.
- Arqueiro de Bronze, Servo Acorrentado, Centurião Sem Face (sprites).
- Playtest dos itens acima no Godot 4.7, no PC do Murilo.
