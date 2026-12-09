# Echoes of Divinity — Fase 2, parte B: Catedral Visível

Branch: `fase2/catedral` (base `2db7cbe` da `rewrite/biblia-steam`).
Agente: Catedral Visível. Escopo: SÓ as três salas da Catedral
(`vertical_slice`, `gardens_dead`, `sanctuary_final` + seus 3 scripts).
Não toca `memory_archive`, `freedom_threshold`, `player.gd`,
`last_herald.gd`, `marble_sentinel.gd`, HUD, sistemas ou testes.

Queixa que motivou o trabalho (Murilo): "essencialmente o mesmo, só o HUD
mudou". Resposta: recomposição por sala seguindo a Bíblia §7 — Foreground →
Gameplay → Background → Skybox, cada sala com identidade própria, luz com
significado, partículas e parallax — com os assets já existentes e recursos
procedurais do Godot. Nenhum PNG novo, nenhuma arte apagada, nenhum sprite
do protagonista trocado. Paleta oficial em tudo (cinzas, bronze, mármore
branco, dourado antigo, roxo dos Ecos, vermelho profundo, azul frio).

## 0. Medições que guiaram o trabalho (antes de mexer)

- Piso pintado vs. piso real (y 298), medido por luminância nas imagens:
  - Entrada (`chamber-awakening-faceless-framed-640.png`, linha 344): o piso
    pintado estava em ~262 em mundo — **36 px acima** dos pés do jogador
    (mesmo defeito do Scriptorium, que tinha 84 px). Corrigido.
  - Nave (`gardens-fallen-colossus-framed-640.png`, linha ~468): ~290 em
    mundo — gap de ~8 px, dentro da ambiguidade da transição
    entulho→piso da imagem. Ajuste fino de +6 px.
  - Santuário (`sanctuary-last-herald-arena-framed-640.png`, linha 600):
    ~297 em mundo — já alinhado. Nada feito.
- Salto máx. do jogador: ~103 px (`JUMP_FORCE` 610, gravidade 1800).
  Nenhuma plataforma mudou de lugar; as da Nave (59 e 62 px) continuam
  alcançáveis.
- Corpo do jogador: 34 px de largura (meia-largura 17) — usado para
  conferir que toda saída continua alcançável com o centro do jogador
  dentro do portão antes da parede.

## 1. Entrada da Catedral (`vertical_slice.tscn` + `chamber_awaken.gd`)

Antes: a mesma sala do vertical slice antigo — fundo com piso pintado 36 px
acima do piso real, dois altares gigantes idênticos (2.75, ~275 px) competindo
pela atenção, saída lida como portal brilhante, sem foreground nem névoa.

Depois — identidade: **o despertar no templo**.
- **Piso alinhado**: `Backdrop` deslocado +36 px (cena e `_ready()`); o piso
  pintado (302) encontra o piso real (298). A cabeça da estátua sem rosto e
  a coroa pintada descem junto e assentam no chão.
- **Hierarquia dos altares**: o altar de lore (coroa sem dono, `EchoAltar`)
  vai de 2.75 para 1.6 (~160 px, base no piso) — o checkpoint
  (`ProgressionAltar`, 2.75) continua sendo o altar grande e dourado da sala.
  Os motes do altar de lore passam de ciano para **dourado** (a coroa é
  ouro; o azul fica só na luz da memória, `RelicLight`).
- **Saída como passagem**: o batente (`Threshold`) vai de 0.6 para 0.5, usa
  a região completa da imagem (192×256, antes cortava a base) e assenta a
  base no piso (298); `ExitLight` 0.55 → 0.45. A porta pintada do fundo é o
  arco; o batente é menor que o arco. O brilho marca o caminho sem dominar.
- **Foreground**: ruína próxima à esquerda (`ForegroundRuinWest`, região do
  `gardens-foreground-ruin`, escura, z 6) passa à frente do jogador no
  despertar; monte de entulho baixo à direita emoldura a porta.
- **Névoa**: `GroundFog` quente (gradiente dourado-acinzentado, z 2).
- **Luz com direção**: `StatueLight` fria sobre a estátua sem rosto
  (mistério, esquerda); `PilgrimLight` quente onde o Peregrino se abriga
  (segurança, (250,240)); `CanvasModulate` 0.68/0.62/0.55 → 0.70/0.64/0.58.
- **Partículas**: 10 motes dourados concentrados no feixe altar→porta
  (`_spawn_chamber_ambience`), além dos 28 existentes.
- **Preservado**: paredes laterais do fix `3a6bf5b` (faces 0 e 1120), rede
  de queda (y > 420), marcador `PilgrimSpawn` (250,298) — o NPC é de outro
  agente. `OathSeal`, `MemoryShard` e `ProgressionAltar` não mudaram de lugar.

## 2. Nave das Colunas (`gardens_dead.tscn` + `gardens_dead.gd`)

Antes: "Jardins Mortos" — colosso caído dominando, sem paredes laterais (o
mesmo bug da Entrada: dá para andar para fora do chão e cair para sempre),
portal do Scriptorium flutuando sem escada, foreground leste em cima da
arena da Sentinela, sem luz própria na arena.

Depois — identidade: **nave de colunas de mármore, luz fria de cima**.
- **Paredes laterais** (o fix pedido): `LeftWall` face x 0, `RightWall` face
  x 1600 = limite direito da câmera, mesmo padrão da Entrada (shape 16×400).
  O portão do Santuário (1511..1633) fica antes da parede; o jogador para
  com o centro em 1583, dentro do portão (centro 1572). `limit_left = 0`
  explícito no `_ready()`. Rede de queda (y > 420) no `_process()`, igual à
  Entrada.
- **Colunas em 2 planos** (kit `greek-ruin-archive-kit-v1.png`, regiões já
  usadas na cena): colunas jônicas inteiras escuras longe (z -2, x 200 e
  1560, base no piso); toco quebrado no plano médio (z -1, x 1250, na arena
  leste, entre Sentinela e Portador de Estela).
- **Escada processional**: a escada de mármore que o texto do portal
  prometia ("Uma escada de mármore sobe para o Scriptorium") agora existe —
  região da escadaria do kit, base no piso (298) e topo na galeria superior
  (177), atrás do portal (890,239). Plataformas e saltos NÃO mudaram
  (59 e 62 px; vão horizontal 12 px).
- **Arena da Sentinela**: o foreground leste saiu de cima da arena (1370)
  para emoldurar o portão (1620); `MoonLight` 0.4 → 0.5 (luz fria de cima
  sobre a arena). Inimigos não mudaram de lugar (Hoplita 560, Sentinela
  1120, Portador 1392).
- **Luz e poeira**: `CanvasModulate` 0.58/0.66/0.68 → 0.60/0.68/0.70; piso
  0.82 → 0.88; `EchoChildLight` azul suave na Criança dos Ecos (Eco próximo
  → luz); 8 brasas de bronze ao redor do santuário (o ponto quente da Nave
  é o checkpoint, não o colosso); o `RitualMotion` do santuário troca o
  secundário verde-azulado por bronze.
- **Fundo**: `GardenVista` +6 px (piso pintado 296 ≈ real 298).

## 3. Santuário do Último Arauto (`sanctuary_final.tscn` + `sanctuary_final.gd`)

Antes: o mais escuro das três salas (`CanvasModulate` 0.52 — a ressalva
antiga "pode estar escuro demais"), sem foreground, sem névoa, sem luz
própria na entrada do chefe nem na entrega do Eco.

Depois — identidade: **santuário escuro e solene, dourado só no altar e no
Arauto**.
- **Legibilidade**: `CanvasModulate` 0.52/0.55/0.62 → 0.58/0.60/0.67
  (solene, nunca ilegível). O flash da fase 2 assenta em 0.78/0.80/0.86 em
  vez de 0.70/0.72/0.78, na mesma proporção da nova base.
- **Paredes**: as `ArenaBounds` já existiam (faces x 0 e x 1280, mesmo
  padrão da Entrada) — verificadas, não duplicadas. Rede de queda (y > 420)
  adicionada por segurança.
- **Profundidade**: colunas em plano médio (z -2, x 440 e 840) emolduram o
  relevo do touro sem cobrir o rosto (o relevo vai de ~640 a ~830; as
  colunas ficam em 394..486 e 794..886); foreground escuro nas bordas
  (ruína à esquerda, entulho à direita, z 6); `GroundFog` fria (z 2).
- **Entrada do chefe** (sem quadros novos — são de outro agente): a luz
  dourada do Arauto (`RuptureLight`, 0.6 em repouso) sobe para 1.3 durante
  os 1,15 s de silêncio e assenta em 0.7 quando a luta começa. Gancho
  deixado: marcador `HeraldAwakenAnchor` em (960,240), com comentário na
  cena e no script — os quadros de entrada (ajoelhado → ergue-se) ancoram
  ali; nada aqui depende deles.
- **Fase 2**: `RuptureLight` sobe para 1.0 (o Avatar da Ordem carrega o Eco
  à mostra) junto com as ruínas que se erguem e os estilhaços existentes.
- **Entrega do Eco**: em `_on_defeated`, `EchoDeliveryMotion` (motes
  dourados, invisível até então) acende no ponto da entrega (960,180) e a
  `RuptureLight` vai a 1.8 — o ponto dourado se abre no peito do Arauto
  enquanto o wisp (`last_herald.gd`, intocado) faz o ritual.
- **Arena limpa**: nenhuma plataforma adicionada; as ruínas da fase 2
  continuam só nas bordas (315 e 1165), fora da leitura dos telegraphs.

## 4. Decisões (para o coordenador)

- **Nada de helper compartilhado de paredes aqui**: o padrão foi aplicado
  direto em cada cena, como pedido (o helper é de outro agente; quando ele
  existir, estas paredes podem migrar para ele sem mudar geometria).
- **Dois altares na Entrada**: o de lore ficou menor (1.6) e o checkpoint
  continua grande (2.75) — hierarquia visual, não dois checkpoints.
- **Nave: o chão vai até 1750, mas a câmera e a parede param em 1600** —
  os 150 px finais são margem visual do fundo, como já era antes (o limite
  da câmera já era 1600). Não mexi no limite para não reenquadrar a sala.
- **`load_steps` dos `.tscn`**: incrementado pelo nº de recursos
  adicionados (o valor já não batia `ext+sub` nos arquivos originais; é só
  dica de progresso do loader, sem efeito em runtime).
- **Cores**: Memória=azul mantido na luz da relíquia da Entrada, no portal
  do Scriptorium e na Criança dos Ecos; Liberdade=roxo não aparece nestas
  salas (nenhum elemento roxo novo); dourado = altar/Ordem/Arauto.
- **Sem mudança de balanceamento, dano, HP ou geometria de saltos.**

## 5. Validação (sem Godot na VM)

`/tmp/validate_fase2_catedral.py` — **83 cheques, todos OK**:
- só os 6 arquivos permitidos no diff; nenhum binário novo;
- GDScript: tabs, delimitadores balanceados (3 scripts);
- todas as `ext_resource`/`sub_resource` resolvem; parents e instances
  resolvem nas 3 cenas;
- pisos pintados alinhados (Entrada 302, Nave 296, Santuário 297 vs. 298);
- paredes com faces em 0 / limite da câmera; saídas alcançáveis com o
  centro do jogador dentro do portão antes da parede (4 portões);
- saltos da Nave (59/62 px < 103), vão de 12 px, MemoryShard alcançável;
- bases dos novos sprites no piso; busto entre altar e relíquia; colunas do
  Santuário fora do rosto do relevo; rubble leste fora do Arauto.
- `gdparse` **não está disponível** nesta VM (não instalado).

## 6. O que só o Godot 4.7 pode validar (playtest)

- **Leitura visual das três salas**: a Entrada lê como despertar no templo
  (e não como a câmara antiga)? A Nave lê como nave de colunas (e não como
  jardim)? O Santuário está solene mas legível — ou ainda escuro demais?
- **Foreground em movimento**: as ruínas passam à frente do jogador sem
  esconder ataques, inimigos ou o HUD? A ruína oeste da Entrada cobre as
  pernas do jogador no spawn por um instante — aceitável ou incômoda?
- **Parallax**: as colunas novas (z -2/-1) deslizam certo contra o fundo?
  A escada processional fica atrás do portal sem parecer flutuar?
- **Névoa e motes**: o `GroundFog` não embaça os telegraphs do Arauto? Os
  motes dourados da Entrada e as brasas da Nave têm densidade certa?
- **Luz da entrada do chefe**: o foco dourado (0.6 → 1.3 → 0.7) marca o
  Arauto sem ofuscar? Na fase 2, o dourado 1.0 + flash compete com a
  leitura dos ataques geométricos?
- **Entrega do Eco**: os motes dourados + luz 1.8 no ponto da entrega
  combinam com o ritual do wisp, ou brigam com ele?
- **Fluxo**: Entrada → Nave → Santuário sem travar; retorno Nave → Entrada
  dispara com o jogador encostado na parede esquerda; o portão do
  Santuário abre com o centro do jogador dentro dele (margem de 11 px);
  a rede de queda não dispara à toa (só acima de y 420).
- **Escala**: o altar de lore da Entrada em 1.6 ainda lê como altar, ou
  ficou pequeno demais perto do checkpoint? O busto entre altar e relíquia
  não parece um terceiro altar?
- **Suite de testes**: os testes antigos (§5 do REWRITE-NOTES) continuam
  falhando por desenho — nada aqui muda isso; a migração é de outro agente.

## 7. Pendências (não são desta parte)

- Quadros de entrada/derrota do Arauto (outro agente; gancho em
  `HeraldAwakenAnchor`).
- NPC Peregrino no `PilgrimSpawn` (outro agente; a luz quente já marca o
  lugar).
- Helper compartilhado de limites de sala (outro agente; paredes aqui já
  seguem o padrão exato para migrar).
- Teste em Godot 4.7 de tudo no §6.
