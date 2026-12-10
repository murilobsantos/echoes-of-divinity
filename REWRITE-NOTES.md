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
- **Rugido (novo)**: quando o jogador chega a < 78 px, o Arauto ruge —
  dano 1 + empurrão, cooldown 6 s; ensina espaçamento sem punir com dano
  alto. Usa quadros de idle inclinados + anel de choque (sem arte dedicada).
- **Telegraph da investida em 3 batidas** (Bíblia Vol. XXII, Cap. 6):
  respirar (peito infla) → bater o casco (poeira aos pés) → abaixar a
  cabeça (inclinação) → investir. Poses, não quadros novos.
- **Transição (50% HP)**: o Arauto **quebra o próprio machado** (3 lascas
  de bronze caem e somem) e vira Avatar da Ordem — marcas procedurais:
  2 lascas douradas de chifre, 2 brilhos nos olhos, 3 rachaduras douradas
  no torso. DECISÃO (Vol. XXII, Cap. 15, duas opções): na Fase 2 ele luta
  com o Eco, não com os chifres — os chifres são só marca visual.
  Fase 2: startups ×0,82, recoveries ×0,85, telegraphs dourados.
- **Derrota e ritual de absorção**: `_begin_defeat()` põe a arma no chão
  (`DroppedAxe`, fica na cena), desarma colisão/hitbox e toca os quadros
  de colapso — mas `defeated` NÃO é emitido ali. Depois dos quadros, o
  wisp dourado do Eco sai do peito (brasão + losango + anel), **sobe**
  (0,7 s) → **resiste/observa** (1,3 s: hesita, treme, aproxima-se até
  90 px) → **escolhe o portador** (mergulha no jogador) → explosão
  dourada → só então `defeated.emit` → a sala concede o Eco. Fallback de
  tempo garante o fim do ritual. Depois da absorção, o corpo se dissolve
  em luz dourada (alfa → 0,55 em 2 s). **Tensão honesta com a Bíblia**:
  os quadros de morte existentes terminam com o corpo prostrado
  (`death[3]`, exigido pelo teste de contrato) — o "não cai" literal
  (só ajoelhar) precisa de arte nova de morte + atualização do teste
  (Fase 2); as batidas (para, olha, arma no chão, quadros 1–2 como o
  ajoelhar) e a dissolução em luz carregam a ideia por enquanto.
  O cartão de epílogo aparece ~4,7 s após o golpe final (1,35 s de
  colapso + ~3,25 s de ritual + 1,45 s da sala) — validar o ritmo no
  playtest.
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
- **Golpe pesado carregado**: DECISÃO (integração, Fase 1) — o pesado NÃO
  é travado pelo Eco. O prólogo ensina o ataque carregado (§9.2: "combo de
  3 golpes, ataque carregado" é indispensável desde o início), então
  travá-lo tiraria uma ferramenta básica do jogador até o chefe. Com a
  Ordem, o pesado vira o verbo da Ordem: ganha o decreto dourado
  (`EchoOrder.spawn_heavy_burst`) e seus números vêm de `EchoOrder` via
  `PlayerAbilityRules` (`order_heavy_damage/knockback/charge_time`).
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
- Animação de entrada do Arauto (ajoelhado → ergue-se, estado ENTERING),
  derrota canônica (só ajoelhar, sem colapso — exige arte nova de morte +
  atualização do teste de contrato), quadros de rugido e de Fase 2 sem o
  machado.
- Multiplicadores de vulnerabilidade do Arauto (pernas/cabeça/costas —
  precisa de posição de impacto no combat_hitbox/dispatcher).
- Unificar os 3 dourados levemente diferentes no código (chefe usa
  `(0,93; 0,68; 0,28)` / `(1,0; 0,8; 0,45)`; `EchoOrder.COLOR` é
  `(0,9; 0,66; 0,27)`).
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
  primeiro ataque; a emissão de `defeated` agora é diferida pelo ritual
  de absorção (~3,25 s), mas as asserções não dependem do sinal:
  `is_defeated` é setado por `combat_actor` ao zerar o HP, o estado
  DEFEATED é setado em `_begin_defeat`, e o quadro final de morte é
  checado a 0,78 × DEATH_DURATION, antes do wisp nascer),
  `gardens_echo_collection_test.gd` (`player.set_echo` intacto).
- Correções de integração aplicadas após os relatórios dos agentes
  (não são decisões de design): `EchoOrder.rupture_damage` voltou a ser
  `static` (o agente do chefe a tornara instância por engano — quebraria
  a chamada `EchoOrder.rupture_damage()`); `_absorb_echo()` do scriptorium
  renomeado para `_absorb_fragment()` (função local do códice, sem relação
  com a absorção de Eco); últimos "Vaso" em comentários limpos.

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

## 8. Playtest 2026-12-09 — queda para fora da Entrada (corrigido)

- Achado do Murilo ao rodar a Fase 1: o personagem sumia da tela porque
  caía do mapa por uma brecha no chão no canto da sala, onde a câmera
  trava (limite esquerdo x 0). Causa: o chão da Entrada começa em x 0 e
  não havia nenhuma parede lateral — a câmera parava em 0, mas o
  personagem continuava andando para a esquerda, fora do chão, e caía
  para sempre fora da tela. Não havia detecção de queda na sala.
- Correção (commit `3a6bf5b`, branch `rewrite/biblia-steam`):
  `LeftWall` (face em x 0) e `RightWall` (face em x 1120) em
  `vertical_slice.tscn`, sub-recurso `WallShape` (16×400); a saída para
  a Nave (x 1005..1075) fica antes da parede direita. Rede de segurança
  em `chamber_awaken.gd`: se o jogador passar de y 420, o fluxo de
  morte/retorno ao checkpoint é acionado.
- Padrão latente nas outras salas: Nave, Santuário e Arquivo também não
  têm paredes laterais (câmera trava em 0 à esquerda em todas). O Limiar
  tem a brecha de propósito, com FallZone. Fase 2: considerar um helper
  compartilhado de limites de sala ou repetir as paredes por sala.

## 9. Playtest 2026-12-09 — fluxo travado: portal em loop + selo da Ordem (diagnóstico)

- Achado do Murilo: (1) o portal de pedra da Entrada o jogava numa
  "câmara das raízes" em looping, sem conseguir chegar ao chefe; (2) numa
  sala verde escura com colunas, um Stele-Bearer à esquerda e um selo/feixe
  dourado à direita com a legenda "O caminho responde ao Eco da Ordem.",
  sem conseguir passar. O HUD já mostrava "ECO · Memória" na Entrada.
- Diagnóstico (verificado no repo E no PC dele via Tailscale/SSH): Murilo
  estava testando a branch `main` (jogo antigo), não a `rewrite/biblia-steam`.
  Provas: `git branch --show-current` no PC = `main`; o save dele é versão 6
  (SAVE_VERSION da `main`; a reescrita usa 7), com `visited_rooms`
  `["chamber","gardens","root_crypt","ossuary"]` (ids do grafo antigo) e
  `echo: "Memória"`; a sala verde é `world/root_crypt.tscn` ("CRIPTA DAS
  RAÍZES": SteleBearer em (790,304), EastGate com selo dourado da Ordem,
  atmosfera verde escura, layout `crypt_steps`) — inalcançável na reescrita
  (não está no novo WorldGraph; nenhum caminho carrega a cena).
- Os dois bloqueios são o desenho do jogo antigo (`main`): o altar da Câmara
  deixava escolher UM Eco (Ordem/Memória/Liberdade) e a saída exigia um Eco;
  ele escolheu Memória. O grafo antigo leva Jardins → Cripta das Raízes, cujo
  portão leste exige o Eco da Ordem (que ele não tem) — só resta voltar para
  os Jardins, em loop. O caminho ao Santuário exigia Liberdade
  (`wind_crypt`), e o jogo antigo só permitia carregar um Eco por vez: a
  dependência circular (Ordem antes do chefe que concede a Ordem) é do jogo
  antigo. A `main` NÃO será corrigida — está superada pela reescrita.
- Fluxo da reescrita verificado por leitura de código (sem Eco antes do
  chefe): Entrada → Nave sem exigência; Nave → Santuário exige só a
  Sentinela de Mármore derrotada (HP 14, sinal `defeated` emitido);
  Nave → Scriptorium sem exigência; Scriptorium → Entrada exige só a decisão
  do códice; Santuário → Limiar exige o chefe derrotado; o chefe concede a
  Ordem num ponto único (`sanctuary_final._grant_order_echo` →
  `EchoManager.absorb_echo("Ordem")`); o Limiar tem retorno ao Santuário e
  portão futuro selado com prompt, sem exigência de Eco.
- Correção aplicada (commit abaixo, branch `rewrite/biblia-steam`):
  `game_state._migrate_profile` — save pré-reescrita (versão < 7) migra para
  um perfil NOVO (Eco "Nenhum", checkpoint na Entrada (130,298), sem chefes/
  colecionáveis/fragmentos/upgrades/relíquias), em vez de preservar o Eco
  antigo. Sem isso, o save dele (Memória, checkpoint na Nave) faria a demo
  começar com Eco e no meio do caminho — quebrando o desenho (primeiro Eco
  = Ordem, do Arauto). Saves da reescrita (versão 7) migram normalmente.
- Pendente (ação do Murilo, não de código): trocar para a branch da reescrita
  no terminal dele (`git checkout rewrite/biblia-steam`) e rodar o projeto
  a partir do menu (F5). O "Continuar" com o save antigo agora começa a demo
  do zero, como desenhado. As cenas `world/*` do grafo antigo
  (`root_crypt`, `votive_ossuary`, etc.) e o `world_map_overlay` (que ainda
  referencia os ids antigos) estão órfãos na reescrita — conteúdo morto,
  inalcançável em runtime; decidir na Fase 2 se remove ou reaproveita.

## 10. Playtest 2026-12-09 — Scriptorium desconexo (corrigido, sem commit)

**Correção importante de diagnóstico:** o print que parecia a "Entrada" era na
verdade o **Scriptorium** (`memory_archive.tscn`, alcançado pelo portal da
Nave). Provas: o fundo é a pintura do arquivo (estantes + porta escura
central), e só essa sala tem Oráculo Cego + Hoplita + três galerias +
parede falsa. O rótulo "Entrada" na barra do editor é o nome da cena de
lançamento e não atualiza nas transições — não é o nome da sala. A Entrada
(`vertical_slice.tscn`) não tem nenhum desses elementos.

**Problemas (relato do Murilo: "colisão, esse 'portal' gigantesco, desconexo"):**

1. **Colisão — parede falsa na rota da escalada.** A `FalseWall` (30×126,
   em (450,66)) ficava exatamente na zona de pouso do salto galeria do meio
   → superior: o jogador batia numa parede invisível no meio do salto.
   A parede é um segredo, não um obstáculo da rota principal.
2. **"Portal" gigantesco.** Não era um nó só: era o empilhamento da porta
   escura pintada no fundo + `FalseWall` + galerias do meio/superior +
   contraforte escuro + faixa roxa — uma massa escura contínua ocupando
   metade da sala.
3. **Piso pintado desalinhado do piso real.** O fundo (`ArchiveVista`,
   em y 84) terminava em y 264, com o piso pintado em ~214, enquanto o
   piso com colisão está em 298 — 84 px de faixa escura e vazia embaixo.
4. **Oráculo + Hoplita lado a lado.** O Hoplita perseguia sem limite de
   altura nem de distância: seguia o jogador para cima das galerias e
   acampava sob a plataforma, ao lado do Oráculo Cego (parado, que lê
   como NPC inofensivo de lanterna — mas é um inimigo de projéteis).
5. **Escada que não leva a lugar nenhum.** O `CollapsedAccess` (escada
   caída decorativa) flutuava sem registrar com a escalada real; as
   galerias eram escuras demais para ler como caminho.
6. **Altar do checkpoint gigante.** O `ArchiveShrine` usava o altar em
   escala 2.75 (~275 px, altura da sala), maior que o códice (o objetivo
   da sala, em 1.3).

**Correção (arquivos alterados, ainda NÃO commitados — ver §10.1):**

- `godot/scenes/memory_archive.tscn`:
  - `ArchiveVista`: escala (1.12, 1.12), posição (320, 154) — o piso
    pintado (~299.6) encontra o piso real (298); o topo do fundo fica em
    -47.6 (a câmera chega a -80 só no topo da escalada — 32 px de
    parallax escuro no limite, lendo como céu; aceitar por enquanto).
  - `EmbeddedCatalogue` → (84, 292) e `CollapsedAccess` → (286, 227):
    re-registrados com o fundo deslocado; a escada caída agora fica atrás
    do vão entre as galerias inferior e do meio, como pista visual da rota.
  - `FalseWall` → (610, 66), `MemoryReveal` → (610, -58),
    `FalseWallHint` → (560, 70), `SecretLight` → (610, -40): o segredo
    saiu da rota da escalada para o canto superior direito — só bloqueia
    o salto do segredo (o propósito dele). O caminho códice → saída
    superior fica livre (o jogador entra no `ForwardGate` em x 578, antes
    da parede em 594). A memória continua alcançável no ápice do salto a
    partir da galeria superior (pés -45, área y -112..-4).
  - `ArchiveShrine`: escala 2.75 → 1.6, offset (0,-44) → (0,-55) (base no
    piso); luz e motes acompanharam ((0,-80) e (0,-70)).
  - Legibilidade (hierarquia gameplay > fundo): `CanvasModulate`
    (0.6,0.58,0.7) → (0.68,0.65,0.75); piso `FuneraryFloor` 0.8 → 1.0;
    `Stone` 0.035 → 0.09; arquitetura das galerias 0.72–0.8 → 0.86–0.88;
    suportes/contrafortes 0.033–0.038 → 0.11–0.12; livros 0.42–0.48 →
    0.58–0.62; `CollapsedAccess`/`EmbeddedCatalogue` 0.37–0.42 → 0.5–0.55.
  - Plataformas e saltos NÃO mudaram de lugar: os três saltos são de 80 px
    (salto máx. do jogador: 103 px com `JUMP_FORCE` 610 e gravidade 1800),
    e os vãos horizontais têm sobreposição — a escalada funciona; o que
    faltava era legibilidade, não geometria.
- `godot/scripts/hoplite.gd`: o Hoplita agora só persegue no mesmo nível
  (`CHASE_HEIGHT` 70 px) e perto do posto (`LEASH_DISTANCE` 160 px do
  spawn, registrado em `_ready`); longe do posto, volta para casa. Sem
  isso ele acampava sob a plataforma do jogador ao lado do Oráculo. O
  comportamento vale também para o Hoplita da Nave (posto em (560,298)):
  ele deixa de atravessar a Nave inteira atrás do jogador. Oráculo Cego
  mantido em (338,296); Hoplita mantido em (560,298) — separados por ≥
  100 px quando o Hoplita está no posto.

**Validação:** `/tmp/validate_scriptorium_fix.py` — 57 cheques (referências,
posições, saltos, parede fora da rota, saída alcançável, memória
alcançável, alinhamento do piso, sintaxe básica) — tudo OK. `gdparse` não
está instalado nesta VM. Só o Godot 4.7 pode validar em runtime: leitura
da sala, a escalada, o segredo (revelar com Memória, tocar a parede,
pegar a memória) e o comportamento do Hoplita.

### 10.1 Bloqueio: commit e sincronização pendentes de confirmação

O trabalho acima está pronto nos arquivos, mas NÃO foi commitado nem
sincronizado para o PC do Murilo: o bundle de volta do PC dele
(`sync-back.bundle`, com o merge `fa42142`) falhou numa checagem de risco
de execução do ambiente, e a orientação é não rodar comandos git sobre
esse conteúdo sem confirmação. Antes de commitar/sincronizar, o Murilo
precisa confirmar que pode prosseguir com as operações git sobre o estado
mesclado (`fa42142` + este fix). Arquivos do fix: `godot/scenes/
memory_archive.tscn`, `godot/scripts/hoplite.gd` (este arquivo).

## 11. Fase 2 (2026-12-09) — Catedral visível + assets; sistemas pendentes

Autorização do Murilo: continuar a Fase 2 e refazer/melhorar assets conforme
o julgamento do agente — incluindo personagens e movimento. Restrição: o
sprite do protagonista (cabelos brancos, rework detalhado) só pode ser
melhorado/estendido, nunca ter a identidade trocada; outros personagens e
inimigos com mais liberdade; paleta oficial da Bíblia em tudo.

Trabalho em 3 frentes paralelas (worktrees `fase2/sistemas`,
`fase2/catedral`, `fase2/assets`, base `2db7cbe`), integradas por merge
nesta branch. **Atenção — Parte A NÃO entregue (ver §11.3).**

### 11.1 Parte B — Catedral visível (branch `fase2/catedral`, 4 commits)

- `a5a9353` Entrada: piso pintado estava 36 px acima do piso real
  (mesmo defeito do Scriptorium) — corrigido; altar de lore 2.75 → 1.6;
  motes de ciano para dourado; saída reenquadrada como passagem (batente
  0.5, base no piso, luz contida); foreground (ruína oeste + entulho
  leste), névoa quente, luz fria na estátua sem rosto / quente no abrigo
  do Peregrino, 10 motes dourados no feixe altar→porta. Paredes do fix
  `3a6bf5b`, rede de queda e `PilgrimSpawn` preservados.
- `2f8224f` Nave: paredes laterais no padrão da Entrada (faces x 0 e
  x 1600; portão do Santuário alcançável antes da parede), `limit_left`
  explícito e rede de queda — fecha o bug do playtest. Colunas em 2 planos
  + escada processional de mármore (a que o texto do portal prometia);
  arena da Sentinela legível (foreground leste removido de cima da arena,
  MoonLight 0.4 → 0.5, luz azul na Criança dos Ecos, brasas de bronze).
  Inimigos sem mudança de lugar; saltos de 59/62 px intactos.
- `891731d` Santuário: `CanvasModulate` 0.52 → 0.58 (ressalva antiga),
  flash da fase 2 recalibrado; `ArenaBounds` já existiam (0/1280) —
  verificadas; rede de queda adicionada; colunas em plano médio sem
  cobrir o relevo, foreground escuro nas bordas, névoa fria, arena sem
  plataformas; entrada do chefe com luz própria (`RuptureLight`
  0.6 → 1.3 → 0.7 nos 1,15 s de silêncio) e gancho `HeraldAwakenAnchor`
  (960,240); fase 2 com luz a 1.0; derrota com `EchoDeliveryMotion`
  dourado + luz 1.8 no ponto da entrega do Eco.
- Nenhum PNG novo, nenhuma arte apagada; só montagem, luz, parallax,
  partículas e névoa. Sem mudança de balanceamento, dano, HP ou geometria
  de saltos. Validação: `/tmp/validate_fase2_catedral.py`, 83 cheques OK.
- Detalhes: `REWRITE-NOTES-FASE2-CATEDRAL.md`.

### 11.2 Parte C — Assets (branch `fase2/assets`, 7 commits)

- **Movimento** (`353cf19`): única mudança de número, registrada:
  `COYOTE_TIME` 0.12 → **0.08** — a Fase 1 violava a Bíblia (Vol. XXIII,
  Cap. 35: coyote ~80 ms); buffer segue 120 ms, hit stop intacto. Pouso
  com peso (sinal `landed` escala com a velocidade da queda, poeira e
  squash proporcionais); quadro `apex/0.png` (existia, nunca exibido)
  agora toca no topo do salto. Sem mudança de dano/HP/velocidade.
- **Protagonista**: identidade intacta — `rest_kneel/` (5 quadros, squash
  do `idle/0` para o ritual de descanso) + `land/2.png`. `rest_kneel`
  registrado em `VESSEL_ANIMATIONS`, SEM fiação (não existe estado REST
  — depende do ritual de descanso da Parte A, pendente).
- **Arauto** (`9664312`, 59 quadros derivados proceduralmente com PIL/
  numpy do set `last_herald_rework/`, pivô nos pés, ciano→dourado):
  `enter/` (5, ajoelhado→ergue-se), `roar/` (7, casa com as bandas
  `ATTACK_FRAME_BANDS["roar"]`), `death_kneel/` (4, derrota canônica),
  `*_p2/` (43: sem machado + brasa dourada no punho; lâmina de Eco
  dourada na mesma silhueta). Sets `last_herald_authorial/` e `minotaur/`
  rejeitados como base (estilo/escala diferentes).
- **Fiação do Arauto (coordenador, este commit)**: `last_herald.gd` agora
  carrega os 9 sets novos; novo `State.ENTERING` (awaken entra em
  ENTERING ~1,0 s exibindo `enter/` one-shot, depois NEUTRAL; sem
  atacar/andar); `ROAR` usa `roar/`; `DEFEATED` usa `death_kneel/`
  (derrota canônica — a sequência `death/` fica no disco, sem uso);
  fase 2 usa os sets `*_p2` nos mesmos ramos e bandas (mesmo timing).
  `last_herald_contract_test.gd` atualizado: lista de animações
  estendida, cheques de `death_kneel` (4) e `enter` (5), quadro final
  `death[3]` → `death_kneel[3]`. `take_hit` não é bloqueado por ENTERING
  (só por `not active` ou `PHASE_TRANSITION`), então o teste de fase 2
  segue válido.
- **Inimigos**: Hoplita rework (`hoplite_rework/`, 33 quadros — neon
  roxo/ciano → bronze + dourado antigo, mesma silhueta; originais
  preservados; `hoplite.gd` repointado) + chevron dourado no windup;
  Sentinela: morte usa a linha 8 da folha (desmoronamento em entulho)
  + chevron; Oráculo/Portador/Harpia verificados e inalterados.
  Sem mudança de balanceamento.
- **Estátua Vigilante** (nova, 1 de 4 do catálogo): folha + script
  `vigil_statue.gd` (`VigilStatue`, dorme até 260 px ou ser atingida;
  WALK 40, HP 14, dano 4) + cena `actors/vigil_statue.tscn`. SEM
  posicionamento em sala (fora do escopo — decidir onde entra).
  Arqueiro de Bronze, Servo Acorrentado e Centurião Sem Face NÃO feitos
  (derivação procedural não chegaria a um resultado bom).
- Ferramentas: `tools/fase2_assets_build.py` (gerador) +
  `tools/fase2_assets_validate.py` (0 erros em 109 arquivos) +
  `tools/fase2_assets_manifest.json`. Detalhes:
  `REWRITE-NOTES-FASE2-ASSETS.md`.

### 11.3 Parte A — SISTEMAS: NÃO ENTREGUE (bloqueio externo)

A frente de sistemas (Vila/Peregrino, ritual de descanso, afinidade
persistida, loja, Círculo de Eco, vulnerabilidades do Arauto, áudio
definitivo, `.tres`, migração dos 3 testes, helper de limites de sala,
decisão sobre conteúdo morto, dourados unificados, Sentinela elite,
`world_map_overlay`) NÃO foi entregue: o relatório do agente de sistemas
foi removido pelos classificadores de segurança antes de chegar ao
coordenador, com orientação expressa de NÃO recuperar, re-delegar,
reformular ou refazer aquele trabalho. O coordenador NÃO inspecionou nem
mesclou a branch `fase2/sistemas` — ela existe no worktree, mas seu
conteúdo não foi verificado nem integrado. **Todos os itens da Parte A
continuam pendentes e precisam ser refeitos do zero por outra via, com
nova autorização.** Pendências que dependem dela: fiação do `rest_kneel`
(estado REST), posicionamento da Estátua Vigilante, migração dos 3 testes
antigos (o teste do Arauto foi atualizado aqui apenas no necessário para
a fiação da arte), helper de limites de sala (Nave/Santuário/Arquivo
receberam paredes diretas no padrão da Entrada; o helper compartilhado
continua pendente).

### 11.4 Validação da integração (sem Godot na VM)

- Python: 59 quadros novos do Arauto com contagens exatas (enter 5,
  roar 7, death_kneel 4, p2 8/8/7/8/8/4), todos PNGs válidos; todos os
  diretórios de animação referenciados em `last_herald.gd` existem;
  delimitadores balanceados e tabs nos scripts alterados;
  `ext_resources` das 4 cenas alteradas resolvem; `rest_kneel`
  registrado e presente. 0 falhas.
- `gdparse` não existe nesta VM. Só o Godot 4.7 pode validar: leitura
  visual das 3 salas recompostas, foreground em movimento, parallax,
  névoa sem embaçar telegraphs, luz da entrada do chefe e da entrega do
  Eco, coyote 80 ms na prática, ápice/pouso com peso, `enter`/`roar`/
  `death_kneel`/Fase 2 dourada em movimento, chevrons, Hoplita bronze em
  cena escura, fluxo Entrada → Nave → Santuário e retornos, e rodar o
  suite de testes (atenção ao teste de contrato do Arauto).

## 12. Auditoria de assets — execução código/cenas (2026-12-09, branch auditoria/codigo)

Ver `AUDITORIA-ASSETS.md` (vereditos) e `~/workspace/echoes-audit/` (relatórios-fonte).
Nada aqui mexe em PNG de arte — fundos, piso, Sentinela, protagonista, sigilos e
tríptico são do agente de arte. Validado com Godot 4.7.2 headless real:
30/30 cenas carregam, 0 erros; céu único verificado por instanciação das 5 salas.

### 12.1 Céu único (passo 1)
- As 5 camadas de parallax aposentadas (lua roxa, lua branca, céu ciano, mar
  turquesa, floresta verde) saíram das 5 salas; a camada Mid (0.55) foi removida
  junto — o fundo principal carrega a cena e a ruína de primeiro plano
  (Entrada/Nave/Santuário) dá a profundidade na frente.
- `jardins-mortos-moon.png` (pack Anokolisa, livre) é o céu distante ÚNICO nas
  5 salas: Far (0.25), posição (534, 388), escala 1, mirroring 768 — os mesmos
  parâmetros já provados na Nave. Só a tinta varia por sala: Entrada dourada
  (0.68, 0.62, 0.52), Nave fria (0.6, 0.65, 0.75), Santuário fria
  (0.58, 0.6, 0.7), Scriptorium roxo contido (0.58, 0.54, 0.66), Limiar azul
  (0.55, 0.62, 0.78). CanvasModulate por sala não mudou.
- Os 5 arquivos de parallax aposentados continuam em `assets/backgrounds/`
  (não estavam no apêndice de órfãos §13, então não foram movidos); continuam
  excluídos do export. Se um dia forem para `artifacts/`, tirar da
  `exclude_filter` junto.

### 12.2 Código de cores dos Ecos (passo 3, parte código)
- `echo_portal.gd::_echo_color` tinha Memória e Liberdade TROCADAS (Memória
  roxa, Liberdade ciano). Corrigido para o cânone, com os valores exatos do
  HUD (`game_hud.gd` ECHO_COLORS): Memória (0.42, 0.85, 0.95), Liberdade
  (0.72, 0.55, 0.95), Ordem (0.93, 0.72, 0.3). O recolor dos sigilos e do
  tríptico é do agente de arte.

### 12.3 Limpeza de órfãos (passo 8)
- 243 arquivos do apêndice §13 de `uso-e-orfanos.md` movidos para `artifacts/`
  preservando o caminho relativo (ex: `assets/sprites/hoplite/...` →
  `artifacts/sprites/hoplite/...`), via `git mv`. Antes de cada move, conferido
  que não há referência `res://assets/...` em `godot/`.
- NÃO movidos: `assets/art/*` (2 arquivos, referência), `ability-icons.png`,
  `inventory-slot.png`, `last-herald-broken-prison-crest-v1.png` (D2 pendente),
  `hades-revelation.png` (reservado para um Eco futuro), nada da lista de
  dúvidas §11. Exceção encontrada pela verificação: `chamber-ruins-atlas.png`
  NÃO foi movido porque `ruin_terrain.gd` dá preload nele — o script não é
  instanciado por nenhuma cena, mas a regra era não mover com referência.
  Remover o script morto é outro trabalho.
- O worktree não tem arquivos `.import` (não são commitados); nenhum precisou
  ser movido. `assets/` ficou com 441 arquivos de mídia.

### 12.4 Santuário — luz (passo 9)
- As correntes são PINTADAS no fundo (`sanctuary-last-herald-arena-framed-640`),
  não nós da cena — não dá para cortar ~30% por código. Fica para o retoque do
  fundo (agente de arte). O que deu por luz: `ArenaLight` energia 0.8 → 1.15 e
  `texture_scale` 1.0 → 1.3 (relevo do touro + piso da arena), e nova
  `ArenaFloorLight` quente (1, 0.78, 0.45) em (640, 300), energia 0.55, escala
  0.85 — meio-plano quente contra o fundo frio. `CanvasModulate` não mudou
  (o flash da fase 2 é calibrado para 0.58–0.67; ver `sanctuary_final.gd:156`).

### 12.5 Export e ATTRIBUTIONS.md
- `export_presets.cfg`: `jardins-mortos-moon.png` e `divine-ruin-prop-kit-v1.png`
  removidos da `exclude_filter` (continuam em uso). As camadas de parallax
  aposentadas permanecem na lista (agora órfãs, corretamente excluídas). Os
  órfãos movidos para `artifacts/` já são cobertos pelo `artifacts/*` da lista.
- `ATTRIBUTIONS.md`: corrigida a afirmação errada de que `item_pickup.wav` e
  `locked_door.wav` são usados — são órfãos, movidos para `artifacts/audio/`.

### 12.6 Pendências desta frente
- Correntes pintadas do Santuário (retoque do fundo, agente de arte).
- Decisões D1–D6 no fim de `AUDITORIA-ASSETS.md` (D2 UI órfã, D3 Scriptorium,
  D4 cenas mortas, D5 fontes `-v1`).

## 13. Cenário novo da Nave — montagem parte por parte (2026-12-09, branch cenario-novo/nave)

Peças geradas no Voidless pelo Murilo com a paleta Endesga 64, em
`~/workspace/echoes-cenario-novo/nave/` (fundo 672x376 já corrigido de azul
para cinza; piso/plataforma/escada e monumentos em 64x64 transparentes).
O fundo gerado de uma peça só não funcionou — a sala foi refeita camada por
camada. Ferramentas: `tools/build_nave_v2.py` (assets) e
`tools/edit_nave_scene.py` (cena, com asserts por substituição).

### 13.1 Fundo e parallax (derivados do mesmo fundo)
- `nave-fundo-v2-source.png` (672x376, fonte preservada) e
  `nave-fundo-framed-640.png` (640x360, LANCZOS, quantização 64 cores, sem
  dither). A cena NÃO usa o framed-640 como backdrop fixo (a sala tem 1750 px
  de largura; um fundo 640 deixaria 1110 px sem cobertura). Em vez disso:
- Faixa longe (0.25): topo do fundo (céu, lua, ruínas distantes), 1536x200,
  recorte centralizado sobre o tom do céu com as bordas suavizadas (a lua
  continua circular), puxada 25% para o tom do céu compartilhado (24,37,59).
- Faixa meio (0.55): base do fundo (ruínas, névoa, chão escuro), 1536x180,
  esticada na horizontal (não há lua aqui; as silhuetas só alargam), mesmo
  puxão de 25%. Sem espelhamento nas duas faixas — sem emenda.
- O antigo `GardenVista` (fundo 1280) e a camada `jardins-mortos-moon`
  foram removidos: o céu agora nasce do próprio fundo da Nave.

### 13.2 Piso (28 tiles, sem emenda)
- `nave-floor-band-v2.png` (64x64, coluna esquerda == direita em 64/64 px:
  repete sem emenda, verificado em PIL — sem precisar de correção).
- 28 tiles em `World/NaveFloor`, centros x=32+64i (32..1760), y=324, flip_h
  alternado. Borda superior pintada em mundo y=298, exatamente o topo
  físico do chão (Ground em y=322, forma 48). O antigo piso segmentado e o
  `FloorPaletteShader` foram removidos (o shader só existia para o piso velho).
- Plataformas sem mover: LowerGallery (890,239, topo 230) e UpperGallery
  (1080,177, topo 168) — saltos 59/62px preservados. Cada uma ganhou 3 tiles
  de `nave-platform-v2.png` (local x=-62/0/62, y=3; topo plano em 230/168).
- Suportes trocados: `ColumnStump` -> `nave-columns-v2.png` 1x em (890,268);
  `IonicSupport` -> colunas 2x em (1080,240), base no piso e topo sob a
  plataforma. `ProcessionalStair` -> `nave-stair-v2.png` 2x em (890,258),
  base no piso (298) e topo encostando na plataforma (a peça desce da
  esquerda para a direita; decorativa, a rota real continua sendo o pulo).

### 13.3 Monumentos (guarnição, arena livre)
- Arco (`nave-arch-v2.png`, 2x) em (1572,232), z=-1, emoldurando a
  SanctuaryGate — sem colisão, só marca visual da saída.
- Escombros (`nave-rubble-v2.png`, 1x, z=1) em (200,284) e (1480,284), nas
  bordas do piso, fora da arena e do caminho principal.
- O centro da sala é a arena da Sentinela (1120,298) — nenhum monumento no
  meio dela. Não há colosso caído grande (não existe peça para ele); as
  colunas antigas de fundo (FarColumnWest/East, MidStumpEast, kit grego,
  z=-2/-1, escuras) foram mantidas como silhuetas — trocar por peças de 64px
  exigiria 4x e ficaria blocado demais.

### 13.4 Luz
- MoonLight movida de (1250,80) para (450,80), sob o caminho da lua pintada.
- ExitLight nova, dourada (1,0.72,0.35), energia 0.7, em (1572,200), guiando
  o olho para a saída. PortalLight, EchoChildLight e AltarLight mantidos.
- CanvasModulate mantido (0.6,0.68,0.7): mesma luminosidade da Entrada
  (0.7,0.64,0.58), temperatura fria coerente com a noite da Nave.

### 13.5 Validação (Godot 4.7.2 headless real, `/tmp/test_nave_v2.gd`)
- 30/30 cenas carregam, 0 falhas.
- Piso: 28 tiles, topo pintado y=298 = topo físico y=298.
- Cobertura do parallax nos dois extremos da câmera (jogador em x=108 e
  x=1500): FAR_OK e MID_OK, faixas deslizando (far -9..-93, mid -19..-206).
- Arena: jogador em (1120,290) fica em y=297.99, sem cair.
- Sentinela derrotada via `take_hit(1.0, 14)` na primeira tentativa
  (`sentinel_cleared=true`) e a transição Nave -> Santuário dispara
  (`sanctuary_final.tscn`). Detalhe: a porta só abre com a Sentinela
  derrotada por desenho do jogo (`_on_sanctuary_gate_entered` recusa antes
  disso) — o primeiro teste falhou por isso, não por defeito da montagem.
- Nenhuma linha `#` em `.tscn`; nenhum `*.uid` commitado.

### 13.6 Pendente
- Merge para `rewrite/biblia-steam` + sync para o PC do Murilo (fora do
  escopo desta tarefa).
- Playtest visual do Murilo: parallax em movimento, piso repetido em jogo,
  arco sobre a saída, plataformas com o piso novo, luz dourada na porta.

## 14. Ataque do Sentinela por código + sprite novo (2026-12-09, branch sentinela/ataque-codigo)

O Voidless não gerou a animação de ataque. O ataque passou a ser POR CÓDIGO
(autorizado pelo Murilo) sobre o sprite estático novo, aprovado: estátua de
mármore em perfil, 768x768, figura 140x648, fissura azul fria, bronze como
marrom ferrugem (`workspace/echoes-cenario-novo/sentinela/sentinela-marmore-v1.png`).

### Sprite
- `tools/build_sentinel_v1.py`: recorta o bbox da figura, LANCZOS para
  24x111, cola numa textura 24x182 (71 px transparentes abaixo dos pés) e
  quantiza para 12 cores sem dither, com paleta protegida: a quantização
  adaptativa pura engolia a fissura azul (só 272 px na fonte) e o bronze
  (138,72,54) — os dois são amostrados na fonte e forçados na paleta.
- Runtime: `assets/sprites/marble_sentinel/sentinel_marble_v1.png` (fonte
  768 em `sentinel_marble_v1_source.png`). A folha antiga do robô foi para
  `artifacts/sprites/marble_sentinel/character_sheet.png` (não deletada).
- Geometria: nó Sprite2D continua em (0,-18), escala 0.9, filtro nearest —
  o teste de grounding fixa `position.y == -18.0`. Em jogo a figura tem
  ~100x22 px (entre o Vaso ~63 px e o Arauto ~115 px), pés em y=0.
  Colisão (58x70) e hitbox de ataque (78x58) NÃO mudaram.

### Ataque por código (valores de gameplay preservados)
- Alcance 92, dano 4, tempo total 1.05 s, anúncio do telegraph em 0.32 s,
  golpe em 0.66 s, tags `sentinel_fist` — idênticos ao comportamento antigo.
- Windup (0..0.32): inclinação para trás até 0.10 rad + recuo de 4 px.
- Telegraph (0.32..0.66): chevron dourado pulsante (como o Hoplita),
  tremor contido de 0.012 rad, som de pedra (`stone-step-a.wav`), prompt
  da Nave ("A Sentinela ergue o punho. Afaste-se.").
- Golpe (0.66..0.78): avanço curto e pesado (150 px/s), inclinação para
  frente até 0.16 rad, arco `ritual-cleave` na altura do punho (mesmo VFX
  do Arauto, escala 0.5), poeira de mármore/bronze no impacto,
  `SwordSwoosh.wav`, tremor da câmera em 2.5 (era 1.6).
- Recuperação (0.78..1.05): retorno pesado à pose base, vulnerável.
- Pose determinística a partir de `state_elapsed` (sem tweens na pose):
  um stagger no meio do ataque não deixa a estátua torta.
- Marcha: balanço procedural leve (1.5 px, 0.02 rad). Parada: estátua
  imóvel — pedra não respira.

### Morte em entulho (procedural)
- A folha antiga tinha o desmoronamento em 4 quadros (linha 8); o sprite
  novo é um quadro só. Na derrota: dissolve de 0.8 s (preservado) +
  12 lascas de mármore (duas azul frias, como a fissura) que caem no piso
  e somem, + `stone-break.wav`. As lascas são filhas do World para
  sobreviverem ao queue_free do dissolve. `take_hit`, vulnerabilidades,
  HP 14 e a abertura da SanctuaryGate após a derrota não mudaram.

### Testes de contrato
- `enemy_archetypes_test.gd`: sinais, facing travado no ataque e o golpe
  em 0.66 s preservados (o teste fixa `state_elapsed = 0.65` e espera o
  soco no próximo frame).
- `grounding_contract_test.gd`: a âncora do Sprite2D (-18.0) e a sombra
  de contato foram preservadas. ATENÇÃO: o teste já falha na base
  a537a0f em `World/GardenVista` — a montagem da Nave removeu esse nó;
  falha pré-existente, fora do escopo desta tarefa.

### Merge + sync (agente principal, 2026-12-09)
- Merge fast-forward para `rewrite/biblia-steam` (`a33d77d`) + commit
  `96625cc` (teste de grounding corrigido, ver §15). PC do Murilo em
  `96625cc` (fast-forward de `a537a0f`).
- Playtest do Murilo: o golpe de pedra lê como pesado em movimento
  (lean, avanço, arco, poeira, tremor) e a morte em entulho.

## 15. grounding_contract_test quebrado desde a Fase 1 (corrigido 2026-12-09, commit 96625cc)

O teste abortava antes de terminar desde a Fase 1 e ninguém tinha percebido
(o agente do Sentinela atribuiu o aborto ao GardenVista, mas o primeiro
aborto era anterior). Referências obsoletas removidas:
- `World/RootCryptPortal` (Nave) — nó removido no rewrite da Fase 1
  (`17ae7da`); o papel dele (ancorar algo na galeria inferior) já é coberto
  pela checagem da LowerGallery.
- `World/GardenVista` (Nave) — nó removido na montagem da Nave (`a537a0f`);
  substituído por checagem equivalente no piso novo: o topo opaco do
  `Tile00` de `World/NaveFloor` cai em y=298 = FLOOR_Y (medido na textura
  `nave-floor-band-v2.png`, bbox opaco y 6..58, centro do tile y=324).
- `World/MemoryAnnexPortal` e `World/ArchiveVista` (Scriptorium) — portal
  removido na Fase 1; a vista virou backdrop full-bleed (posição arbitrária,
  não âncora de piso); o piso do Scriptorium segue coberto pelo
  ArchiveShrine/Grounding.
- `World/WindCryptPortal` (Limiar) — portal removido na Fase 1.
Valor corrigido: `Backdrop` do Santuário 57.0 → 29.0 (a faixa do piso pintado
na imagem começa em y≈600; com o centro em 29, cai em mundo y≈297 ≈ 298).
Cena corrigida: `ForegroundRuinWest` y 244→240 e `ForegroundRuinEast`
y 252→250 (pés opacos estavam 3,9 px e 1,7 px abaixo do piso; agora
assentam em 298).
Depois da correção: `PASS grounding_contract_test` + 30/30 cenas carregam.
Nota: `Rect2i` não tem `.begin` em GDScript — usar `.position.y`.

## 16. Animações PixelLab ligadas no jogo (2026-12-10, branch animacoes/pixellab)

Murilo aprovou a ligação de todas as animações geradas no PixelLab, menos o
Arqueiro de Bronze (virou lanceiro; fora do escopo — ver §16.5). O ataque por
código da Sentinela (§14) está substituído por quadros reais: o arco verde
que ele rejeitou no playtest não existe mais — o `ritual-cleave` com tint
dourado saiu do `marble_sentinel.gd` junto com o lean/lunge por código.

### 16.1 Quadros e âncora

- Fonte: `~/workspace/echoes-cenario-novo/sentinela/` (fora do repo).
  `tools/build_pixellab_animations.py` copia e renomeia `frame-0N.png` →
  `N.png` (o `FrameAnimationLibrary` ordena pelo basename numérico),
  verificando contagem, tamanho e transparência. Total: 55 quadros.
- Sentinela — `assets/sprites/marble_sentinel/animations/` (80x256, figura
  41x190 alinhada embaixo, com headroom): `guard/` (1 quadro),
  `attack_overhead/`, `attack_slam/`, `roar/`, `attack_sweep/`, `death/`
  (9 quadros cada). Vaso — `assets/sprites/vessel_rework/stage_1/parry/`
  (9 quadros, 128x128, a partir do idle).
- Âncora nova da Sentinela: sprite (0,-75), escala 0,585 (antes (0,-18),
  0,9). A figura antiga media 24x111 no topo da textura; a nova, 41x190
  embaixo — 0,585 casa a largura (24 px em tela) e a altura (111 px).
  Pés opacos medidos em todos os 55 quadros: -0,12 px da origem (tolerância
  1,0). O conteúdo inteiro do quadro é preservado: o arco branco do golpe
  chega à borda direita do quadro 5 e a poeira do esmagamento/morte fica
  nos pés — nenhum crop.
- Colisão (58x70) e hitbox de ataque (78x58) intactas. HP 14, alcance 92,
  dano 4, knockback 118, tags `sentinel_fist` intactos.

### 16.2 Sentinela — três golpes + rugido + morte

Fiação pelo `ActorFrameAnimator` (mesmo padrão do Oráculo/Harpia/Portador):
nó `FrameAnimator` em `marble_sentinel.tscn`, `animation_root` na pasta
nova, `state_cycle_durations` alinhando cada clipe à timeline física.
O script só troca de estado; os quadros carregam a pose.

| golpe | duração | golpe em | ciclo do clipe | papel |
|---|---|---|---|---|
| overhead | 1,05 s | 0,66 s | 1,05 s | golpe padrão (quadro 5 = arco branco) |
| slam | 1,35 s | 0,85 s | 1,35 s | segundo golpe, mais pesado; sem avanço, poeira 14 aos pés |
| sweep | 0,75 s | 0,42 s | 0,75 s | jab rápido, lê como soco reto |
| roar | 1,20 s | — | 1,20 s | abertura da arena |
| death | 1,20 s | — | 1,20 s | desmoronamento; último quadro = entulho |

- O golpe cai no quadro 5 nos três ataques (0,66/1,05; 0,85/1,35; 0,42/0,75).
- Escolha do golpe: a até 48 px é sempre sweep (jab à queima-roupa);
  além disso, overhead e slam alternam (1º overhead, 2º slam, ...).
  Dano 4 em todos — as variantes diferem em tempo e leitura, não em
  números, para não reequilibrar a luta.
- Rugido: NÃO é IA. `play_roar()` é chamado pela sala (`gardens_dead.gd`)
  quando o Vaso entra na arena (distância < 380, Sentinela em idle/walk,
  `attack_count == 0`, nunca rugiu). O gatilho vive na sala para o contrato
  de teste da Sentinela não ver o rugido. Sinal novo `roared` → HUD
  "A Sentinela desperta. O mármore range." + tremor 1,5.
- Chevron dourado mantido, com a janela do perfil ativo (telegraph → golpe).
- Tremor de câmera por golpe (`gardens_dead.gd` lê `sentinel.attack_kind`):
  slam 4,0; overhead 2,5; sweep 1,5.
- Morte: `take_hit` letal entra em `defeated`, toca o clipe `death` e
  emite `defeated` (o portão abre pelo sinal, como antes). O dissolve
  procedural + 12 estilhaços (`_spawn_rubble_burst`, `begin_defeat_dissolve`)
  foi removido: o entulho é o último quadro e FICA na arena — a Sentinela
  não é mais removida da cena. `collision_layer = 0` continua; a forma de
  colisão segue habilitada (o teste protege isso, como antes).
- Stagger por Eco preservado: entra em `stagger`, volta a `guard`, cancela
  o golpe; a recuperação limpa (`stagger_recover` 0,22 s) intacta.

### 16.3 Vaso — parry (ação defensiva nova)

Decisão do gancho: entrada dedicada, a menos invasiva disponível. A tecla
S estava livre (mover é A/D; não há ação "baixo") e o D-pad para baixo
estava livre no gamepad.

- Input novo `eod_parry`: teclado S, gamepad D-pad baixo
  (`input_manager.gd`, `EodInput.parry_just_pressed()`).
- Estado novo `PlayerState.PARRY` (0,54 s, só no chão: IDLE/WALK/LAND).
  Durante o parry o Vaso fica enraizado (sem mover, sem virar, sem atacar,
  sem dash, sem Eco, sem pulo, sem mobilidade/divindade/relíquia — todas as
  listas de exclusão ganharam PARRY).
- Janela ativa: 0,12–0,36 s (guarda alta, quadros 3–5). Dentro dela,
  `take_damage()` nega o golpe ANTES de qualquer outra regra (nem o óbulo
  de Caronte é consumido): emite `parried(attack_id)`, invulnerabilidade
  0,6 s, clarão dourado no sprite e hit stop curto. Fora da janela, o
  dano entra normal — o parry é cronometrado, não é bloqueio permanente.
- Sem riposte por enquanto: atordoar o agressor ficou como decisão futura
  (exigiria tocar no contrato compartilhado `CombatActor` ou no sistema de
  postura do Eco). O sinal `parried` existe para o HUD ligar depois.
- Sem áudio próprio: não há clang metálico no pacote de SFX atual; o hit
  stop + clarão carregam o feedback. Um cue de parry pode entrar com os
  próximos SFX.
- Apresentação: ramo PARRY no `player_presentation_clock.gd`, com
  `one_shot_index` (não loopa). A espada sobe ALTA em vez de atravessar o
  corpo — lê um pouco como preparação de ataque; em velocidade de jogo,
  com o timing de defesa, passa como guarda levantada.

### 16.4 Testes atualizados para o novo contrato

- `grounding_contract_test.gd`: a âncora da Sentinela (0,-18) virou
  checagem de pés opacos (mesma dos outros atores) + âncora calibrada
  (0,-75). Pés em -0,12 px.
- `enemy_archetypes_test.gd` (morte da Sentinela): o bloco antigo esperava
  dissolve + remoção. Novo contrato: após `take_hit` letal, `is_defeated`,
  hitbox desligada, `collision_layer == 0`, forma habilitada; o animador
  entra em `death`; em 0,9 s o quadro é >= 5 (corpo se desmanchando); em
  1,32 s o quadro é 8 (entulho) e o sprite não desvaneceu
  (`modulate.a > 0,98`). O ataque do teste (overhead, golpe em 0,66 s)
  continua passando sem mudança: o primeiro ataque com o alvo a 60 px é
  overhead por construção (`attack_count` 1 → ímpar).

### 16.5 Fora do escopo (deixado de fora de propósito)

- Arqueiro de Bronze: Murilo vetou a ligação (virou lanceiro). Nenhum
  quadro dele entrou no repo. Opções registradas: FORJA, lista manual do
  Retro Diffusion, ou nova tentativa PixelLab.
- Textura antiga `sentinel_marble_v1.png` segue no repo sem referência
  (reversível pelo git); a cena usa `animations/guard/0.png`.
- O `rest_kneel` do Vaso continua sem fiação (depende do ritual de
  descanso da Parte A, pendente).
