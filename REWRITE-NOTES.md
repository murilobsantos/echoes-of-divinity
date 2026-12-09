# Echoes of Divinity — Notas da Reescrita (Fase 1: Bíblia → Steam)

Branch: `rewrite/biblia-steam` (base `6b3d0e9`, ponta de
`fix/cenario-chao-fundos-altar`). Meta da fase: demo jogável de 25–45 min +
base para a página Steam — **não** o jogo completo.

Referência: `BIBLIA-ESPEC.md` (especificação da Bíblia, 1.853 linhas).
Decisões de Murilo em 2026-12-09 (lei para toda a reescrita):

1. Em contradição na Bíblia, seguir o que parecer melhor (registrado aqui).
2. Último Arauto = primeiro chefe, concede o Eco da Ordem.
3. Primeira região reconstruída como Catedral da Ordem, reaproveitando as 5
   salas atuais como base de layout.
4. Protagonista SEM nome — "O Vaso" era só um nome teórico; o jogador escreve
   a história do personagem. Remover o nome da UI e dos textos; manter o sprite.
5. Escopo = demo pública de 25–45 min + página Steam.

## 1. O que a Fase 1 entregou

### Fundação (sistemas, save, Ecos, altar)
- `game_state.gd`: `SAVE_VERSION` 6 → 7 (migração defensiva de saves v6;
  mesmos campos). Checkpoint padrão = Entrada da Catedral
  (`vertical_slice.tscn`, `(130, 298)`). Catálogo de eventos documentado no
  topo + constantes `EVENT_ECHO_ABSORBED`, `EVENT_ALTAR_RESTED`,
  `EVENT_BOSS_STARTED`. `VALID_ECHOES` intacto.
- `EchoManager` (novo autoload, `godot/scripts/systems/echo_manager.gd`):
  runtime apenas; persistência continua no GameState. `absorb_echo()`,
  `apply_echo()`, afinidade só como contador de uso por Eco (sem efeito de
  gameplay ainda; não persistida).
- `EchoData` / `BossData` (`godot/scripts/data/`): classes Resource com os
  campos que a Bíblia pede. Nenhum `.tres` criado nesta fase — os dados do
  Arauto/Eco da Ordem vivem como `@export`/constantes nos scripts (migração
  para `.tres` é Fase 2).
- Altar (`godot/scripts/systems/altar.gd`, `class_name Altar`, + prefab
  `godot/scenes/world/progression_altar.tscn` reescrito): descansar cura
  (via `player.rest_at_checkpoint()`), grava checkpoint **na posição do
  altar** (mudança deliberada de semântica — antes era a posição do jogador),
  emite `rested` + `altar_rested`. Interação por proximidade + `eod_interact`.
  Luz dourada (Bíblia: altar = luz dourada). **A loja de upgrades/relíquias
  saiu do altar** (a Bíblia §6.4 define descanso, não compra);
  `purchase_upgrade`/`purchase_relic` continuam no GameState — onde a loja
  vive agora é decisão da Fase 2.

### Catedral da Ordem (5 salas, `world_graph.gd` reescrito)
| ID | Cena | Título | Papel |
|---|---|---|---|
| `entrada` | `vertical_slice.tscn` | Entrada da Catedral | Despertar; ensina mover/atacar sem tutorial escrito |
| `nave` | `gardens_dead.tscn` | Nave das Colunas | Exploração + combate; mini-chefe Sentinela de Mármore (elite) |
| `scriptorium` | `memory_archive.tscn` | Scriptorium da Ordem | Descoberta (decisão do códice da Ordem) |
| `santuario` | `sanctuary_final.tscn` | Santuário do Último Arauto | Arena do chefe |
| `limiar` | `freedom_threshold.tscn` | Limiar | Contemplação pós-chefe + saída futura (selada) |

Arestas: `entrada↔nave`, `nave↔scriptorium`, `nave↔santuario` (trancada até
a Sentinela cair), `santuario↔limiar` (portão `boss_ultimo_arauto`: exige
`is_boss_defeated("ultimo_arauto")`), `scriptorium↔entrada` (atalho, libera
após visitar o scriptorium e decidir o códice). Transições usam o padrão
existente (`GameState.transition_to` → `SceneTransitionDirector`).
Trabalho visual da branch-base preservado: fundos `*-framed-640.png`, chão
texturizado, CanvasModulate/luz, parallax 0.25/0.55, névoa e motes.
Inimigos: só os existentes (Hoplita, Portador de Estela, Oráculo Cego,
Harpia de Mármore, Sentinela de Mármore). Altar instanciado na entrada
(`catedral_entrada`) e no santuário (`catedral_santuario`, acende dourado
pós-chefe). Marcador `PilgrimSpawn` na entrada — o NPC Peregrino é Fase 2.

### Último Arauto — primeiro chefe
- Framework da Bíblia: Entrada (câmera foca, véu, 1,15 s de silêncio,
  `awaken()`) → Fase 1 (lento, pesado, preciso; golpes horizontais/verticais,
  carga, rugido; telegraphs — respirar → casco → cabeça → investida) →
  Transição (o Eco rompe o corpo) → Fase 2 Avatar da Ordem (mais rápido,
  ataques geométricos, arena reage) → Derrota (emite `defeated`) → Entrega
  do Eco (absorção) → epílogo "ATRAVESSAR O LIMIAR".
- `awaken()` agora emite `boss_started` e espera 1 s antes de agir (o
  erguer-se ajoelhado completo precisa de quadros novos — Fase 2).
- Identidade visual alinhada à Ordem: fissuras/aura/efeitos **dourados**
  (o ciano antigo era Memória — corrigido em `last_herald.gd`).
- Ponto único de concessão do Eco: `sanctuary_final.gd::_on_defeated`
  (sinal `defeated` → `mark_boss_defeated("ultimo_arauto")` →
  `EchoManager.absorb_echo("Ordem")`, com guarda anti-dupla-concessão).
  O chefe só emite o sinal; nunca marca derrota nem concede Eco.
- Vulnerabilidades: pernas, cabeça, costas. Vencível sem Eco (a luta não
  exige Eco; `react_to_echo` só dispara se o jogador usar um Eco na fase 2).

### Eco da Ordem — primeira habilidade
- `EchoOrder` (`godot/scripts/echoes/echo_order.gd`): fonte única dos
  números/identidade — ID `Ordem`, verbo `romper`, dourado, custo 5,
  Ruptura base 2 + rank de upgrade.
- Habilidade = Ruptura da Ordem (golpe frontal em área, já existia em
  `player.gd` como `_start_echo_cast("Ordem")`); transformação visual =
  `_build_order_marks()` (brasão + marcas douradas via `set_echo("Ordem")`).
- **Bug corrigido**: `use_echo_ability()` caía no ramo `"Ordem"` com
  `active_echo == "Nenhum"` e lançava a Ruptura antes de o jogador possuir
  o Eco. Agora há guarda (`ability_rules.can_use_echo()`). O fallback de
  `normalized_echo()` para `"Ordem"` foi mantido de propósito
  (`player_components_test.gd` exige determinismo) e não serve como guarda.

### Fluxo e UI
- Menu: Novo Jogo → Entrada da Catedral (com confirmação); Continuar →
  `GameState.get_continue_scene()` (lê o estado, não caminho fixo). Pausa →
  "Retornar ao Altar" usa o mesmo caminho.
- HUD: Vida (Essência), Energia (Vigor), Eco equipado (rótulo + sigilo, com
  a cor canônica do Eco) e **Fragmentos** (novo contador). HUD só mostra.
- Protagonista sem nome: "O Vaso" removido de `main_menu.tscn`
  ("O PANTEÃO CAIU. OS ECOS AINDA ESCUTAM." / "INICIAR UMA NOVA
  JORNADA?"), `game_hud.gd`, `README.md` e das strings de UI das 5 salas
  (abertura, diálogos, checkpoints, mortes — morte canônica: "O Eco se
  dispersa..."). Identificadores internos (`set_vessel_stage`,
  `vessel_stage`, assets `assets/sprites/vessel_rework/`, docs internos
  como `Todo.md` e `ATTRIBUTIONS.md`) foram mantidos — renomear quebraria
  referências sem benefício ao jogador. Levantamento completo das 393
  ocorrências de "Vaso"/"vessel" no repo estava em `/tmp/vaso-occurrences.txt`
  (gerado durante a fase; não commitado).

## 2. Fluxo jogável da demo (ponta a ponta)

Menu → Novo Jogo → Entrada da Catedral (aprender mover/atacar, altar,
decisão do códice no Scriptorium é opcional) → Nave das Colunas (combate,
Sentinela de Mármore como mini-chefe destranca o Santuário) → Santuário do
Último Arauto (chefe, 2 fases) → Eco da Ordem absorvido (transformação
dourada + Ruptura) → epílogo → Limiar (contemplação; saída futura selada)
→ save no altar → Continuar retoma do checkpoint.

## 3. Decisões do coordenador onde a Bíblia é vaga

- **Vila dos Peregrinos fora da Fase 1**: a Bíblia a lista como hub
  indispensável (§9.2), mas a Fase 1 cobre Catedral + chefe + Eco + save.
  O Peregrino aparece como NPC na Entrada na Fase 2; a Vila vira região
  própria depois. Só o marcador `PilgrimSpawn` ficou nesta fase.
- **Parry fora da demo**: a Bíblia o define como "extremamente difícil,
  extremamente recompensador, não obrigatório". O contra-ataque da Ordem
  nesta fase é a Ruptura (golpe pesado), não um parry.
- **Círculo de Eco para a Vida**: não implementado (arte/animação nova);
  a barra atual com trail cumpre o HUD mínimo.
- **Scriptorium**: decisão do códice da Ordem (absorver/destruir/ignorar,
  mesmas recompensas em Fragmentos do arquivo antigo); parede falsa só abre
  com o Eco da Memória — sem ele, o segredo fica selado (opcional).
- **Fase 2 do Arauto**: sem quebrar o machado nem lutar com os chifres
  (exemplo do Vol. XXII, Cap. 15) — precisa de animação nova; a fase 2
  atual é mais rápida, com ataques geométricos e follow-ups.
- **Derrota do Arauto**: usa os quadros de morte existentes (colapso); a
  encenação da Bíblia (para, olha, põe a arma no chão, ajoelha, o Eco
  abandona o corpo) precisa de animação nova — Fase 2.
- **Mini-chefe sem escala numérica**: `marble_sentinel.gd` tem HP 14 e dano
  4 fixos, sem vars exportadas — a condição de elite é posicional/narrativa.
- **Saves antigos** com `defeated_bosses: ["last_herald"]` não abrem o
  portão do Limiar (id mudou para `"ultimo_arauto"`) — só afeta saves de dev.
- **Scripts novos sem `.uid`**: o Godot 4.7 gera na primeira importação —
  nenhum `.uid` foi fabricado.
- **Script órfão**: `godot/scripts/world/progression_altar.gd`
  (`ProgressionAltar`, loja antiga) permanece no disco sem uso; remoção é
  decisão de limpeza (Fase 2).
- **Salas do mapa antigo** (`root_crypt`, `ossuary`, `broken_agora`,
  `memory_annex`, `wind_crypt`, `processional_bridge`, `herald_approach`)
  continuam no disco, fora do grafo — são base para regiões futuras, não
  lixo; não foram apagadas.

## 4. O que ficou para a Fase 2

- **Migrar os testes** (o suite codifica a vertical slice antiga — ver §5).
- Vila dos Peregrinos (hub) + NPC Peregrino + Escriba/Ferreiro; diálogos
  curtos (máx. 20 linhas).
- Áudio definitivo: órgão/coral da Catedral, música de chefe por fase,
  leitmotiv da Ordem, assinatura de 3 notas na absorção.
- `.tres` de `EchoData`/`BossData` (Eco da Ordem, Último Arauto) e
  `AttackData`.
- Animação de entrada do Arauto (ajoelhado → ergue-se), derrota canônica
  (ajoelha, arma no chão), fase 2 quebrando o machado.
- Ritual de descanso completo (§6.4): ajoelhar, câmera, música, inimigos
  reaparecendo ao descansar, opções do menu de descanso.
- Afinidade ligada aos casts reais + persistência; efeitos de
  afinidade/corrupção (Vol. XXI).
- Loja de upgrades/relíquias (novo lar, fora do altar).
- Círculo de Eco para a Vida; interface reagindo ao Eco dominante; menus
  como códice; tela/sequência de morte canônica.
- `world_map_overlay._objective_room()` alinhado aos ids novos do grafo
  (hoje retorna `""` — seguro, sem marcador de objetivo).
- Inimigos do catálogo sem cena: Arqueiro de Bronze, Estátua Vigilante,
  Servo Acorrentado, Centurião Sem Face (precisam de sprites).
- Escala numérica da Sentinela de Mármore como elite (vars exportadas).

## 5. Testes — estado conhecido (não migrados nesta fase)

Estes testes codificam o comportamento antigo e **vão falhar por desenho**
até serem migrados — não é regressão acidental:

- `vertical_slice_flow_test.gd`: espera 12 salas? Não — espera transições
  antigas (`ARCHIVE_SCENE == broken_agora`, Limiar → `herald_approach`),
  cast `as ProgressionAltar` + `_on_body_entered`/`_open`/`_close` e
  checkpoint na **posição do jogador** `[900, 304]` (nova API: `Altar.rest()`,
  checkpoint na posição do altar).
- `world_graph_test.gd`: espera 12 salas, rotas `chamber → sanctuary`,
  `_objective_room(["gardens"]) == "ossuary"`, adjacências das salas
  genéricas.
- `accessibility_contract_test.gd`: espera `ShopLayer/Panel` no prefab do
  altar (removido) e lê `progression_altar.gd` antigo.
- Possível impacto indireto (verificar ao migrar): `capture_expanded_rooms`,
  `level_design_metrics_test`, `persistence_input_contract_test`,
  `playtest_telemetry_test`, `visual_capture_driver` (referenciam salas
  antigas do grafo).
- Devem continuar passando: `player_components_test.gd` (fallback de
  `normalized_echo` preservado), `prop_frame_animation_test.gd`
  (`FrameAnimator`/`AltarVisual` preservados), `last_herald_contract_test.gd`
  (API do chefe intacta — `awaken()` ganhou 1 s de cooldown antes do
  primeiro ataque; verificar timing se o teste for sensível a isso),
  `gardens_echo_collection_test.gd` (`player.set_echo` intacto).

## 6. Validações feitas (sem Godot na VM)

- Python: sintaxe GDScript básica (delimitadores, indentação por tabs),
  `ext_resource`/`sub_resource` das cenas alteradas resolvem para arquivos
  existentes, transições apontam só para salas do grafo, títulos `set_area`
  canônicos, `absorb_echo("Ordem")` só no santuário, entrada sem escolha de
  Eco, autoload `EchoManager` único no `project.godot`.
- `git diff` revisado: só arquivos da Fase 1 mudaram; `main` e
  `fix/cenario-chao-fundos-altar` intocadas.

## 7. O que só o Godot 4.7 pode validar

- Abrir o projeto e rodar o fluxo completo (menu → entrada → nave →
  santuário → chefe → Eco → limiar → altar → Continuar).
- Instanciação real das cenas (incl. `altar_id` como override de
  instância), portões/portal em runtime, trigger do chefe (x ≥ 520),
  absorção aplicando o Eco ao vivo, `rest()` curando e salvando.
- Intensidade da luz com CanvasModulate (Santuário pode estar escuro
  demais — já era ressalva da leva anterior), legibilidade do HUD
  (linha FRAGMENTOS), mapa (M) com os novos limites.
- Rodar o suite de testes e migrar os listados no §5.
- Playtest: luta vencível sem Eco, fase 2 legível, epílogo → Limiar,
  reentrada no santuário pós-chefe sem travar.
