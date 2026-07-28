# Auditoria de produção — Echoes of Divinity

**Data:** 28/07/2026
**Escopo auditado:** runtime Godot 4.7, cenas nativas, scripts, assets ativos,
documentação, testes e estrutura do repositório.
**Veredito:** o projeto possui uma fundação promissora de atmosfera e tema, mas
a build atual ainda é um **protótipo jogável**, não uma vertical slice pronta
para uma publisher, Steam ou Next Fest.

## O que já sustenta a identidade

- A premissa é forte e específica: caminhar pelos Ecos de uma mitologia grega
  morta, em vez de enfrentar deuses em seu auge.
- A bíblia do Vaso acerta ao preservar máscara, capa e espadão como silhueta
  constante; Ecos devem invadir esse corpo, não trocar uma skin inteira.
- O primeiro ciclo nativo já tem gravidade, coyote time, buffer de pulo,
  queda variável, dash, combo, checkpoint, Eco, chefe e transição de área.
- Há uma base de áudio, feedback de impacto, apresentação do chefe e
  persistência local.

Esses pontos não devem ser descartados; devem ser organizados e elevados.

## Achados críticos — bloqueiam qualidade de vertical slice

### A1. Duas arquiteturas coexistem sem fronteira de produto

**Severidade: crítica.** O repositório mantém o protótipo web (`game.js`,
`renderer.js`, `style.css`, testes Node e gateway de arte) ao lado do runtime
Godot, enquanto README e testes ainda tratam partes do fluxo web como atuais.
Isso cria documentação contraditória, testes que não validam o build e risco de
editar a implementação errada.

**Decisão aplicada:** Godot é a única fonte de verdade jogável. O código web
foi movido para `legacy/web-prototype/`, com README que explica seu estado
histórico. Testes do produto passam a usar smoke tests Godot e checklist
manual; Node permanece somente no pipeline de ferramentas e na referência
legada.

### A2. Player, inimigos e chefe duplicam máquinas de estado

**Severidade: crítica.** `player.gd`, `hoplite.gd`, `marble_sentinel.gd` e
`last_herald.gd` implementam temporizadores, seleção de frames, gravidade,
orientação, dano e estados de forma independente. Resultado: os mesmos bugs de
âncora, morte, inversão e timing reaparecem por entidade.

**Decisão:** criar contratos reutilizáveis:

- `CombatActor` para vida, invulnerabilidade, dano, knockback e morte;
- `AnimationDriver` para sequências, frame events e pivôs medidos;
- `CombatTimeline` data-driven para startup, active frames, recovery, hitstop,
  VFX, som e câmera;
- `Hurtbox`/`Hitbox` reais com `Area2D`, substituindo alcance por distância no
  script de cena;
- `ActorVisualAnchor` para alinhar o pé opaco de cada sprite à física.

### A3. Combate usa distância global, não hitboxes nem eventos de animação

**Severidade: crítica.** Os ataques resolvem dano por distância horizontal no
script da sala. Isso torna arco, altura, bloqueio, inimigos múltiplos e futuros
parries impossíveis de polir com confiança. O frame visual apenas acompanha um
tempo numérico.

**Decisão:** cada ataque terá uma linha de tempo declarada. Só na janela ativa
uma hitbox é habilitada; ela emite acerto uma única vez por alvo. No acerto,
uma única função aplica hitstop, recoil, flash, som, partículas e screenshake.

### A4. Arte ativa não é uma linguagem coesa

**Severidade: crítica.** Há sprite do Vaso v4 em idle/walk, ataque de uma fonte
anterior, boss de pack externo e Sentinela em folha de golem; fundos e props
foram promovidos em escalas diferentes. Mesmo quando cada asset é bom, o
conjunto denuncia protótipo. A cena dos Jardins também usa geometria simples
como chão e uma única camada de fundo ampliada.

**Decisão:** congelar promoções aleatórias. Cada asset ativo passa por uma ficha
de integração: escala em pixels, pivô de pés, paleta, função de jogo, origem,
estado de animação e teste numa captura 640×360. O primeiro passe artístico
deve escolher **uma** fonte de protagonista e produzir idle, walk, jump,
landing, dash, hit e ataque no mesmo pipeline antes de adicionar conteúdo.

### A5. As salas não cumprem a promessa de exploração

**Severidade: crítica.** Existem duas cenas lineares quase planas; a primeira
mistura tutorial, altar, Hoplita e boss sem cadência espacial. Jardins Mortos
é um corredor com retorno e uma Sentinela. Não há loop, segredo, atalho,
recompensa opcional ou leitura espacial que justifique o gênero.

**Decisão:** a slice será redesenhada como cinco salas pequenas, conectadas por
uma macroestrutura de progressão. Cada sala deve ter: propósito, ameaça,
marco visual, recompensa e pelo menos uma escolha de movimento/combate. Antes
de uma terceira área, entregar o primeiro loop/atalho, um segredo e uma
recompensa diegética em Câmara + Jardins.

## Achados altos — prejudicam a primeira impressão

### B1. UX/HUD é funcional, mas parece debug

Labels de texto cru (`ESSÊNCIA`, `VIGOR`, instruções extensas) e barras nativas
expõem o estado técnico. Mensagens importantes disputam a mesma área. O HUD
deve passar a uma cena reutilizável: barras discretas, ícone de Eco, prompt
contextual único e mensagens de descoberta separadas do tutorial.

### B2. A câmera é apenas uma câmera de seguimento com ruído aleatório

O screenshake atual troca offsets aleatórios; não há composição por sala,
look-ahead, zonas de câmera, enquadramento de chefe ou prioridade de foco.
Criar `CameraDirector` com impulsos determinísticos, limites de sala, look-ahead
horizontal e modo de apresentação de chefe.

### B3. Animação e física ainda não conversam

Jump, landing e dash reutilizam idle/walk; ataque troca de fonte visual e não
tem frame events reais. A sensação de deslize é inevitável. A prioridade é
protagonista completo e coerente, não mais habilidades.

### B4. IA não tem espaço de decisão

Hoplita, Sentinela e Arauto reduzem comportamento a aproximar/atacar. Não há
patrulha de arena, distância de preferência, cancelamento, stagger consistente,
linha de visão, investida, cooldown visível nem pós-ataque posicional.
Implementar primeiro um inimigo de referência e só então portar o contrato aos
demais.

### B5. Narrativa ambiental e progressão ainda são texto de design

Há bons documentos, mas quase nenhum elemento jogável traduz “deuses mortos”.
O altar explica, porém a sala não conta. A primeira área deve comunicar:
estátua decapitada, inscrição parcial, altar preso por correntes, luz que aponta
para o objetivo e uma memória opcional curta. Sem parágrafos expositivos.

## Achados médios — qualidade e manutenção

- O save não possui versão, migração, reset controlado ou estado de colecionáveis.
- Não há Input Map explícito; controles misturam `ui_*` e leitura direta de
  teclas. Isso dificulta remapeamento e suporte a controle.
- Áudio é disparado por cena e não há buses, mixagem, prioridade nem cooldown
  contra spam de sons.
- Partículas são criadas livremente com nodes/tweens; falta pool e orçamento.
- Os testes automatizados passam, mas são do protótipo Node; não cobrem Godot,
  save, estados de combate, dano, morte ou transição de cenas.
- Há remoção local pendente de `assets/sprites/echo-wanderer.png` e uma grande
  biblioteca de referência não rastreada. Não será incluída ou removida sem
  decisão explícita do titular.

## Ordem de reconstrução aprovada

### Fundação 0 — Fonte de verdade e QA

1. Separar/rebaixar o runtime web legado sem apagar histórico.
2. Criar estrutura Godot de `actors/`, `combat/`, `ui/`, `world/`, `data/` e
   `tests/`.
3. Declarar Input Map e suporte de teclado/controle.
4. Criar smoke tests Godot e checklist manual reproduzível.

**Critério de aceite:** uma pessoa abre `project.godot`, usa um único comando
de execução e sabe qual build/teste representa o produto.

### Fundação 1 — Vaso: controle e combate que vendem a demo

1. Uma máquina de estados formal: idle, run, jump_start, rise, fall, land,
   dash, attack_1/2/3, hurt, death e locked.
2. Timeline com startup/ativo/recovery e buffer de combo.
3. Hitboxes, hurtboxes, hitstop compartilhado, knockback e feedback de acerto.
4. Uma única família de assets do Vaso, com pivôs validados.

**Critério de aceite:** cinco minutos de movimento e ataque contra bonecos já
parecem prazer de jogo, não teste de sistemas.

### Fundação 2 — Encontro de referência e câmara de teste

1. Uma arena de teste invisível ao jogador final com Hoplita e Sentinela.
2. IA data-driven: awareness, approach, telegraph, active, recovery, stagger,
   death e retorno.
3. HUD de depuração fora do build final; telegraphs legíveis no mundo.

**Critério de aceite:** todo inimigo é legível sem texto e nunca flutua,
inverte, congela ou acerta fora da arma/ataque.

### Fundação 3 — Câmara do Despertar como abertura publicável

1. Recompôr uma sala vertical com três planos, luz-guia, ruína colossal,
   narrativa ambiental e altar.
2. Recriar o HUD e os prompts em uma cena UI reutilizável.
3. Introduzir Eco por uma ação breve e visual, não por painel explicativo.

### Fundação 4 — Jardins Mortos como primeiro micro-loop

1. Caminho principal, caminho opcional, segredo, checkpoint, retorno/atalho e
   recompensa de Eco/relíquia.
2. Uma Sentinela como encontro de guarda, não obstáculo no meio de um corredor.
3. Parallax, prop layers, luz, névoa, motas e áudio posicional dentro de um
orçamento de performance.

### Fundação 5 — Arauto como clímax de 25–40 minutos

1. Arena monumental, entrada dirigida por câmera, música, silêncio e leitura
   de escala.
2. Fase 1 e 2 com movesets diferentes, não apenas velocidade maior.
3. Drop, marca divina e encerramento que prometem o jogo maior.

## Política de arte e IA

- **IA (PixelLab/Retro):** conceitos únicos, sprites de chefe, VFX e props
  narrativos, sempre com referência do próprio projeto e ficha de aprovação.
- **itch.io licenciado:** tiles, bases de animação, áudio e utilitários quando
  forem coerentes e sua licença puder ser citada.
- **Manual:** gameplay, câmera, iluminação de composição, colisão, UI, level
  design, timing e integração. IA não decide física nem promove assets sozinha.

## Estado da validação desta auditoria

- `node --test legacy/web-prototype/test/rules.test.js`: **11/11 aprovados**,
  porém legado web.
- `player.gd --check-only`: **aprovado**.
- Smoke test headless de `vertical_slice.tscn` e `gardens_dead.tscn`: **abre
  sem erro fatal**.
- Aviso de recursos em uso no encerramento headless: investigar ao introduzir
  a suíte Godot; não é aceito como sinal verde de qualidade final.

## Atualização de reconstrução — Jardins Mortos (28/07)

O diagnóstico A5 começou a ser tratado sem ampliar o escopo de conteúdo. A sala
deixou de ser apenas uma travessia plana: o caminho principal contém o santuário
de checkpoint, a Sentinela que guarda a saída e o portão para o Santuário;
uma plataforma de raízes acima do trajeto principal exige uso deliberado do
pulo e abriga a memória persistente **Raiz no Mármore**. O nível também recebeu
dois planos de fundo, piso modular e ruínas/raízes de primeiro plano.

Isso ainda não encerra A5: a próxima revisão manual deve medir alcance de pulo,
ancoragem das plataformas, contraste da rota alta e retorno após morrer. Se
qualquer elemento não tiver leitura clara em 640×360, ele será corrigido ou
retirado antes de uma nova área entrar.

## Correção de apresentação — Câmara e HUD (28/07)

Uma captura do runtime expôs falhas que o smoke test não enxerga: o kit de
plataforma trazia fundo opaco, a composição manual de estátua/correntes parecia
placeholder e um inimigo deslocado contaminava a abertura. Todos foram
removidos da cena pública; a Câmara volta a usar o fundo de ruína aprovado,
altar, Vaso e poucas massas de navegação. O HUD passou de barras cinzas nativas
para painéis e preenchimentos próprios, menores e menos invasivos.

**Quality gate adicionado:** nenhum asset visual entra no runtime somente porque
o PNG é legível isoladamente. Ele deve ser avaliado na cena, em 640×360, contra
três bloqueios: alpha/fundo correto, escala/pivô coerentes e função compositiva
clara. Falhar em um deles implica rejeição ou retorno a `artifacts/`.

O primeiro ativo aprovado sob essa regra é o **Atlas de Ruínas da Câmara** do
PixelLab: 16 tiles laterais transparentes de 32px. Ele é montado por
`RuinTerrain`, célula a célula, nas faixas físicas já definidas pelas salas;
assim o mesmo PNG não é escalado como uma miniatura de cenário nem decide
colisão por conta própria.

## Regra de saída para a demo

Nenhuma nova sala, inimigo ou habilidade entra apenas porque funciona. Para ser
promovida, cada entrega precisa provar: propósito de jogo, legibilidade em
640×360, feedback visual/sonoro, ausência de placeholder, teste manual e
documentação de origem/decisão.
