ECHOES OF DIVINITY
Vertical Slice (MVP 1.0)

## Sprint 8 — Prova de metroidvania comercial

**Direção:** [Do vertical slice ao metroidvania comercial](docs/COMMERCIAL_METROIDVANIA_DIRECTION.md).

- [x] Fazer o ataque básico responder no pressionamento, preservando hold para
  carregado sem atrasar o corte comum; adicionar buffer, cancelamentos e teste
  de latência de input/animação/hitbox. O Vaso agora entra na pose no mesmo
  frame, atinge em 160–240 ms, ramifica hold em 160 ms, descarta buffer após
  180 ms e permite dash apenas na recuperação. Em 11/08, o salto passou a
  consumir buffer também na recuperação já inofensiva, sem atravessar startup,
  active, hitstun ou dash; toda saída de ataque limpa timeline, hitbox, escala,
  variante e hold pela mesma fronteira. Contratos puros e de runtime impedem o
  retorno do antigo `CHARGE_PREP`.
- [x] Reparar a paridade física e sonora das variantes ofensivas. Carregado e
  execução aérea agora abrem `CombatHitbox`, publicam `attack_active` uma única
  vez e preservam IDs/tags próprios; antes, ambas as chamadas estavam presas ao
  ramo do combo básico e as variantes apenas animavam. O corte da arma pertence
  ao `PlayerAudioRouter`, com leitura de pitch por massa/arco, e não mais às
  salas — Jardins e salas modulares deixam de tornar o mesmo ataque silencioso.
- [x] Endurecer a fronteira temporal reutilizável dos golpes. `AttackTimeline`
  agora aceita startup zero sem perder `active_started`, ignora delta negativo
  e publica `finished` uma única vez após `completed`; o contrato cobre também
  chamadas posteriores para impedir áudio, VFX ou follow-up duplicados.
- [x] Tornar contato ofensivo e dano recebido parte do foley reutilizável do
  Vaso. `CombatImpact` só responde a dano confirmado, agrega contatos radiais
  resolvidos no mesmo tick e diferencia arma/Ecos; `Hurt` cobre qualquer sala.
  Nós e recursos `Impact`/`Hurt` duplicados saíram de Câmara, Arquivo e Limiar,
  enquanto câmera, ambiência e sons próprios do Arauto permanecem locais.
- [x] Endurecer o gate automatizado: `tools/validar_godot.ps1` executa todas as
  suítes e sete smokes, falhando também por `SCRIPT ERROR`/`ERROR:` no Output.
  Isso cobre o caso real em que o Godot retornou exit code 0 apesar de uma cena
  possuir erro de parser; `-ExportarBuild` inclui export e smoke do executável.
- [x] Preparar defesa/parry futuro sem expor uma mecânica sem animação.
  `CombatHitRequest`, `CombatHitResult` e `CombatHitDispatcher` distinguem hit,
  block, parry e contato ignorado; hitboxes, profecia do Oráculo e Pêndulo usam
  o mesmo caminho. Todos os ataques atuais carregam ID e tags semânticas, e
  somente dano real conserva o sinal de impacto. O parry jogável permanece
  bloqueado até existir janela, pose e feedback aprovados.
- [x] Extrair responsabilidades de `player.gd` em componentes reutilizáveis de
  movimento, combate, habilidades, apresentação, recursos e áudio, sem big-bang
  rewrite e com contratos de paridade por etapa. Seis fontes de regra puras
  agora ficam sob `godot/scripts/player` e `combat`, cobertas por contrato; o
  facade mantém compatibilidade de cenas sem duplicar estado. Decisões em
  [Arquitetura incremental do Vaso](docs/PLAYER_COMPONENT_ARCHITECTURE.md).
  O apresentador também publica mudança de animação, entrada de frame e fase
  física, com sockets espelhados de corpo, arma, pés e Eco; futuros SFX/VFX não
  precisam mais inferir timing por textura ou criar timers paralelos.
- [x] Transformar Ordem, Memória e Liberdade em três filosofias de combate e
  exploração, cada uma com verbo, custo, feedback e interação ambiental próprios.
  Ordem **rompe** postura e estabiliza arquitetura; Memória **marca** e repete
  dano, além de revelar falsos históricos; Liberdade **atravessa** com dash
  especial e é a única afinidade que cancela recuperação. Todos custam Vigor,
  têm marca geométrica própria e contratos de combate/ambiente.
- [x] Tornar a repetição de Memória transacional. Se o atraso vencer durante
  i-frame ou transição de fase, o dano permanece pendente e silencioso por uma
  janela limitada, tenta novamente a cada 50 ms e só publica `memory_repeated`
  depois de dano aceito. O Arauto agora recebe a recordação logo após a cartela
  da fase dois; alvos indisponíveis por mais de 1,2 s descartam o estado sem
  feedback falso nem retentativa infinita.
- [x] Construir três novos arquétipos: Oráculo Cego, Harpia de Mármore e
  Portador de Estela, com cenas reutilizáveis, telegraph sem texto e combinações.
  O Oráculo prevê disparos, a Harpia anuncia e executa mergulho e o Portador
  reduz dano frontal até Ordem romper sua postura; bitmaps autorais 128×128 com
  alpha foram integrados respectivamente ao Arquivo, Limiar e Jardins.
  O Portador anuncia o esmagamento com uma fissura ritual de bronze que cresce
  durante o startup; o antigo trapézio laranja de graybox foi removido sem
  alterar a área física do golpe.
- [x] Fechar o contrato de interrupção e morte dos três arquétipos. Stagger
  cancela telegraph/hitbox e não retoma ataques antigos; a Harpia acerta com o
  corpo durante o mergulho, o Portador protege o lado correto e inimigos mortos
  desarmam colisão antes do dissolve. A profecia do Oráculo usa o sigilo de
  Memória autoral em vez do losango de graybox. A Harpia agora dispõe de 0,90 s
  para alcançar os pisos canônicos e congela a posição durante a dissipação;
  o Portador também deixa de reaplicar gravidade após desarmar sua colisão.
- [x] Tornar o esmagamento do Portador espacialmente justo. A direção de corpo,
  fissura e hitbox agora fica comprometida ao entrar no tell de 0,82 s; cruzar
  por trás não faz o inimigo virar no último instante. O contrato atravessa o
  ator durante a preparação e confirma lado/offset/direção no frame ativo.
- [x] Unificar a promessa espacial do mergulho da Harpia. Ao entrar no tell,
  corpo e trajetória agora permanecem comprometidos mesmo se o jogador cruzar;
  a linha usa os mesmos 171,6 px derivados de velocidade×duração, em vez do
  antigo alcance mágico de 150 px. O contrato mede distância, direção e facing.
- [x] Corrigir o eixo invertido da profecia do Oráculo. O `Line2D` é autorado
  para a esquerda e agora sua rotação compensa esse eixo local; antes o sigilo
  apontava 180° para longe enquanto o projétil seguia o jogador. O contrato
  compara vetores anunciados e físicos no mesmo disparo.
- [x] Impedir telegraphs fora da câmera e formalizar a cadência dos encontros
  modulares. O Oráculo deixou de adquirir a 520 px e agora respeita a margem
  frontal de 24 px; os alcances dos três arquétipos são constantes explícitas.
  Cripta das Raízes, Anexo dos Nomes e Cripta dos Ventos preservam introduções
  isoladas, enquanto Ágora e Ponte mantêm ao menos 120 px entre a primeira e a
  segunda aquisição no avanço oeste → leste. O contrato calcula também o
  desnível real de cada inimigo.
- [x] Tornar a previsão do Oráculo um compromisso esquivável. Facing, origem e
  vetor agora são fixados ao iniciar os 720 ms de telegraph; atravessar o corpo
  ou mudar de altura não faz o sigilo rastrear nem desloca o disparo no último
  frame. O teste cruza o alvo durante a previsão e compara corpo, linha, origem
  e trajetória física.
- [x] Aplicar o compromisso espacial aos inimigos-base. Hoplita e Sentinela não
  viram mais corpo e hitbox durante os 380/660 ms de preparação; atravessar a
  silhueta agora recompensa a leitura, igual aos três arquétipos novos. O
  contrato cruza ambos antes do frame ativo e confirma lado, offset e direção.
- [x] Remover a última dependência entre aquisição de alvo e gravidade dos
  inimigos terrestres. Hoplita e Sentinela agora desaceleram, executam física e
  atualizam apresentação mesmo antes de encontrar o Vaso; uma ordem de `_ready`
  desfavorável não pode mais deixá-los suspensos. O contrato de aterramento sem
  alvo agora cobre também os dois, além do Portador.
- [x] Fechar o mesmo contrato de derrota nos inimigos terrestres legados e no
  chefe. Hoplita e Sentinela deixam de bloquear o Vaso, permanecem apoiados no
  cenário enquanto ainda precisam cair e dissipam corpo/sombra no mesmo
  relógio; ao desarmar a colisão, o Hoplita congela a posição. O Arauto sustenta
  o colapso final em quadro sem atravessar a arena, e sua sombra se comprime com
  a nova silhueta. `CombatHitbox.cancel_strike()` encerra Area2D e relógio
  lógico juntos, eliminando consultas de sobreposição órfãs após morte/stagger.
- [ ] Produzir folhas corporais dedicadas de locomoção, ataque, stagger e morte
  para Oráculo, Harpia e Portador. A Harpia já possui sete clips corporais
  aprovados (`hover`, `tell`, `dive`, `recover`, `stagger`, recuperação do
  stagger e `hurt`); o Oráculo possui seis (`watch`, `foretell`, `recover`,
  `stagger`, `hurt` e uma morte em cinco quadros na qual lanterna, foco e corpo
  colapsam até o chão antes da dissipação). O Portador já possui `guard`,
  `walk`, ancoragem ritual de ataque, `broken`, `hurt` e uma morte aterrada em
  cinco quadros. Somente a Harpia ainda aguarda morte autoral; lotes que ainda
  pareciam mergulho planado foram preservados como rejeição. Em 10/08, mais
  dois movimentos e uma pose final com paleta forçada foram rejeitados: asas
  voltavam a abrir e o corpo continuava suspenso. Nenhum deles foi forçado ao
  runtime. Em 11/08, um conceito imagegen resolveu a pose no chão, mas mudou
  cabeça/placas/densidade e ficou apenas como referência; duas interpolações
  PixelLab seguintes ainda derivaram o pivô (11,09 px e 7,28 px) e leram como
  voo. A última geração foi preservada: a dependência agora exige redesenho
  manual do endpoint autoral, não mais uma repetição cega do mesmo prompt.
  `ActorFrameAnimator`, contratos de runtime e o
  curador geométrico preservam timing, eventos, one-shots, alpha, baseline e
  fallback; resultados semanticamente ruins ficam somente em `artifacts/`.
  Especificação em [Pipeline dos arquétipos](docs/ENEMY_ANIMATION_PIPELINE.md).
  O runtime não inventa movimento deformando o corpo estático.
- [x] Expandir a slice para 12–18 salas em quatro zonas, dois loops, dois atalhos,
  três bloqueios antecipados e uma revisita curta; criar mapa navegável. O grafo
  canônico contém 12 salas/13 conexões, retorna à Câmara pelo Ossuário e Anexo,
  antecipa Ordem/Memória/Liberdade e oferece rota pública pelo Adro; `M/Tab` ou
  Select abre mapa diegético progressivo, persistido em saves v4.
- [x] Converter fragmentos em economia: altar com Essência/Vigor/Eco, uma
  relíquia ativa, duas passivas e feedback de aquisição/equipamento. O Ossuário
  contém o Altar dos Três Dons; ranks têm custos crescentes, o Coração de
  Prometeu libera chama em `C/LB`, o Óbolo evita uma morte e o Fio de Ariadne
  pressente vizinhos no mapa. Saves v6 sanitizam compra, posse e equipamento e
  migram os checkpoints legados que começavam acima do piso.
- [x] Redesenhar a fase dois do Arauto com recombinação, arena alterada e reação
  distinta aos Ecos; integrar a Manifestação apenas após balanceamento. Ordem
  provoca Ruptura→Corte, Memória Corte→Ruptura e Liberdade Investida→Corte; duas
  ruínas físicas contraem a arena e o Estágio 2 libera a Manifestação por uma
  ação remapeável, comunicada pelo glifo corrente no Santuário.
- [x] Separar execução e contato dos ataques do Arauto. Corte e investida agora
  movem poeira/câmera com peso moderado sem fingir acerto; som de impacto forte
  só nasce de `CombatHitbox.connected`. Ruptura conserva impacto ambiental por
  realmente golpear o piso, e o Santuário finalmente reage com câmera ao dano
  confirmado no Vaso como as demais salas públicas.
- [x] Aplicar a mesma causalidade à Sentinela de Mármore. O soco executado
  conserva um impulso de câmera discreto, mas a antiga pancada de 4 pontos não
  acontece mais quando o Vaso esquiva; contato confirmado continua usando a
  reação de dano comum dos Jardins, sem tremor duplicado.
- [x] Tornar cada tentativa do Arauto justa e reproduzível. Limites físicos
  externos agora impedem Vaso e chefe de abandonar o piso pintado durante a
  investida sem introduzir paredes internas invisíveis; morrer recarrega a
  tentativa inteira, restaurando vida, fase, sequência e ruínas em vez de
  conservar dano por atrito entre mortes.
- [x] Corrigir o enquadramento inicial e ofensivo do Arauto. O look-ahead de
  exploração deixava metade do chefe fora do viewport lógico quando o encontro
  começava a 390 px do Vaso. `CameraDirector` agora possui foco de duelo que
  enquadra o ponto médio até 220 px, preserva ambos os corpos na margem segura e
  satura em separações extremas sem retirar a câmera do jogador.
- [x] Remover a colisão visual entre os dois HUDs no Santuário. A barra do
  Arauto começa 13 px lógicos depois da moldura do Vaso, perdeu largura
  excedente e mantém nome/brasão na faixa segura superior sem encobrir Eco,
  Essência ou Vigor.
- [x] Substituir a confirmação abstrata dos golpes do Arauto por VFX pixelados
  autorais já aprovados. Arco ritual, rastro de investida e selo helênico
  fraturado surgem somente no primeiro frame ativo, espelham a direção e usam
  escala coerente com a hitbox; o telegraph permanece separado no startup.
- [x] Dar causalidade narrativa à Criança, decisão do Arquivo e epílogo, com ao
  menos um reencontro e mudança persistente visível no mundo. A Criança retorna
  no Adro com forma/fala definidas por absorver, destruir ou ignorar; o reencontro
  persiste e cada combinação altera o texto final após o Arauto.
- [x] Unificar pixel density, materiais, luz, sombras de contato e VFX; compactar
  HUD, tornar título de área temporário e remover prompts que substituem atuação.
  Atores autorais obedecem canvas 128×128/paleta por profundidade, seis atores
  terrestres receberam contato visual, o HUD caiu para 180×57, cartelas somem e
  mensagens não interativas expiram em vez de narrar a ação permanentemente.
- [x] Converter os cinco fundos conceituais 2K em derivados pixelados de runtime,
  preservar as fontes e recalcular escala sem mover o chão; eliminar piso azul
  duplicado, blocos suspensos e portal wireframe nas sete salas expandidas. Os
  derivados nearest-neighbor reduziram os PNGs de 11.566.986 para 5.467.001
  bytes; galerias possuem apoios até a superfície, spawns genéricos usam y=304
  e o portal agora é arquitetura pixelada com sigilo do Eco. Pipeline:
  `tools/build_pixel_backgrounds.gd`.
- [x] Remover a leitura de debug das sete salas modulares. Bordas claras de
  colisão foram substituídas por juntas escuras subpixel sobre piso/galeria;
  apoios continuam chegando ao chão, a captura intermediária usa a baseline
  y=304 e a Harpia da Ponte entra fora da área coberta pelo HUD. Essas salas
  agora também compartilham look-ahead e impactos de câmera com as salas âncora.
- [x] Eliminar a colisão contínua sobre o vazio nas rotas modulares. Ágora,
  Anexo, Cripta dos Ventos e Ponte Processional agora declaram piso de alvenaria
  helênica com quatro cursos curados, juntas sobrepostas, leito visível e massa
  opaca exatamente na superfície física y=304. Cripta das Raízes, Ossuário e
  Adro preservam o primeiro plano já pintado. O teste de métricas impede tanto
  o retorno de plataformas invisíveis quanto a duplicação de piso nas salas
  cuja arte já contém chão.
- [x] Eliminar quedas e sobreposições no primeiro frame de entradas e respawns.
  Câmara, Jardins, Arquivo, Limiar e Santuário agora usam a baseline física
  `y=298`; Ágora e Adro usam `y=304`; o retorno alto do Limiar ao Arquivo nasce
  sobre a cornija real em `(555, 58)`. Saves v5 são migrados seletivamente para
  essas superfícies sem deslocar posições legítimas do jogador. O contrato
  `anchor_spawn_runtime_test` instancia as cinco salas com perfil neutro e
  verifica o spawn após `_ready`; `grounding_contract_test` alinha atores,
  props e piso pintado.
- [x] Unificar morte como fim de tentativa, inclusive nas sete salas modulares
  que antes não ouviam o sinal `died`. `GameState.return_to_checkpoint()` agora
  cancela hitstop e troca atomicamente para a cena salva, restaurando inimigos,
  hazards, timers, fase do chefe e arquitetura transitória; colecionáveis e
  decisões persistentes continuam reaplicados pelo perfil.
- [x] Dar função real aos Altares dos Três Dons. Comungar agora salva a cena e
  posição, restaura Essência/Vigor e encerra ações transitórias; o altar do
  Ossuário foi aterrado de `y=298` para a baseline modular `y=304`, e o Adro
  recebeu um altar de preparação a uma sala do Arauto. A repetição de uma
  tentativa deixa de atravessar várias áreas sem inventar checkpoint abstrato.
- [x] Reenquadrar a interface do Altar para o viewport lógico 640×360. O painel
  herdado de 1280×720 saía da tela e usava corpo de 24 px; agora ocupa o centro
  seguro, usa hierarquia 16/11/10 px, quebra status longo e mostra os bindings
  reais de teclado/controle para cada compra e navegação.
- [x] Substituir os objetos de mecânica que ainda pareciam graybox e dar vida
  aos props aprovados sem deslocar sua massa física. Em 01/08, o fragmento dos
  Jardins, o peso de Prometeu e a pedra-chave da Ordem receberam bitmaps
  autorais; portais usam sigilos próprios em vez de losangos, correntes possuem
  textura de elo e `RitualPropMotion` move somente brasa, poeira e energia. A
  superfície de cada portal virou parâmetro explícito e ganhou teste contra
  flutuação. Em 01/08, quatro passes PixelLab foram curados em loops de cinco
  quadros: incensário, relicário, pedra-chave e altar. As saídas brutas que
  redesenhavam pedra/metal foram rejeitadas; `PropFrameAnimator` troca somente
  textura e o pipeline reproduzível preserva base, pivô e linha de contato.
  Em 11/08, uma nova auditoria GPU das sete salas modulares confirmou atores e
  props apoiados. As galerias agora alternam as três cornijas autorais sem mudar
  colisão ou envelope de salto, e os Ecos do Vaso usam seus brasões aprovados em
  vez do último losango vetorial remanescente. Um runner CLI reutilizável executa
  os drivers `Node` sem cenas temporárias e continua isolando save/telemetria.
  **Pendente:** produzir one-shots de interação/ruptura apenas para os props que
  sobreviverem ao próximo playtest humano, evitando polir feedback descartável.
- [x] Produzir foley por material, assinaturas dos Ecos/inimigos, ambientes
  regionais, transições e mix separado de música/efeitos/ambiente. Pedra recebeu
  passos alternados/ruptura; cada Eco e novo inimigo tem assinatura; Cripta do
  Vento e Arquivo ganharam ambientes, áreas têm sting e o mix usa Music, SFX,
  Ambience e UI com volumes independentes.
- [x] Adicionar remapeamento, glifos adaptativos, escala de HUD, intensidade de
  tremor, redução de flashes, alto contraste e decisão explícita de slots. O
  menu de pausa ganhou páginas de Acessibilidade/Controles, oito ações
  remapeáveis, glifos por último dispositivo, HUD 75–135%, tremor 0–100%,
  redução de flashes, contraste reforçado e aviso de slot único/autosave.
  Em 11/08, a auditoria encontrou prompts públicos ainda presos a `E/B`, `F/X`,
  `Q/Y` e escolhas fixas. Todos agora usam tokens semânticos resolvidos pelo
  binding corrente; HUD, mapa e página de controles reagem à troca de dispositivo,
  e drift analógico abaixo de 0,5 não substitui instruções de teclado. Direcionais
  de controle exibem setas legíveis em vez de números internos de botão.
  A persistência também foi corrigida: antes, remaps de gamepad funcionavam só
  até fechar o jogo. O formato atual grava teclado e botão por ação, carrega os
  dois no boot e aceita o inteiro legado sem apagar o binding de controle.
- [x] Fechar a instrumentação local do playtest. O schema 4 registra rota e
  tempo por sala, dano por golpe/fonte, mortes por sala, hesitações, ataques,
  conexões, uso/acerto de Eco, Manifestação, fatos de progressão e frame pacing
  agregado por faixas. Não coleta identificadores pessoais nem amostras por
  frame; sessões têm timestamp+serial, escrita atômica e limites de volume.
  O analisador continua aceitando schema 3 legado sem inventar desempenho.
  Drivers de captura usam `CaptureRuntimeGuard`: QA visual não persiste save nem
  substitui `latest-session.json`. A falha foi encontrada quando uma captura de
  4,3 s atravessou sete salas e apareceu como a rodada mais recente; APIs de
  telemetria desabilitadas agora também ignoram chamadas diretas do `GameState`.
  A repetição real das 14 capturas em GPU preservou exatamente o SHA-256
  `46DF2D0A2AE382CF9E718B61F89662D9122AB358598F5356B8F48C47B5A79B1C`
  de `latest-session.json`; as imagens regeneráveis foram removidas em seguida.
  O mesmo guard agora rejeita headless antes de consultar a textura do viewport,
  em vez de cair em `texture_2d_get` ou deixar processo gráfico órfão.
  Contrato em [Telemetria de playtest](docs/TELEMETRIA_PLAYTEST.md).
- [x] Transformar a telemetria bruta em diagnóstico local auditável. O
  `tools/analisar_playtest.py` rejeita schema/privacidade/cronologia inválidos,
  verifica totais e produz cobertura, conversão de combate/Ecos e sinais
  exploratórios em Markdown ou JSON. Cinco testes Python integram o gate; os
  limiares nunca aprovam qualidade nem substituem vídeo, entrevista ou P0/P1.
- [ ] Rodar sessão humana em hardware-alvo e corrigir problemas observados.
  Cada rodada fica em `user://playtests/`; `latest-session.json` é transacional,
  boot/menu vazio não apaga evidência anterior e Novo Jogo encerra a rodada
  atual. Falta uma sessão humana real na build final.
  A sessão local mais recente auditada em 11/08/2026 tinha 4,3 s, zero input e
  sete salas: era uma captura automatizada anterior ao isolamento e foi
  corretamente rejeitada como smoke, não como evidência humana.
  `tools/executar_playtest.ps1` agora fixa hash/tamanho da build, espera a rodada
  e arquiva sessão, save final, diagnóstico e formulário humano sem coletar
  hostname. Por padrão a build recebe `APPDATA` temporário e começa limpa sem
  tocar no perfil pessoal; `-UsarPerfilExistente` é opt-in e
  `-SomentePreparar` valida o kit sem abrir o jogo. Um probe da export confirmou
  `user://` isolado, exit 0, preservação do hash real e limpeza do temporário.
  Roteiro e critérios: [Protocolo de playtest humano](docs/HUMAN_PLAYTEST_PROTOCOL.md).
- [x] Auditar performance, vazamentos, estrutura de assets, testes e build; só
  concluir com todos os critérios mensuráveis do documento de direção provados.
  O carregador de animações numeradas agora memoriza apenas sequências válidas,
  compartilha `Texture2D` e entrega arrays isolados por consumidor; slots de arte
  ausentes continuam fora do cache para aceitar hot-import durante produção.
  O look-ahead deixou de somar um viés oculto de 105 px: a origem horizontal da
  câmera agora é neutra e o próprio Vaso publica facing simétrico de ±72 px em
  qualquer sala, enquanto salas possuem apenas limites e impulsos de impacto.
  A auditoria pública em GPU encontrou o Arquivo revelando 72 px lógicos fora
  dos limites: `Camera2D` limita o centro antes de aplicar `offset`. O diretor
  agora limita look-ahead, foco e tremor ao espaço visível; no Arquivo de 640 px
  o offset de borda é zero. O fundo de 602 px também passou a cobrir os 640 px
  lógicos, eliminando as faixas pretas dos dois lados sem alterar o percurso.
  Trocas públicas agora passam por carregamento threaded coberto por fade;
  menus, portais, morte e retorno aguardam o `PackedScene`, dois frames de
  estabilização e revelação sem expor o custo frio. Contrato em
  [Transição e carregamento de salas](docs/SCENE_TRANSITION_PIPELINE.md).
  Em 12/08/2026, após integrar frame pacing ao diagnóstico, cinco contratos
  Python e as 23 suítes Godot passaram sem `ERROR`; menu, cinco áreas e Câmara
  de QA também passaram em 7/7 smokes de cena. Todo processo que abre o jogo
  durante esse gate usa um `APPDATA` descartável; somente o editor exportador
  acessa o perfil real para localizar os templates oficiais, sem executar a
  build nesse perfil. A auditoria final das 12 salas mediu
  78,28–659,70 ms na primeira instanciação fria, 45,92–65,62 MB de memória
  estática e 123,4–145,0 FPS no runner headless sem VSync.
  A export Windows foi regenerada após a auditoria visual em
  `build/windows/EchoesOfDivinity.exe` (129.797.448 bytes; SHA-256
  `921AB4DCDCCB7AE32E9B78C9941198C7B03A26DE33C64741333A20CD6B29E1F2`)
  e encerrou o teste de carga sem interface com código 0 em 12/08/2026. A auditoria
  de referências removeu outros 6,69 MB do PCK: fundos de protótipo, famílias
  rejeitadas do Arauto/minotauro/sentinela, sprites antigos do jogador e VFX
  reservados ficaram fora sem excluir as salas carregadas pelo grafo dinâmico.
  A pasta `build/windows` contém apenas o executável canônico; fontes 2K,
  testes, ferramentas, laboratórios internos, `tmp`, artifacts e bibliotecas de
  exemplo também não entram na build. `tmp/` voltou a conter somente `.gdignore`
  após remover capturas regeneráveis. Permanece o gate qualitativo de playtest.

## Execução atual — Sprint 7: Reconstrução da vertical slice

**Status: mínimo técnico integrado; playtest humano final pendente (29/07/2026)**

**Direção vigente:** [Bíblia da Vertical Slice](docs/VERTICAL_SLICE_BIBLE.md).
Ecos Divinos são o gancho central: cada afinidade precisa alterar visual,
combate, navegação ou reação do mundo — não apenas números.

### Gate de QA — 29/07/2026

- [x] Corrigir crash ao coletar o fragmento/Eco nos Jardins Mortos. O pulso de
  `Aura/Core` usava um tween infinito pertencente à sala; após `queue_free()` do
  fragmento, o loop continuava sem alvos e o Godot reportava `Infinite loop
  detected`. Pulso e fade agora pertencem ao próprio fragmento, e a coleta é
  idempotente mesmo com input/callback no mesmo frame.
- [x] Eliminar a mesma falha latente ao trocar afinidade: tweens infinitos das
  marcas de Ordem, Memória e Liberdade agora pertencem a cada marca, não ao
  Player que sobrevive ao `queue_free()` dos filhos. A Câmara recebeu a mesma
  correção no fragmento inicial.
- [x] Adicionar `gardens_echo_collection_test.gd`, cobrindo persistência,
  desaparecimento, segunda coleta e troca repetida entre os três Ecos sem loops
  órfãos.

- [x] Triar as sugestões externas contra Bíblia e runtime em
  `docs/REFERENCE_IDEAS_TRIAGE_2026-07-31.md`. Foram preservadas hierarquia
  cromática por profundidade, função explícita de sala e progressão ambiental
  simétrica entre Ecos; métricas incompatíveis, minotauro legado e hitstop como
  navegação foram rejeitados.
- [x] Prototipar um **Selo de Ordem** opcional: arquitetura incompleta que o Eco
  da Ordem recompõe visual e fisicamente, enquanto outros Ecos usam uma rota
  pública mais longa. O Limiar agora possui fragmentos visíveis sem colisão e
  cornija dourada completa com colisão sincronizada; um contrato protege ambos
  os estados e o encaixe exato entre margens.
- [x] Auditar a hierarquia cromática inicial das cinco áreas: fundo azul/cinza de baixo
  contraste, faixa jogável em mármore/bronze e interação/ameaça reservada às
  cores de Eco. Resultado e gates humanos em `docs/COLOR_HIERARCHY_AUDIT.md`;
  corrigir por camada, nunca com filtro global indiscriminado.

- [x] Formalizar a métrica técnica de salas em
  `docs/LEVEL_DESIGN_METRICS.md`: grade de 16 px, viewport 640×360, envelopes
  seguro e extremo de pulo/dash, gramática introdução–conjunção–tensão,
  critérios de câmera e vocabulário arquitetônico helênico.
- [x] Re-grayboxar Limiar e Arquivo contra a métrica real. O Arquivo passou de
  degraus 86/90/90 px para três exposições de 80 px, reposicionou o altar e
  reduziu o limite superior da câmera de -240 para -80. Nenhum desses caminhos
  depende de coyote time ou dash.
- [x] Aplicar a mesma auditoria métrica à Câmara, Jardins e Santuário, sem criar
  plataforma apenas para preencher variedade onde o piso contínuo serve melhor.
  `level_design_metrics_test.gd` protege a linha canônica de 298 px, cobertura
  dos pisos, distância inicial do Arauto e os dois degraus sustentados da rota
  opcional dos Jardins; Câmara e Santuário permanecem horizontais por intenção.
- [x] Limpeza material auditada concluída manualmente: as cinco builds antigas
  foram removidas de `build/windows/`, que contém somente a build canônica
  `EchoesOfDivinity.exe`; `tmp/` e seus 1.748 derivados foram eliminados.
  `artifacts/` permanece preservado como rastreabilidade de produção.
- [x] Criar uma primeira sequência completa de desafio em três exposições:
  ameaça isolada, conjunção com inimigo e ponto de tensão, usando um perigo
  próprio da mitologia grega em vez de espinhos genéricos. O Pêndulo de
  Prometeu possui corrente, peso e hitbox coincidentes; aparece isolado, com
  vento e finalmente sobre o abismo.
- [x] Re-grayboxar o primeiro salto do Limiar: a ponte votiva suspensa reduziu
  a folga física efetiva de aproximadamente 250 px para 111 px e a subida para
  48 px. Cornija, massa soterrada e correntes comunicam toda colisão.

- [x] Iniciar o segundo passe de level design dos Jardins e do Arquivo. Os
  Jardins agora oferecem uma rota processional alta, opcional e fisicamente
  sustentada por ruínas gregas; o fragmento de Memória deixou de ser coleta
  gratuita no corredor e tornou-se recompensa de exploração. O Arquivo recebeu
  uma estante funerária embutida e um acesso de alvenaria quebrado que explicam
  sua função e a subida sem introduzir plataformas flutuantes.
- [x] Produzir e integrar o primeiro kit arquitetônico grego autoral compartilhado
  (`greek-ruin-archive-kit-v1.png`): coluna jônica, pedestal em ruína, catálogo
  funerário e acesso vertical, com croma removido e fonte preservada em
  `artifacts/`.
- [x] Fechar o gate autônomo da rota alta dos Jardins em 1280×720: contrato
  confirma subidas de 68/62 px e vão de 12 px; captura atual confirma rota,
  suporte e separação vertical entre fragmento (y 156), galeria (y 168) e
  telegraph da Sentinela no piso (y 298). Um playtest humano de sensação segue
  recomendado para release, mas não há bloqueio geométrico ou de oclusão.

- [x] Eliminar a causa recorrente de props/inimigos flutuando e plataformas
  invisíveis. Comentários `#` dentro de `.tscn` eram serializados como nomes de
  propriedades e faziam o Godot ignorar o `position`/`offset` seguinte. Todas
  as cenas foram higienizadas; um contrato automatizado agora mede a borda
  opaca dos atores e a compara à superfície física.
- [x] Reconciliar piso pintado e colisão: Jardim (-81 px), Arquivo (+18 px),
  Limiar (-23 px) e Santuário (+36 px). Altares, fragmentos, criança-Eco,
  recompensa opcional, ruínas de foreground, Vaso, Hoplita, Sentinela e Arauto
  compartilham suas linhas de contato visíveis.
- [x] Remover `GroundMiddle` do Limiar da Liberdade. O abismo central não tem
  mais ponte invisível: a travessia usa salto/dash até a arquitetura opcional
  visível, preservando o vazio como parte do level design.

- [x] Auditar visualmente todas as sequências do Vaso em uma folha de contato.
  Ordem e Memória não possuem atuação corporal: apenas aplicam VFX antigos
  sobre a pose corrente. O ataque aéreo concatena queda/pouso e não é uma
  animação de ataque. Sequências GIF isoladas também têm pixel density maior
  que idle/caminhada e explicam o "zoom" entre alguns estados.
- [x] Especificar quatro folhas Retro Diffusion vinculadas ao Vaso atual:
  conjuração de Ordem, Revelação de Memória, Passagem de Liberdade e execução
  aérea. Manifesto: `tools/vessel_ability_jobs.json`.
- [x] Criar processador estrito para as novas folhas: oito células fixas
  128×128, remoção de croma e relatório de borda/baseline. O pipeline proíbe
  redimensionar cada pose separadamente, causa direta da variação de escala.
- [x] Corrigir o extrator atual: filetes horizontais de células vizinhas
  inflavam dois quadros de caminhada e quatro de ataque para 111–114 px.
  Caminhada agora mantém 87 px em todos os quadros; ataques ficam em 81–93 px
  e um teste impede o vazamento/zoom de retornar.
- [x] Gerar e curar poses novas no Retro Diffusion. O endpoint de animação e
  as folhas 3×2 falharam ou retornaram um único ator; o pipeline foi corrigido
  para seis poses Img2Img independentes, tratadas depois com uma escala comum.
  Ordem e Memória preservam a identidade; seis keyframes de alta variação foram
  rejeitados por descaracterizarem rosto, roupa e silhueta.
- [x] Substituir `ATHENA_RUPTURE`, `HADES_REVELATION` e a montagem
  fall/fall/land. Ordem e Memória agora têm conjuração corporal, telegraph e
  impacto sincronizado com VFX procedural próprio. O ataque aéreo usa seis
  poses dedicadas; a leitura da espada ainda pede uma passada artística.
- [x] Remover também `HERMES_DASH`: a Passagem entre Ecos já contém movimento
  e energia autorais suficientes, e a textura independente mantinha linguagem
  visual da implementação anterior.
- [x] Correção de identidade após playtest: a aprovação acima ainda era
  permissiva demais. As poses Retro de Ordem, Memória e ataque aéreo eram
  personagens semelhantes, não o Vessel exato, e foram removidas de `assets`.
  Q agora usa somente `idle_advanced`/`stage_2_rite`, o aéreo usa
  `titan_jump` e o carregado usa três poses limpas extraídas de
  `advanced motion.gif`. `ritual-cleave` e `hermes-dash` também deixaram o
  renderer do protagonista; os impactos independentes são procedurais.
- [x] Inventariar o novo lote de exemplos (`Lost Lamb`, biblioteca modular,
  `spin off` e `GothicVania`). Nenhum arquivo foi promovido automaticamente:
  a melhor contribuição é o vocabulário modular de estantes, escadas, livros
  e apoios verticais para reconstruir o Arquivo com arte autoral.
- [x] Registrar a confirmação do titular de que `Lost Lamb`, `Full Asset 1/2`,
  PSD, `spin off` e `GothicVania` possuem licenças livres.
- [x] Promover seletivamente as pilhas de livros do `spin off` como dressing
  não-colisivo do Arquivo, com escala e modulação da sala; nenhuma folha ou
  pack completo entra no runtime sem curadoria individual.
- [x] Produzir um kit autoral do Arquivo inspirado apenas nos princípios
  estruturais aprovados: `greek-ruin-archive-kit-v1.png` fornece coluna/capitel,
  pedestal, catálogo funerário e acesso vertical; estante embutida, alvenaria
  quebrada e pilhas de livros foram compostas seletivamente no Arquivo. A fonte
  gerada foi preservada em `artifacts/`, sem promover o pack de referência.
- [x] Corrigir a regressão de hierarquia visual observada no Arquivo: o canvas
  128×128 continha silhuetas de até 114 px para um corpo físico de 62 px.
  `VISUAL_SCALE` agora é um contrato único do renderer, aplicado também a
  squash, pouso e rito, sem hacks por sala ou mudança de hitbox.
- [x] Reancorar o altar superior do Arquivo sobre a plataforma e integrar as
  três plataformas com suportes/botantes. O tablete secreto agora pertence à
  parede por socket e correntes, em vez de ler como item solto no vazio.
- [x] Fechar o gate visual autônomo do Vaso a 72% no Arquivo, Jardins e Arauto.
  As três capturas 1280×720 em `artifacts/qa-captures/2026-07-31-final-gates/`
  preservam silhueta, baseline e contraste sem dominar a arquitetura; nenhum
  ajuste local foi criado. A constante global permanece como único controle.

- [x] Aprovar o rework autoral do Vaso como nova direção oficial e registrar
  identidade, regra da espada fragmentada, Stage 2, lista de animações, formato
  de entrega e gate de integração em `docs/VESSEL_REWORK_ART_DIRECTION.md`.
- [x] Extrair e integrar o rework autoral sem editar os originais: idle,
  caminhada, salto, queda, pouso, dash, dois cortes, finalizador, dano e morte
  agora compartilham canvas 128×128, pivô de pés e escala reproduzíveis.
- [x] Implementar o Stage 2 como evolução de silhueta, sem trocar o corpo durante
  ações: halo divino fragmentado, rito ciano one-shot e ativação durante a
  ruptura da segunda fase do Arauto; o laboratório de combate o expõe para QA.
- [x] Auditar `advanced motion.gif`: aprovado como referência de secondary
  movimento secundário e ritmo, mas não importado como atlas porque anima a folha de contato
  inteira. O runtime usa sequências isoladas e VFX independentes.
- [x] Tratar o segundo lote autoral do Vaso: cinco GIFs isolados foram
  normalizados com alfa real e âncora corporal comum. O idle do Portador surge
  como pontuação rara após repouso; a contenção divina substitui o rito
  procedural de Stage 2; Passagem entre Ecos anima o Echo Dash de Liberdade.
- [x] Substituir integralmente o Arauto anterior pelo rework autoral de mármore,
  bronze escuro, fissuras ciano e machado ritual. Idle, marcha, corte,
  investida, ruptura, dano e morte usam a mesma silhueta; o retrato do HUD
  também foi derivado da nova prancha.
- [x] Produzir o passe v2 do Arauto sem arquitetura baked nas reações e com
  animações corporais dedicadas: quatro staggers crescentes e quatro estágios
  de colapso/queda do machado substituem o flash e a desintegração derivados.
  A fonte cromada e a versão com alfa ficam em `artifacts/last-herald-rework-v2/`;
  o extrator usa a prancha limpa e mantém a máscara apenas como fallback.
- [x] Prototipar Salto do Titã e asas de mármore no Átrio das Medidas, sala de
  QA sem save ou progressão. `VESSEL_MOBILITY_PROTOTYPES.md` fixa entrada,
  custo 6/8, impulsos 780/470, cancelamento, cápsula invariável, uso único das
  asas e o veto explícito a alterar os gaps atuais do Arquivo/Limiar.
- [x] Promover a Manifestação Divina como clímax próprio do Estágio 2 no
  Santuário e na Câmara de Combate: telegraph 0,52 s, dano radial 8, impacto de
  câmera 9 e teto de 18 raios + 2 anéis. A colisão agora é um círculo dedicado
  de 140 px coerente com o VFX; não escala a hitbox de Memória, não aplica sua
  marca e publica `Divindade` em feedback/telemetria. O contrato está em
  `docs/DIVINE_MANIFESTATION.md`; nenhum GIF-sheet entra no runtime.
- [x] Substituir o reaproveitamento de caminhada no arco aéreo por oito poses
  próprias do Vaso: compressão, decolagem, subida, ápice, queda, execução
  descendente e pouso. A pose vertical coincide com a janela física do golpe.
- [x] Sincronizar a animação do Vaso à timeline física: preparação, contato e
  recuperação agora selecionam quadros próprios, inclusive no golpe carregado
  e aéreo. O combo recebeu transferência de peso e root motion progressivo; o
  VFX foi reescalado para preservar a leitura da silhueta.
- [x] Concluir a auditoria integral de produto e registrar P0/P1/P2, quality
  gates e roadmap em `docs/VERTICAL_SLICE_AUDIT_2026-07-29.md`.
- [x] Executar o primeiro passe de composição da Câmara: remover piso visual
  duplicado, eliminar vazio e limite exposto, reduzir/reancorar o altar e
  validar o resultado por captura em 1280×720.
- [x] Executar o primeiro passe dos Jardins: eliminar faixa exposta, unificar
  chão/fundo, reescalar o relicário e impedir respawn sobreposto ao checkpoint.
- [x] Substituir a arena 320×180 ampliada do Santuário por um plano autoral
  1672×941 coerente com Câmara/Jardins, promovido somente após teste em cena.
- [x] Transformar Hoplita, Sentinela e Arauto em cenas de ator reutilizáveis;
  áreas públicas e Câmara de QA agora instanciam exatamente os mesmos prefabs.
- [x] Migrar o dano da lança do Hoplita de checagem por distância para timeline
  e `CombatHitbox` física com um acerto por alvo.
- [x] Criar teste Godot headless para timeline, contrato de dano e hitbox física;
  regressão aprovada junto aos smoke tests das cenas.
- [x] Criar front-end de produto e torná-lo a entrada oficial: Continuar, Novo
  Jogo confirmado, Opções persistentes e Sair; captura aprovada em 1280×720.
- [x] Tornar o HUD reativo ao sinal `vitals_changed`, removendo polling de
  propriedades por string a cada frame.
- [x] Executar smoke tests Godot 4.7.1 na Câmara do Despertar, Jardins Mortos,
  Santuário Final e Câmara de QA; todas as quatro cenas carregam sem erro de
  script ou recurso ausente.
- [x] Promover Arquivo da Memória e Limiar da Liberdade como cenas públicas,
  com mecânicas, checkpoint, recompensa opcional, captura e transições reais.
- [x] Executar a parcela automatizável do checklist em `combat_lab.tscn`,
  incluindo movimento, colisão, timelines físicas, três Ecos, IA, pivôs, HUD,
  câmera, áudio e limpeza após morte. Sensação e balanceamento continuam
  exigindo observação humana em hardware-alvo.
- [x] Validar estruturalmente Câmara → Jardins → Arquivo → Limiar → Santuário,
  incluindo escolha, checkpoints, memórias, Sentinela, Arauto, fase dois,
  persistência, vitória e epílogo.
- [x] Corrigir falhas observáveis, repetir contratos/smokes, registrar capturas
  1280×720 e gerar uma build Windows reproduzível.
- [x] Remover o controlador monolítico órfão `vertical_slice.gd`, consolidar
  `chamber_awaken.gd` como fonte canônica da Câmara e proteger esse contrato
  no teste de fluxo para impedir que código morto retorne à exportação.
- [x] Reconstruir o primeiro plano da Câmara com piso funerário contínuo,
  selo quebrável persistente, mão/coroa como memória ambiental, cinza em
  movimento e moldura de HUD curada; registrar também todos os candidatos
  PixelLab/Retro rejeitados para que não retornem ao runtime.

## Sprint 2 — Protagonista ritualístico (prioridade visual)

- [x] Criar no PixelLab um protagonista lateral próprio: guerreiro ritualístico,
  espada pesada, silhueta legível e paleta azul-ciano/roxo.
- [x] Revisar a identidade visual antes de qualquer promoção para `assets/`.
- [x] Gerar e integrar idle respirando, caminhada pesada, ataque horizontal
  ritualístico, dash e dano. Idle, caminhada, ataque, dash e dano agora usam
  uma família lateral coerente; subida, queda e pouso usam poses distintas da
  mesma família v4, sem retornar ao idle deformado.
- [x] Remover a dependência visual da folha top-down legada sem quebrar hitbox,
  HUD, combate, escolhas ou o ciclo de salas.
- [x] Gerar e revisar a Sentinela Fragmentada no PixelLab para substituir o
  inimigo-base estático após a conclusão da fundação do protagonista.
- [x] Cobrir estados, recursos, dano, dash, três Ecos e poses aéreas no teste
  `player_runtime_test.gd`; validação subjetiva permanece no checklist humano.

## Sprint 3 — Curadoria de assets e presença sonora

- [x] Auditar os assets recebidos e registrar origem, compatibilidade e licença.
- [x] Integrar somente o áudio de uso comercial verificável: ambiente, confronto e impacto.
- [x] Substituir o minotauro licenciado por um Último Arauto autoral: idle,
  marcha, corte, investida, ruptura, dano e morte usam sequências próprias.
- [x] Polir o confronto do Arauto: barra própria, distância estável, três
  ataques legíveis, stagger, fase dois, reação da arena e queda corporal.
- [x] Corrigir ancoragem visual: pés do Viajante e base do Arauto agora usam os offsets transparentes medidos nos PNGs; barra do chefe não sobrepõe o HUD.
- [x] Rejeitar a troca parcial de skin do Eco da Ordem: a variante permanece
  referência e o runtime usa marcas sobre a forma ritualística base em todas
  as ações, evitando alternância de personagem entre estados.
- [x] Revisar os resultados PixelLab pendentes: Hoplita, Sentinela e Arauto
  aprovados foram promovidos; conceitos inconsistentes ficaram em `artifacts/`.

- [x] Migração para plataforma lateral: gravidade, pulo variável, colisão e câmera horizontal.
- [x] Sprite, ataque básico, VFX de corte, poeira de salto/pouso e kit visual inicial gerado via Retro Diffusion.
- [x] Adicionar hit-stop, recuo e tremor de câmera em impactos.
- [x] Implementar a Sentinela de Pedra como inimigo-base: patrulha, perseguição, aviso, investida, hitbox e reação a dano.
- [x] Preparar a primeira escolha de Eco em altar: Dominar (Ordem), Purificar (Memória) ou Despedaçar (Liberdade).
- [x] Base de produção visual: gateway local Retro Diffusion e PixelLab, catálogo seguro de jobs, spawn múltiplo de inimigos, HUD ornamental, diálogo com efeito de digitação e VFX extensível. O altar de Eco aprovado foi promovido após revisão visual.
- [x] Cobertura inicial de regras puras e HUD de teste: colisão AABB, typewriter, medidores, cooldowns, afinidades e prompts contextuais.
- [x] Corrigir arquitetura de interface: HUD, diálogo, prompts e escolhas vivem em overlay fixo e não acompanham a câmera horizontal.
- [x] Primeira microprogressão fechada: tutorial de controles, escolha obrigatória de Eco, recompensa imediata por afinidade, portal inicial bloqueado e Sentinela como confronto de passagem.
- [x] Formalizar ataque carregado, ataque aéreo e dash como estados distintos (combo de 3 golpes, golpe descendente, Eco Dash e ataque carregado com preparação concluídos).
- [x] Fechar o mínimo de combate ponta a ponta com contratos físicos, regressão
  de estados e Câmara de QA; tuning subjetivo segue como gate humano.
- [x] Aprovar HUD e diálogo code-native como solução final do slice. Molduras
  recusadas não serão promovidas apenas para preencher um checkbox.

## Sprint 4 — Direção de arte única e curadoria de referências

- [x] Auditar os novos packs de cemitério e VFX sem promovê-los indiscriminadamente.
- [x] Usar a camada neutra de lua/nuvens no Limiar da Liberdade, preservando a direção grega e lateral.
- [x] Separar a fila de arte própria do vertical slice por impacto, finalidade e rota de produção.
- [x] Consumir a recarga do PixelLab com uma biblioteca de produção rastreável: 40/40 gerações aplicadas a Hoplita, chefes, NPCs, relíquias, inimigos, cenários, UI, VFX e Ecos. Somente o Hoplita aprovado foi promovido ao runtime.
- [x] Substituir a dissipação abrupta do Hoplita por uma morte lateral completa, mantendo os demais inimigos na dissipação até terem animações próprias aprovadas.
- [x] Substituir o placeholder da Sentinela de Pedra por uma Sentinela Fragmentada lateral, com passo pesado e soco de preparação longa.
- [x] Criar a primeira transição cinematográfica de chefe: silêncio ao entrar no Santuário, passos de tensão, revelação do Arauto, título e trilha de confronto somente após a introdução.
- [x] Tornar a ruptura da segunda fase legível no runtime: explosão procedural de fragmentos de mármore, ouro e Eco violeta, tremor e trava breve de controle; VFX gerado só substitui esta solução após revisão.
- [x] Dar vida contínua à arena do Arauto com chuva de cinzas e névoa em camadas, sem depender de assets de licença indefinida.
- [x] Integrar feedback sonoro licenciado para preparação de espada, dano, absorção de Eco, portal e tentativa de portal bloqueado.
- [x] Corrigir orientação nativa invertida do Arauto, promover classes de tipo no renderer e reancorar Hoplita/Sentinela pelos pixels opacos reais. Ecos voltaram a ser aura/habilidade até as variantes visuais passarem por revisão de silhueta.
- [x] Adicionar entrada cinematográfica curta ao Arauto e surgimento especial do Vaso: fade, trava breve de controle, título, silêncio/transição de trilha e retorno ao jogo.
## Sprint 5 — O Vaso Divino

- [x] Definir que o protagonista mantém a mesma silhueta e é invadido por Marcas Divinas, em vez de receber skins ou upgrades tradicionais.
- [x] Consolidar a referência visual aprovada: máscara branca quebrada, capa vinho, armadura azul-petróleo/bronze e espadão único; cada marco altera no máximo duas camadas legíveis.
- [x] Conectar o drop do Arauto e as escolhas de Eco a Marcas persistentes de estado, sem substituir sprite-base, arma ou hitbox.
- [x] Fechar a camada visual mínima do Vaso com marcas discretas de Ordem,
  Memória e Liberdade, preservando máscara, armadura e arma únicas.
- [x] Recriar os VFX de combate: corte ritual, Ruptura de Atena, Revelação de Hades e Dash de Hermes usam assets isolados, em vez de gradientes ou armas duplicadas.
- [x] Produzir marcas para as três afinidades jogáveis do slice: Ordem, Memória
  e Liberdade. Ares, Atlas e Cronos são conteúdo pós-slice.
- [x] Integrar impactos distintos das três afinidades jogáveis: Ruptura,
  Revelação e Eco Dash têm silhueta, cor e função próprias.
- [x] Produzir e revisar uma primeira criatura exclusiva antes de ampliar o número de inimigos. **Hoplita Corrompido** entrou no Arquivo da Memória com idle, patrulha, investida de lança e reação a dano; animação de morte continua sendo melhoria visual, não bloqueio de gameplay.

## Sprint 6 — Migração nativa para Steam

- [x] Escolher Godot 4 como runtime principal para a publicação desktop, mantendo o protótipo DOM como referência temporária.
- [x] Criar a primeira sala nativa: `CharacterBody2D`, gravidade, pulo, colisão, câmera, HUD, efeitos de ataque/Eco e altar interativo com escolha de afinidade.
- [x] Transferir o inimigo-base para o runtime nativo: Hoplita Corrompido com perseguição, ataque com janela ativa, dano, recuo, vida e morte.
- [x] Integrar o primeiro passe de feedback nativo: ambiente, som de corte/acerto/dano e tremor curto de câmera em impactos.
- [x] Levar o primeiro chefe para a cena Godot: limiar de despertar, HUD próprio, ciclo pesado de aproximação/golpe e segunda fase de velocidade.
- [x] Adicionar estado nativo persistente: Eco escolhido, checkpoint do altar, morte/renascimento e chefe derrotado são salvos em `user://`.
- [x] Fazer os Ecos alterarem gameplay no runtime nativo: Ordem usa Ruptura frontal, Memória usa Revelação em área e Liberdade converte `Q` em Eco Dash.
- [x] Criar a primeira transição de áreas Godot: a Câmara do Despertar abre os Jardins Mortos após o Arauto; cada lado salva checkpoint e o Vaso é uma cena reutilizável.
- [x] Promover a Sentinela de Mármore licenciada nos Jardins Mortos: folha recortada por região, perseguição pesada, telegraph longo, impacto tardio, dano, recuo, tremor de câmera e dissipação.
- [x] Polir a sensação de controle do Vaso: coyote time, buffer de pulo, queda variável, aterrissagem com poeira/squash/tremor, dash com afterimage e combo de três golpes com startup, janela ativa e recovery próprios.
- [x] Repassar os Jardins Mortos: motas ambientais e importação Godot isolada das bibliotecas de referência. Ruínas, altar e plataformas gerados foram rejeitados após teste real por alpha/composição inadequados.
- [x] Catalogar a biblioteca Aekashics sem introduzir dependências indevidas: candidatos laterais, referências frontais, risco de matriz RPG Maker/DragonBones e regra de atribuição foram registrados.
- [x] Corrigir a apresentação da build Godot: Vaso, Hoplita e Sentinela foram reancorados pela borda opaca dos PNGs; o Hoplita agora conclui a animação de morte, desabilita colisão e sai da cena em vez de congelar no primeiro quadro.
- [x] Validar o contrato da Sentinela Fragmentada promovida; o Golem Ort não
  entra como segundo inimigo enquanto não houver função e releitura próprias.
- [x] Completar a paridade das cinco áreas da vertical slice no Godot.
- [x] Configurar e produzir export Windows Desktop reproduzível. Steamworks
  permanece gate externo até existirem SDK, App ID e credenciais reais.

## Sprint 7 — Reconstrução de Vertical Slice (quality gate)

**Base de decisão:** [Auditoria de produção](docs/VERTICAL_SLICE_AUDIT_2026-07-28.md).
Nenhuma expansão de conteúdo começa antes de converter os achados críticos em
sistemas reutilizáveis e em uma primeira sala que pareça produto, não debug.

- [x] Auditar runtime Godot, scripts, cenas, assets ativos, testes e documentação.
- [x] Declarar Godot como fonte única de verdade e isolar o protótipo web legado
  em `legacy/web-prototype/`. O gateway Retro Diffusion e suas ferramentas
  permanecem na raiz como pipeline de produção, não como runtime jogável.
- [x] Centralizar os comandos nativos em `InputManager`, seguindo o Volume X da
  Bíblia: Player e UI não interpretam teclas diretamente; bindings ficam prontos
  para remapeamento e gamepad.
- [x] Consolidar e documentar os contratos nativos reutilizáveis. `CombatActor`,
  `AttackTimeline`, `CombatHitbox`, `CameraDirector` e `GameHUD` já cobrem ator,
  combate, hurtbox/hitbox, câmera e HUD; `FrameAnimationLibrary` formaliza
  sequências numeradas e os prefabs concentram pivô/colisor visual.
- [x] Substituir o tremor aleatório duplicado por `CameraDirector`, com
  look-ahead e impacto determinístico reutilizáveis; preservar a landing por
  uma janela real em vez de apagá-la no mesmo tick.
- [x] Reconstruir o Vaso com estados completos e uma única família visual: a
  máquina nativa agora diferencia idle, caminhada, preparação/subida/queda do
  pulo, aterrissagem, dash, ataque, dano, morte e bloqueio; regressão automatizada
  impede retorno ao idle durante o arco aéreo.
- [x] Validar por contratos e capturas Hoplita, Sentinela e Arauto em IA,
  telegraph, stagger, morte e ancoragem. Tuning de sensação segue humano.
- [x] Extrair `CombatActor` nativo e migrar o Hoplita Corrompido como primeiro
  consumidor: vida, dano, knockback, invulnerabilidade e morte deixam de ser
  regras locais duplicadas.
- [x] Substituir alcance global do ataque básico por `AttackTimeline` e
  `CombatHitbox`: o Vaso e a Sentinela agora têm startup, janela ativa física,
  recovery e apenas um acerto por alvo a cada golpe.
- [x] Migrar a Sentinela de Mármore para `CombatActor`: vida, dano, knockback,
  morte e limpeza de colisão seguem o mesmo contrato do Hoplita; ela não deixa
  um corpo invisível e ativo após a dissipação.
- [x] Migrar O Último Arauto para `CombatActor`, `AttackTimeline` e
  `CombatHitbox`. A fase dois alterna golpe ritual e investida telegrafada,
  mudando posicionamento e decisão do jogador em vez de só acelerar o chefe.
- [x] Remover o último resolvedor global de dano: Ruptura (Ordem) e Revelação
  (Memória) usam hitboxes físicas próprias; Liberdade preserva o papel puro de
  mobilidade, conforme a identidade dos Ecos.
- [x] Extrair `GameHUD` para uma cena reutilizável: ele observa o estado do
  Vaso e apresenta área, Eco, Essência, Vigor e prompt; cenas não desenham nem
  atualizam UI de combate diretamente.
- [x] Criar `combat_lab.tscn`: câmara interna de QA para validar Vaso, Hoplita,
  Sentinela, Arauto, pivôs, timelines e hitboxes sem contaminar o fluxo público
  das áreas da vertical slice. Em 11/08, o laboratório passou a cumprir o
  próprio checklist: Oráculo, Harpia e Portador ocupam estações sequenciais
  após o Arauto, com piso/câmera até x=3400 e contrato nativo de presença.
- [x] Versionar e migrar o perfil salvo: checkpoints, Eco e derrotas passam por
  validação defensiva; um save antigo/inválido não aponta a build para cena ou
  posição inexistentes. A escrita agora usa arquivo pendente validado, promoção
  atômica e backup da última versão; JSON principal truncado recupera o backup
  sem transformá-lo em uma nova cópia corrompida.
- [x] Registrar checklist manual reproduzível para a Câmara de QA: presença,
  janelas de dano, Ecos, IA, câmera, HUD, áudio e limpeza de morte têm critério
  de aceite antes de qualquer promoção de sala ou asset.
- [x] Transformar Câmara do Despertar em abertura dirigida, com HUD reutilizável
  e narrativa ambiental. O fluxo público agora termina na escolha de Eco e na
  transição aos Jardins; o corredor/chefe legado foi removido do enquadramento.
  A primeira composição de três planos, luz-guia, correntes e estátua sem rosto
  foi implementada manualmente. O primeiro fundo lateral aprovado pelo Retro
  Diffusion já substitui a camada genérica. O kit modular foi retirado da cena
  pública após revelar fundo opaco e escala incompatível; o salto inicial e a
  altura opcional agora usam geometria de ruína sem assets com caixa preta.
  Escala/colisão foram cobertas por smoke, captura e percurso automatizável.
- [x] Criar a primeira recompensa de exploração: a Memória da Coroa exige a
  altura opcional, persiste no save e entrega uma linha ambiental sem conceder
  poder obrigatório.
- [x] Remover a composição provisória da Câmara que não passava em captura:
  estátua/correntes geométricas, plataformas com fundo opaco e Hoplita fora de
  contexto saíram da abertura pública. O HUD nativo também deixou as barras
  padrão cinzas e passou a usar painéis compactos próprios.
- [x] Promover um atlas lateral transparente do PixelLab e montar o terreno em
  células de 32px por `RuinTerrain`; Câmara e Jardins agora compartilham a
  mesma família de pedra e não escalam imagens-diorama como plataformas.
- [x] Substituir o plano de fundo lunar excessivamente saturado da Câmara por
  Ruínas Enevoadas: colunas quebradas, mármore, névoa dessaturada e silhueta
  divina distante, gerados no PixelLab a partir do briefing de direção de arte.
- [x] Limpar os últimos marcadores visuais explícitos da abertura: o altar
  roxo/ciano foi trocado por uma relíquia de mármore tomada por raízes, a memória
  virou uma marca âmbar discreta junto ao solo e os degraus/platôs avulsos saíram
  da Câmara e dos Jardins. A exploração opcional continua ambiental, sem parecer
  uma sequência de blocos do editor.
- [x] Criar o Santuário Final como arena própria do Último Arauto e conectar os
  Jardins a ele após a derrota da Sentinela; tutorial, guarda e clímax deixam
  de competir pela mesma cena.
- [x] Reconstruir Jardins Mortos como micro-loop explorável antes de adicionar
  a próxima área ou habilidade. A rota principal agora tem santuário de
  checkpoint, Sentinela de passagem e portão do Santuário; raízes no próprio
  trajeto escondem a memória persistente **Raiz no Mármore**, sem um platô
  artificial. Leitura visual e retorno foram cobertos no gate técnico; o
  playtest humano continua sendo o gate de tuning.
- [x] Corrigir composição horizontal dos Jardins Mortos: o plano de fundo agora
  pertence ao mesmo `World` da câmera, mantém sua transformação em runtime e
  cobre a rota até o portão leste. O ponto posterior à Sentinela foi reproduzido
  e aprovado em captura 1280×720 sem revelar a cor de limpeza.
- [x] Unificar a composição dos Jardins Mortos: os fundos opacos concorrentes
  foram retirados e substituídos por uma família única de ruínas greco-rompidas,
  curada no Retro Diffusion em 320×180. Raízes, relicário e guarda agora leem
  como elementos do mesmo mundo, não como camadas de packs diferentes.
- [x] Reenquadrar os Jardins pela escala do mundo: o Colosso Caído passou a ser
  o plano estrutural único da sala; cristais, tocha ciano, pilares isolados,
  linhas verdes e raízes geométricas foram retirados. A memória agora é um
  vestígio âmbar junto ao solo, não um item flutuante de UI.
- [x] Enquadrar a rota dos Jardins com ruínas orgânicas baixas: colunas
  quebradas, raízes e detritos de mármore usam alpha validado, ficam atrás dos
  atores e não acrescentam colisões ou plataformas artificiais.
- [x] Reenquadrar a Câmara do Despertar como arquitetura única: a máscara
  soterrada, a coroa quebrada e a luz de saída substituem o fundo repetido; a
  inscrição opcional agora repousa no piso, em vez de flutuar como marcador.
- [x] Dar ao Santuário Final uma arena própria: o plano lunar genérico foi
  substituído por prisão de colunatas, correntes e relevo bovino destruído. O
  Último Arauto passa a ser o único corpo vivo de escala dominante na luta.
- [x] Fazer a arena reagir ao Arauto: poeira de mármore e cinzas frias ocupam o
  espaço vazio; a ruptura de fase derruba fragmentos e altera a luz do santuário.
  O encontro comunica prisão se rompendo também fora da barra de vida.
- [x] Conectar telegraph e impacto do Último Arauto à arena: a preparação do
  golpe dá aviso curto e o acerto move câmera, áudio e poeira de pedra. O chefe
  passa a ensinar leitura antes de punir, com massa perceptível no mundo.
- [x] Refatorar o combate do Último Arauto em uma máquina de estados explícita:
  corte curto, investida comprometida e ruptura de chão possuem posturas,
  telegraphs, alcances, timings e recuperações diferentes; fase dois altera a
  sequência, dano acumula stagger e a derrota usa queda corporal em vez de fade
  vertical. O contrato está coberto por `last_herald_contract_test.gd`.
- [x] Inserir a Criança dos Ecos nos Jardins Mortos: um NPC de presença curta e
  fala contextual ao Eco escolhido, persistente no save e sem exposição longa.
  Ela completa o primeiro contato humano da região sem parar a exploração.
- [x] Reestruturar a leitura visual dos Ecos: Ordem, Memória e Liberdade agora
  deixam marcas sutis atrás do Vaso (ouro, inscrições e vento), sem trocar o
  sprite base, sobrepor personagem ou duplicar a espada.

**Regra de escopo:** as cinco áreas são a meta do MVP; cada nova área só entra depois
que movimento, ataque, inimigo-base e escolha de Eco passarem por teste manual.

Gênero
Metroidvania 2D

Inspirações

Blasphemous
Castlevania: Symphony of the Night
Hollow Knight
Dark Souls (narrativa ambiental)
Hyper Light Drifter (atmosfera)
A premissa

Os deuses morreram.

Não Zeus.

Não Hades.

Todos.

As leis do universo começaram a desaparecer junto deles.

Agora o mundo está tentando preencher esse vazio.

Você não é um herói.

Você é um Eco.

Uma consciência criada pelas últimas partículas de divindade existentes.

Você pode se tornar o próximo deus...

...ou impedir que qualquer deus exista novamente.

Objetivo do MVP

Criar uma demonstração de 20 a 40 minutos.

Não mais.

Ela precisa parecer um jogo completo.

Estrutura
Tela Inicial

↓

Prólogo

↓

Tutorial

↓

Exploração

↓

Primeiro Mini Chefe

↓

Nova habilidade

↓

Nova área

↓

Chefe Final da Demo

↓

Final baseado nas escolhas
O mapa
                   CAMPANÁRIO

                        |

      JARDINS ---------- TEMPLO

                        |

              CÂMARA DAS RAÍZES

                        |

                SANTUÁRIO FINAL

Cinco áreas.

Só isso.

Mas extremamente detalhadas.

Área 1
Templo Esquecido

Objetivo:

Aprender

andar
pular
atacar
interagir

Visual

colunas
estátuas partidas
velas apagadas
poeira

Inimigos

Sentinela de Pedra

Ataques

soco
investida
Área 2
Jardins Mortos

Visual

raízes gigantes

árvores secas

flores negras

chuva leve

Inimigos

Esporos

Lobos Corrompidos

Plantas Carnívoras

Objetivo

Introduzir exploração.

Área 3
Câmara das Raízes

Mais escura.

Pouca iluminação.

Muito vertical.

Aqui ganha a primeira habilidade.

Primeira habilidade
Eco Dash

Uma esquiva.

Serve para

combate
exploração
atravessar barreiras
Área 4
Campanário

Muito vento.

Sinos.

Pontes quebradas.

Muito parkour.

Área 5
Santuário Final

Tudo destruído.

Nenhum inimigo.

Só silêncio.

Aqui acontece o chefe.

Chefe
O Último Arauto — minotauro ritualístico, primeiro chefe totalmente animado do vertical slice.

Não é um deus.

É o servo do último deus.

Gigante.

Quase um cadáver.

Ataques

Martelo

Laser

Invocação

Queda

Segunda fase

Arranca a própria armadura.

Muito mais rápido.

Jogabilidade

Loop

Explorar

↓

Encontrar inimigos

↓

Ganhar Ecos

↓

Desbloquear memória

↓

Explorar nova área

↓

Chefe

↓

Nova habilidade
Sistema de Ecos

O diferencial.

Não existe XP.

Existe

Eco da Ordem

Eco da Memória

Eco da Liberdade

Cada decisão aumenta um.

Ordem

Visual

Armadura dourada.

Habilidades

Escudos.

Contra-ataques.

Golpes pesados.

Memória

Visual

Runas.

Olhos brilhando.

Habilidades

Tempo.

Ilusões.

Invocações.

Liberdade

Visual

Capa rasgada.

Energia azul.

Movimentos rápidos.

Dash.

Golpes aéreos.

As escolhas

Sempre aparecem em altares.

Exemplo

Você encontra um guerreiro petrificado.

Opção A

Libertar.

Liberdade

Opção B

Transformar em monumento.

Memória

Opção C

Reanimá-lo para servir.

Ordem

Nenhuma resposta certa.

HUD
HP

Barra de Eco

Habilidade equipada

Mapa

Quantidade de Ecos

Mini bússola

Minimalista.

Combate

Botões

Ataque

Ataque carregado

Dash

Pulo

Interagir

Parry
Armas

Começa apenas com

Espada.

Durante a demo

desbloqueia

Lança.

Ataques

Combo

Corte

Corte

Finalizador

Golpe carregado.

Ataque aéreo.

Ataque descendo.

Inimigos

Sentinela

Arqueiro

Sacerdote Corrompido

Lobo

Fantasma

Raiz Viva

Mímico

Gárgula

Esporo

Estátua Viva

Só uns dez.

Muito bem feitos.

NPCs
O Escriba

Conta a história.

A Cega

Lê os Ecos.

Mostra sua afinidade.

O Ferreiro

Melhora armas.

O Peregrino

Mercador.

Trilha

Templo

Piano.

Cordas.

Boss

Coral.

Órgão.

Percussão.

Sons

Espada metálica.

Pedras caindo.

Vento.

Correntes.

Respiração.

Eco.

Tudo extremamente importante.

Visual

Pixel Art

320x180

Escalado para Full HD.

Luz dinâmica.

Parallax.

Névoa.

Bloom leve.

Chuva.

Partículas.

Interface

Muito semelhante aos souls.

Escura.

Minimalista.

Pouco texto.

História

Não conte tudo.

Mostre.

Exemplo

Em vez de dizer

"Aqui morreu um deus."

Mostre

Uma espada de 40 metros.

Cravada numa montanha.

O jogador entende sozinho.

O verdadeiro diferencial

Aqui está a ideia que eu mais exploraria.

Os chefes não são apenas obstáculos. Eles são Ecos das antigas divindades. Você nunca enfrenta Zeus, Atena ou Hades diretamente. Você enfrenta aquilo que sobrou deles: conceitos quebrados.

Por exemplo:

O Arauto da Guerra: uma armadura vazia movida apenas pelo desejo de conflito.
A Tecelã da Memória: uma figura coberta por pergaminhos vivos que apaga e reescreve lembranças durante a luta.
O Guardião das Correntes: um gigante que tenta restaurar uma ordem que já não existe.

Ao derrotá-los, você não ganha simplesmente uma habilidade. Você escolhe como absorver aquele Eco.

Exemplo após derrotar o Arauto da Guerra:

Dominar o Eco: ganha um golpe pesado, aumenta Ordem.
Purificar o Eco: desbloqueia uma memória secreta, aumenta Memória.
Despedaçar o Eco: transforma o poder em mobilidade e velocidade, aumenta Liberdade.

Essa escolha muda não só seus atributos, mas também sua aparência, diálogos, caminhos acessíveis, NPCs que confiam em você e o desfecho da demo.

O que faria alguém adicionar esse jogo à lista de desejos na Steam

Se eu tivesse que resumir a proposta em uma frase de marketing, seria esta:

"Um metroidvania sombrio onde cada chefe derrotado redefine quem você se tornará: o novo deus da Ordem, da Memória, da Liberdade... ou algo que jamais existiu."

Essa é uma identidade forte. Blasphemous tem a penitência. Hollow Knight tem a infecção. O seu pode ter os Ecos. Se todas as mecânicas, arte, narrativa e progressão girarem em torno desse conceito, Echoes of Divinity deixa de ser "um jogo inspirado em Blasphemous" e passa a ter uma assinatura próprias.
