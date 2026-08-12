      # Auditoria integral da vertical slice — 29/07/2026

## Saneamento arquitetural — controlador órfão

Uma inspeção posterior encontrou dois controladores concorrentes pelo nome:
`vertical_slice.gd` e `chamber_awaken.gd`. Somente o segundo estava ligado à
cena `vertical_slice.tscn`. O primeiro conservava a arquitetura antiga, na qual
Câmara, altar, Arauto e saída para os Jardins ocupavam uma única cena, e
referenciava nós removidos como `World/LastHerald`, `World/BossTrigger` e
`CanvasLayer/BossHUD`.

A busca integral confirmou que nenhuma cena ou script dependia do controlador
antigo. Como a exportação usa `all_resources`, porém, o arquivo ainda era
compilado e distribuído, criando ambiguidade de manutenção e peso inútil.

**Decisão executada:** remover `vertical_slice.gd` e seu UID. O fluxo inicial
tem `chamber_awaken.gd` como única fonte canônica. O
`vertical_slice_flow_test.gd` agora verifica tanto o script anexado à Câmara
quanto a ausência do controlador obsoleto, impedindo regressão arquitetural.

## Continuação de polimento — sincronização corporal do Vaso

O playtest do Arauto revelou uma falha que o contrato mecânico isolado não
capturava: variantes com durações diferentes reproduziam a mesma folha de
ataque pelo tempo total. No carregado e no ataque aéreo, a hitbox podia entrar
na janela ativa enquanto o sprite ainda exibia antecipação.

O renderer do Vaso agora deriva o quadro diretamente das três fases da
`AttackTimeline`: preparação usa 0–4, contato usa 5–7 e recuperação sustenta o
follow-through sem repetir o arco. Os três passos do combo também receberam
root motion crescente e perfis distintos de inclinação, compressão e alcance
corporal; o golpe carregado avança mais, porém mantém a mesma hitbox declarada.
O corte ritual foi reduzido depois de captura real porque sua escala anterior
encobria máscara, torso e leitura do Arauto.

Evidência:

- `player_runtime_test.gd` verifica que toda janela ativa usa quadro de contato,
  que os perfis corporais diferem e que o compromisso cresce ao longo do combo;
- `combat_contract_test.gd` e `last_herald_contract_test.gd` permanecem verdes;
- `tmp/audit-captures/player_heavy_attack_v1.png` registra o carregado em
  frame ativo, com pose, arco e silhueta simultaneamente legíveis.

### Família aérea própria

O segundo defeito corporal confirmado era o reaproveitamento de caminhada para
subida, queda e aterrissagem. Uma nova folha de oito poses foi gerada a partir
do Vaso v4, curada com remoção de croma e promovida apenas após inspeção da
folha 4×2 e captura em cena. Salto, subida, ápice, queda e pouso agora possuem
silhuetas dedicadas; o ataque aéreo usa queda → execução vertical → compressão,
com o quadro da espada vertical ligado à janela ativa da `AttackTimeline`.

`player_runtime_test.gd` impede regressão para quadros de caminhada e verifica
a coincidência entre pose e hitbox. A captura
`tmp/audit-captures/player_air_suite_v1.png` apresenta as cinco leituras em
escala de runtime.

## Veredito executivo

Echoes of Divinity já possui uma premissa vendável, um protagonista reconhecível,
um primeiro vocabulário de combate e imagens ambientais com personalidade. A
build, porém, ainda apresenta sinais inequívocos de protótipo quando observada
como produto:

- a composição das três cenas públicas não forma um espaço visual contínuo;
- o fluxo não possui front-end, pausa, opções, remapeamento ou recuperação de
  save acessível ao jogador;
- o contrato de combate é aplicado de forma inconsistente;
- salas e inimigos ainda são montados como casos únicos;
- o jogo comunica controles por frases permanentes em vez de ensinar por
  contexto;
- a diferença de resolução, escala e linguagem entre assets é visível;
- não existe uma suíte de testes de gameplay nativa;
- a build pública atual dura muito menos do que a promessa documental do MVP.

Em uma apresentação para publisher ou Steam Next Fest, a identidade despertaria
interesse, mas os primeiros segundos denunciariam uma vertical slice ainda em
montagem. A prioridade não é adicionar áreas. É transformar Câmara → Jardins →
Santuário em um micro-loop curto, coeso e finalizado.

## Evidências usadas

- leitura integral dos scripts e cenas Godot ativos;
- inventário de assets referenciados pelo runtime;
- smoke tests em Godot 4.7.1;
- parse/importação do projeto pelo editor headless;
- capturas determinísticas em 1280×720 das quatro cenas executáveis;
- inspeção dos fundos, sprites, props, HUD e folhas de animação;
- cruzamento com `Todo.md`, Bible Sheet, auditoria anterior e checklist de QA.

Capturas locais da auditoria ficam em `tmp/audit-captures/` e não são assets de
produção.

## Reauditoria de fechamento — 29/07/2026

O diagnóstico acima registra o estado encontrado no início do passe e não deve
ser lido como o estado atual. O mínimo técnico da vertical slice mudou:

- o fluxo público agora possui cinco atos reais: Câmara, Jardins, Arquivo,
  Limiar e Santuário;
- menu, opções, save versionado, checkpoints e epílogo formam um ciclo de
  produto reproduzível;
- Vaso, Hoplita, Sentinela e Arauto usam prefabs e contratos físicos comuns;
- O Último Arauto abandonou o minotauro licenciado e recebeu uma família
  autoral completa para idle, marcha, corte, investida, ruptura, dano e morte;
- Arquivo e Limiar receberam fundos autorais, mecânica de exploração e
  transições verificadas pelo teste `vertical_slice_flow_test.gd`;
- `player_runtime_test.gd`, `combat_contract_test.gd` e
  `last_herald_contract_test.gd` cobrem os contratos objetivos;
- `export_presets.cfg` produz `build/windows/EchoesOfDivinity.exe`, executado
  em modo headless após a exportação.

As capturas aprovadas incluem `archive_v4.png`, `freedom_mid_v4.png` e
`herald_authorial_rupture.png`. O projeto atingiu o **mínimo técnico dos
sprints**, mas isso não equivale a certificar sensação: o checklist de
`QA_COMBAT_CHECKLIST.md` continua exigindo um playtest humano em 640×360 antes
de uma entrega pública, especialmente para tuning do Arauto, pouso e dash.

### Decisões de escopo

- As marcas do slice são Ordem, Memória e Liberdade. Ares, Atlas e Cronos
  permanecem conteúdo pós-slice; produzir seis skins agora diluiria a identidade
  e criaria estados visuais incompletos.
- HUD e diálogo code-native foram aprovados como sistema final desta fatia.
  Resultados recusados por provedor não são requisito de qualidade.
- O saldo Retro Diffusion disponível (US$ 0,008) ficou abaixo do custo da suíte
  aérea (US$ 0,039). O Vaso usa poses distintas da própria família v4 como
  solução mínima coerente; uma sequência inteiramente nova permanece melhoria.
- Steamworks depende de SDK, App ID e credenciais reais. A build Windows é
  reproduzível; a integração de loja não será falsificada para fechar um gate.

## Escala de severidade

- **P0 — bloqueador de apresentação:** quebra a primeira impressão, o fluxo ou a
  confiança no produto.
- **P1 — bloqueador de vertical slice:** impede que um sistema pareça final,
  consistente ou expansível.
- **P2 — polimento importante:** melhora percepção, legibilidade e retenção.
- **P3 — expansão futura:** só entra depois que o micro-loop for aprovado.

## Achados P0

### P0.1 — Composição visual interrompida nas três áreas públicas

**Câmara do Despertar**

- O fundo termina muito acima do chão jogável e revela uma grande faixa preta.
- O `RuinTerrain` forma outra linguagem visual e outra linha de perspectiva.
- O altar de 1254×1254 é reduzido no runtime, mas permanece grande e detalhado
  demais perto do Vaso; compete com a silhueta em vez de guiá-la.
- O fundo contém um piso pintado que não coincide com o piso físico.

**Jardins Mortos**

- A câmera inicial revela uma faixa cinza à direita, fora da composição.
- Fundo, foreground recortado, altar, NPC e tiles têm escalas de detalhe
  incompatíveis.
- O jogador pode nascer visualmente sobreposto ao santuário.
- O piso físico repete células muito contrastadas sob uma pintura ambiental
  muito mais orgânica.

**Santuário Final**

- Um fundo 320×180 é ampliado para a arena e expõe pixels muito maiores do que
  os sprites do Vaso e do Arauto.
- A linguagem é de mockup retrô simples, enquanto Câmara e Jardins usam pinturas
  pixeladas de alta resolução e grande densidade.
- A captura pode iniciar com o chefe já derrotado por causa do save automático,
  eliminando o clímax sem oferecer “Novo Jogo”.

**Decisão:** nenhuma nova área entra antes de as três cenas compartilharem
escala, horizonte, chão, contraste, tamanho de pixel e paleta.

### P0.2 — Não existe front-end de produto

A aplicação entra diretamente na Câmara e carrega o save automaticamente. Não
há:

- tela inicial funcional;
- Continuar / Novo Jogo;
- confirmação antes de apagar progresso;
- pausa;
- opções de áudio;
- tela de controles;
- seleção de resolução/tela cheia;
- remapeamento;
- suporte visível a gamepad;
- saída segura para o menu.

Isso impede testes reproduzíveis, apresentação controlada e uma experiência
mínima de Steam.

### P0.3 — Fluxo e documentação divergem

Somente Câmara, Jardins e Santuário possuem cenas. Arquivo da Memória e Limiar
da Liberdade possuem scripts órfãos que referenciam cenas inexistentes. A
promessa histórica de cinco áreas não corresponde ao build executável.

**Decisão:** o micro-loop de três áreas é o escopo oficial do próximo gate.
Scripts órfãos ficam fora do runtime e não justificam marcar paridade.

### P0.4 — Não há certificação de gameplay

Os smoke tests apenas carregam cenas. O checklist manual permanece vazio e não
há testes Godot para:

- transições de estado do Vaso;
- uma ocorrência de dano por golpe;
- custo/recarga dos Ecos;
- save e migração;
- checkpoint e respawn;
- morte e limpeza de colisores;
- abertura/bloqueio de portões;
- transição de fase do chefe.

Sem isso, uma refatoração grande não é segura.

## Achados P1 — arquitetura e escalabilidade

### P1.1 — `player.gd` é um monólito de produto

O arquivo concentra:

- leitura de comando;
- movimento e gravidade;
- máquina de estados;
- combo;
- hitboxes;
- Ecos;
- vida, dano e respawn;
- seleção de animação;
- criação procedural de marcas;
- afterimage, poeira e VFX.

A máquina de estados é uma boa fundação, mas as responsabilidades precisam ser
separadas em componentes com sinais e recursos de configuração. Valores de
movimento e golpes não devem permanecer como tabelas rígidas dentro do ator.

### P1.2 — O contrato de combate não é uniforme

- Sentinela e Arauto usam `CombatHitbox`.
- O Vaso usa `CombatHitbox`.
- O Hoplita ainda causa dano por distância e diferença vertical no instante
  programado, sem contato físico.
- `CombatActor` atende inimigos, mas o Vaso implementa vida, invulnerabilidade e
  morte novamente.
- inimigos usam strings livres para estados, enquanto o Vaso usa enum.

**Decisão:** todo ataque corpo a corpo deve usar timeline + hitbox física; todos
os atores devem compartilhar um contrato de dano, invulnerabilidade, stagger e
morte, preservando especializações visuais.

### P1.3 — Inimigos não são cenas reutilizáveis

Hoplita, Sentinela e Arauto são remontados diretamente dentro de cenas de área e
do `combat_lab`. Isso duplica colliders, escalas, barras e offsets. Ajustar um
encontro não garante que a sala de QA represente o inimigo público.

**Decisão:** cada ator vira uma `PackedScene` autoral; salas só instanciam e
configuram encontros.

### P1.4 — HUD consulta propriedades por string a cada frame

`GameHUD` usa `player.get("health")`, `player.get("energy")` etc. em `_process`.
Isso:

- não é type-safe;
- atualiza texto e barras mesmo sem mudança;
- esconde incompatibilidades até runtime;
- dificulta ligar outros atores ou modos de jogo.

**Decisão:** HUD reage a sinais de um contrato explícito de apresentação.

### P1.5 — Input centralizado, mas incompleto

O `InputManager` evita leitura direta de teclas fora da camada de entrada, o que
é positivo. Porém:

- registra somente teclado;
- adiciona eventos em runtime sem verificar duplicatas;
- não oferece prompts por dispositivo;
- não possui buffer por ação fora do salto;
- não sustenta remapeamento persistente;
- escolhas de Eco dependem de teclas numéricas.

### P1.6 — Salas concentram apresentação e regra

Scripts de sala controlam diálogo, áudio, partículas, câmera, checkpoint,
encontro e transição. Há duplicação de respawn, conexão de sinais e prompts.

**Decisão:** extrair serviços/componentes apenas quando o primeiro caso
reutilizável estiver claro: `AreaFlow`, `Checkpoint`, `InteractionPrompt`,
`EncounterDirector` e `AudioDirector` são candidatos, não obrigações abstratas.

### P1.7 — Assets e arquivos de produção não estão suficientemente isolados

O repositório contém uma biblioteca muito grande de referências e artefatos
junto ao produto. Mesmo que Godot importe apenas parte dela, isso:

- aumenta ruído e risco de licença;
- dificulta revisão;
- torna status Git quase ilegível;
- permite promover material sem provenance por engano.

`assets/` deve conter apenas runtime aprovado. `artifacts/`, `references/` e
packs-fonte precisam de políticas explícitas e exclusão de export.

## Achados P1 — gameplay, combate e game feel

### Movimento

Pontos fortes:

- coyote time e jump buffer existem;
- gravidade de subida/queda é diferenciada;
- dash, landing e estados de dano existem;
- a câmera tem look-ahead e impacto determinístico.

Riscos:

- aceleração/desaceleração, controle aéreo e atrito compartilham lógica rígida;
- não há wall interaction nem justificativa explícita para sua ausência;
- pulo usa deformação de idle em vez de animação própria;
- dash usa outra família de sprites;
- não há teste automatizado ou curva registrada de arco/tempo/distância;
- a câmera não possui dead zone, enquadramento vertical contextual ou limites
  dirigidos por sala reutilizáveis.

### Combate do Vaso

Pontos fortes:

- startup, active e recovery estão modelados;
- hitboxes físicas limitam um acerto por alvo;
- três Ecos têm papéis distintos;
- hit-stop/câmera/VFX podem responder por sinais.

Riscos:

- todos os três golpes usam a mesma sequência visual de nove frames;
- combo é variação de timing/dano, não três ações claramente diferentes;
- não há cancel matrix documentada;
- feedback depende de scripts de sala, então o mesmo golpe pode parecer
  diferente em outra cena;
- energia regenera de modo pouco comunicado;
- não há guarda, parry ou esquiva invulnerável explicitamente definida;
- ausência de treino seguro antes da Sentinela reduz a curva de aprendizado.

### Inimigos e chefe

- Hoplita quebra o contrato físico e sua barra cinza parece debug.
- Sentinela possui telegraph, mas poucos estados e nenhuma animação própria de
  stagger/morte no sheet usado.
- Arauto só possui idle, caminhada e um ataque visual; cleave e charge
  compartilham a mesma animação.
- A fase dois muda lógica, mas não entrega uma nova silhueta/pose persistente.
- IA é inteiramente baseada em distância horizontal; não reage a bordas,
  obstáculos, lados da arena ou comportamento recente do jogador.
- Não há cooldown explícito entre ataques, podendo gerar ritmo mecânico.

## Achados P1 — level design e ritmo

### Câmara

A função tutorial é legível, mas majoritariamente textual. A escolha de Eco
acontece antes de o jogador entender combate suficiente para avaliar Ordem,
Memória e Liberdade. A decisão parece menu, não consequência do mundo.

### Jardins

O loop contém NPC, memória, checkpoint, Sentinela e portão, o que é uma boa
estrutura. Contudo, todos os elementos estão muito próximos num corredor
horizontal e competem simultaneamente. Falta alternância clara entre:

1. observação;
2. travessia;
3. descoberta;
4. preparação;
5. confronto;
6. descompressão.

### Santuário

A introdução do chefe e a ruptura de fase são boas intenções. O encontro carece
de arena funcionalmente desenhada: piso plano, sem zonas de risco, elementos de
composição, mudança espacial ou uso dos Ecos para decisão.

## Achados P1 — UX, HUD e comunicação

- O HUD ocupa uma caixa retangular grande e usa fonte padrão.
- Barras e números são legíveis, mas parecem ferramenta de debug estilizada.
- O prompt inferior permanece como faixa longa e compete com a cena.
- Algumas salas ainda contêm nós `HUD` locais além do `GameHUD` reutilizável,
  mesmo quando não são necessários.
- Textos usam nomes de teclas fixos e não acompanham dispositivo/remapeamento.
- O altar oferece três decisões irreversíveis sem confirmação, comparação
  visual clara ou possibilidade de testar.
- Não há feedback de autosave.
- Não há indicação de objetivo persistente além de frases contextuais.
- Não há linguagem comum para interação, bloqueio, recompensa e perigo.

## Achados P1 — arte, animação, VFX e iluminação

- Câmara/Jardins usam fundos grandes de 1774–1855 px, enquanto o Santuário usa
  320×180. A densidade de pixel é incompatível.
- O Vaso usa `ritual_v4` para idle/walk/attack e a família anterior para
  dash/hurt.
- O pulo não possui frames.
- VFX de 256×256 têm densidade e escala maiores que o ator de 128×128.
- Props de mais de 1000 px são reduzidos ao lado de sprites pequenos, criando
  bordas e detalhes que não pertencem à mesma grade.
- Não existe iluminação 2D dirigida; a luz está “pintada” no fundo e não reage
  ao Vaso, Ecos ou chefe.
- Partículas são polígonos/tweens criados por sala, sem orçamento, pooling ou
  direção compartilhada.

## Achados P1 — áudio

Pontos positivos:

- ambiente, boss theme, swing, impacto e dano existem;
- a introdução do chefe tenta usar silêncio e transição.

Lacunas:

- não há mixer/buses documentados para Master, Música, SFX e Ambiência;
- não há sliders nem persistência;
- passos, salto, pouso, dash, telegraphs e UI são incompletos;
- impacto usa frequentemente o mesmo som para eventos diferentes;
- não há ducking nem prioridade de vozes;
- o feedback sonoro é conectado por sala, não pelo sistema que produz o evento.

## Achados P2 — performance e robustez

- Fundos grandes usam compressão lossless e sem mipmaps; adequado para pixel art
  em escala estável, mas caro se continuarem como imagens de mais de 2 MB.
- Partículas por `Polygon2D` + tween são aceitáveis no micro-loop, mas não
  escalam para muitas salas.
- Preloads individuais de dezenas de frames aumentam manutenção e tempo de
  parse; `SpriteFrames`/recursos de animação são preferíveis.
- A Câmara mantém `ambient-temple.ogg` vivo no encerramento forçado de smoke
  test, gerando aviso de objetos vazados. O jogo normal não foi observado
  vazando em transição, mas o encerramento limpo deve ser testado.
- `--write-movie` com renderer dummy/headless causa crash nativo no Godot
  4.7.1; capturas devem usar renderer normal.
- Não há medição de frame time, memória, draw calls ou tempo de carregamento.

## Identidade que deve ser preservada

- O Vaso mascarado com capa vinho e espadão.
- Ecos como escolhas que alteram verbo, mundo e leitura moral.
- Divindades percebidas por ruínas colossais e conceitos quebrados.
- Mármore, bronze, raízes, névoa e luz fria/âmbar.
- Silêncio e espaço negativo antes de confronto.
- Chefes como ideias aprisionadas, não simples guardas de portão.

## Quality gates

### Gate A — fundação verificável

- testes Godot para combate, save, checkpoint e transição;
- inimigos como cenas reutilizáveis;
- todo dano corpo a corpo por hitbox física;
- HUD orientado a sinais;
- menu mínimo para Novo Jogo/Continuar/Opções/Sair;
- input de teclado e gamepad com prompts correspondentes.

### Gate B — primeira tela comprável

- Câmara sem vazio, piso duplicado ou escalas conflitantes;
- Vaso com uma família visual completa;
- HUD final ou quase final;
- tutorial contextual sem faixa permanente de comandos;
- áudio de movimento, UI e interação;
- escolha de Eco apresentada como ritual memorável.

### Gate C — micro-loop

- Câmara → Jardins → Santuário completo em 15–25 minutos;
- checkpoint e morte reproduzíveis;
- uma recompensa de exploração mecânica ou narrativa forte;
- Sentinela ensina leitura usada pelo Arauto;
- boss com duas ações visualmente distintas e fase dois memorável;
- zero placeholder visível e zero faixa fora do cenário.

### Gate D — apresentação

- 60 FPS no hardware-alvo;
- zero crash, softlock e erro no Output;
- save recuperável e opção de reinício;
- áudio balanceado;
- captura de gameplay sem intervenção do editor;
- checklist manual integral aprovado em teclado e gamepad.

## Roadmap priorizado

### Pacote 1 — composição e fluxo de apresentação

1. Corrigir enquadramento, chão e cobertura das três cenas.
2. Remover HUDs locais redundantes e reduzir instruções permanentes.
3. Criar front-end mínimo e fluxo reproduzível de Novo Jogo/Continuar.
4. Definir uma política única de escala e densidade de pixel.

### Pacote 2 — combate confiável

1. Transformar inimigos em cenas reutilizáveis.
2. Migrar Hoplita para timeline/hitbox.
3. Unificar contrato de dano e sinais.
4. Criar testes nativos.
5. Documentar cancelamentos, invulnerabilidade e hit-stop.

### Pacote 3 — Vaso final

1. Separar motor, combate, apresentação e Ecos.
2. Produzir pulo, aterrissagem, dash, dano e morte na mesma família.
3. Dar identidade real aos três golpes.
4. Integrar SFX/VFX no ator, não nas salas.

### Pacote 4 — encontro vertical slice

1. Reesculpir o ritmo dos Jardins.
2. Dar função espacial à arena.
3. Criar duas ações visualmente distintas do Arauto.
4. Fazer a escolha de Eco alterar pelo menos uma solução de exploração ou
   resposta do encontro.

### Pacote 5 — acabamento de Steam

1. Opções, acessibilidade e gamepad.
2. Mixer e áudio final.
3. performance e export reproduzível.
4. capturas, trailer e página somente após aprovação do Gate D.

## Primeira decisão de produção

O primeiro pacote implementado após esta auditoria será **composição e fluxo de
apresentação**, começando pela Câmara do Despertar. Ela é o primeiro contato com
o jogo e atualmente concentra o maior contraste entre arte promissora e montagem
provisória. Nenhuma geração de asset será feita antes de testar se recorte,
enquadramento, escala, contraste e reaproveitamento dos assets aprovados resolvem
o problema.

## Execução iniciada

### Câmara do Despertar — primeiro passe aprovado por captura

- removido o piso de atlas que duplicava o chão pintado;
- fundo reenquadrado para que arquitetura, rota luminosa e chão formem um único
  espaço contínuo;
- cobertura horizontal ampliada para impedir que checkpoints/câmera revelem a
  cor de limpeza fora da arte;
- altar reduzido e reancorado para funcionar como ponto de interesse sem
  competir com o Vaso;
- nós de HUD legado, já ocultos, removidos da cena;
- geometria física preservada sob uma camada visual discreta;
- captura pós-mudança validada em 1280×720.

Este passe resolve o bloqueio compositivo mais evidente, mas não aprova sozinho
o Gate B: HUD, prompts, ritual de escolha, animações e áudio ainda precisam dos
pacotes seguintes.

### Jardins Mortos — primeiro passe aprovado por captura

- cobertura visual ampliada para eliminar a faixa de limpeza à direita;
- piso de atlas concorrente removido e chão físico alinhado ao fundo pintado;
- relicário reduzido à mesma hierarquia visual da Câmara;
- checkpoint deslocado para uma área livre, com normalização defensiva de saves
  antigos que faziam o Vaso nascer dentro do prop;
- HUD legado oculto removido;
- captura pós-mudança validada em 1280×720.

### Santuário Final — nova arena aprovada por captura

- o fundo 320×180 ampliado 4× foi retirado do runtime;
- uma arena autoral 1672×941 foi gerada com a ferramenta integrada de OpenAI,
  usando as capturas aprovadas de Câmara/Jardins como referências;
- o PNG entrou primeiro em `artifacts/`, foi inspecionado e depois promovido
  como `assets/backgrounds/sanctuary-last-herald-arena-v2.png`;
- piso pintado, collider e faixa de combate foram alinhados;
- a captura real confirmou densidade de pixel, contraste e legibilidade do
  Vaso em 1280×720.

### Contratos de combate — primeira consolidação

- Hoplita, Sentinela e Arauto agora são cenas reutilizáveis em
  `godot/scenes/actors/`;
- Câmara de QA, Jardins e Santuário instanciam os mesmos atores, eliminando
  divergência de collider, pivô, escala e hitbox entre teste e campanha;
- o ataque do Hoplita deixou de resolver dano por distância e usa
  `CombatHitbox` durante a janela ativa da lança;
- foi criado `godot/tests/combat_contract_test.gd`, executável em headless, para
  certificar timeline, vida/invulnerabilidade/morte e um acerto por alvo em
  hitbox física;
- atores isolados e três cenas consumidoras passaram em smoke tests com Output
  limpo; a Câmara de QA preservou pivôs e escala na captura pós-refatoração.

### Revisão do Arauto após playtest insatisfatório

- o diagnóstico confirmou que o pacote licenciado contém somente `idle`,
  `walk` e `atk_1`; cleave e charge anteriores eram o mesmo gesto com números
  diferentes;
- o ator foi refeito como máquina de estados explícita, com neutral,
  aproximação, três ataques, stagger, transição de fase e derrota;
- o corte preserva a animação de lâmina; a investida usa caminhada acelerada,
  inclinação corporal e faixa direcional; a ruptura comprime a silhueta e
  anuncia no piso uma onda larga que deve ser saltada;
- startup, janela ativa e recovery agora pertencem a cada verbo, criando
  respostas e oportunidades de punição distintas;
- a fase dois muda a sequência com ruptura de chão em vez de apenas acelerar;
- reação a dano, acúmulo de stagger, queda e desaparecimento substituem o flash
  e fade genéricos;
- `godot/tests/last_herald_contract_test.gd` certifica os três telegraphs,
  ativação física, compromisso da investida e alcance coerente da ruptura;
- captura 1280×720 confirmou silhueta, faixa de perigo e leitura do HUD na arena.

Limite conhecido: os estados adicionais usam direção de arte procedural sobre
os três conjuntos licenciados. Um pacote autoral com frames dedicados de charge,
rupture, hurt, stagger, phase break e death continua sendo P1 de arte; não deve
ser marcado como “animações completas” antes dessa produção.

### Regressão visual dos Jardins — causa e correção

- o playtest posterior à Sentinela revelou que o antigo nó `Backdrop` chegava
  com transformação zerada e saía do campo acompanhado pela câmera;
- o marco foi renomeado para `GardenVista` e colocado dentro de `World`, junto
  dos atores e props;
- uma captura determinística com o Vaso em x=1420 confirmou cobertura integral
  até o portão leste, sem faixa azul/cor de limpeza.

### Front-end — primeira versão de produto

- `main_menu.tscn` tornou-se a cena principal;
- Continuar usa o checkpoint validado do perfil;
- Novo Jogo exige confirmação antes de substituir progresso;
- Opções persistem volume geral e modo de tela em arquivo próprio;
- Sair encerra a aplicação pelo fluxo de UI;
- foco de botões usa ações `ui_*`, compatíveis com navegação padrão de teclado e
  controle;
- menu foi validado por smoke test e captura em 1280×720.

O front-end elimina o P0 de entrar diretamente em um estado arbitrário do save.
Remapeamento completo, buses separados e acessibilidade continuam no Gate D.

## Alpha Polish Directive — passe consolidado

- Vaso: golpe carregado e ataque aéreo próprios, dash com invulnerabilidade,
  indicador rúnico de carga, hitstop global em tempo real, partículas de
  contato e SFX de salto, queda, dash e prontidão.
- Arauto: dano escalonado, sete sequências autorais preservadas, SFX de reação
  e derrota, dicas mostradas apenas na primeira leitura e fase dois com ruptura
  visual persistente ao redor da silhueta.
- Apresentação: menu com emblema, áudio de foco/seleção, pausa completa,
  navegação de controle, sigilos dos Ecos no HUD e tríptico visual no altar.
- Cenários: cobertura da Câmara corrigida até o limite leste; plataformas
  editoriais do Arquivo/Limiar substituídas por arquitetura; recompensa e
  parede falsa passaram a ser relíquias físicas.
- Performance, GTX 1660 Ti/OpenGL Compatibility, janela 1280×720: todas as
  cinco cenas mantiveram o limite de 100 FPS após aquecimento, com 25–38 draw
  calls, 312–428 primitivas e 35,69–44,16 MB de memória estática. Cold load:
  123,84–304,83 ms.
- PixelLab estava sem créditos (0/40 restantes). O saldo Retro Diffusion foi
  reduzido de US$ 0,50 para US$ 0,004, abaixo do menor job disponível; todos os
  resultados foram inspecionados e os inconsistentes permaneceram fora do
  runtime.
