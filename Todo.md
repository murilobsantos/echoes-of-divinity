ECHOES OF DIVINITY
Vertical Slice (MVP 1.0)

## Execução atual — Sprint 1: Núcleo de combate e presença

**Status: em andamento (26/07/2026)**

**Direção vigente:** [Bíblia da Vertical Slice](docs/VERTICAL_SLICE_BIBLE.md).
Ecos Divinos são o gancho central: cada afinidade precisa alterar visual,
combate, navegação ou reação do mundo — não apenas números.

## Sprint 2 — Protagonista ritualístico (prioridade visual)

- [x] Criar no PixelLab um protagonista lateral próprio: guerreiro ritualístico,
  espada pesada, silhueta legível e paleta azul-ciano/roxo.
- [x] Revisar a identidade visual antes de qualquer promoção para `assets/`.
- [~] Gerar e integrar idle respirando, caminhada pesada, ataque horizontal
  ritualístico, dash e dano. Idle, caminhada, ataque, dash e dano agora usam
  uma família lateral coerente; pulo ainda usa deformação física até receber
  frames próprios aprovados.
- [~] Remover a dependência visual da folha top-down legada sem quebrar hitbox,
  HUD, combate, escolhas ou o ciclo de salas. O renderer já usa frames laterais
  individuais; falta promover o pulo e executar a validação manual completa.
- [~] Gerar e revisar a Sentinela Fragmentada no PixelLab para substituir o
  inimigo-base estático após a conclusão da fundação do protagonista.
- [ ] Testar manualmente idle, caminhada, ataque, pulo, dash e altar no navegador.

## Sprint 3 — Curadoria de assets e presença sonora

- [x] Auditar os assets recebidos e registrar origem, compatibilidade e licença.
- [x] Integrar somente o áudio de uso comercial verificável: ambiente, confronto e impacto.
- [x] Promover o minotauro licenciado como O Último Arauto: animações completas, IA pesada e barra de chefe.
- [~] Polir o confronto do Arauto: barra própria sem texto gravado, distância de combate estável e primeira camada visual de afinidade no protagonista.
- [x] Corrigir ancoragem visual: pés do Viajante e base do Arauto agora usam os offsets transparentes medidos nos PNGs; barra do chefe não sobrepõe o HUD.
- [~] Variante visual real — Eco da Ordem: idle e caminhada aprovados/promovidos; ataque, pulo e dash ainda usam a forma ritualística base até terem variantes equivalentes.
- [ ] Revisar os resultados PixelLab pendentes e substituir os placeholders de inimigo.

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
- [~] Teste manual de combate ponta a ponta e ajuste de alcance, dano e tempos antes de ampliar conteúdo. O ciclo de derrota, reinício e barra de vida da Sentinela já está disponível para essa validação.
- [ ] Promover, após inspeção, as molduras de barra de vida e diálogo que o provedor recusou nesta tentativa; os fallbacks já mantêm o jogo utilizável.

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
- [ ] Produzir sobreposições de máscara/armadura com assets dedicados e referência do Viajante; os rascunhos CSS foram removidos por não passarem na revisão visual.
- [x] Recriar os VFX de combate: corte ritual, Ruptura de Atena, Revelação de Hades e Dash de Hermes usam assets isolados, em vez de gradientes ou armas duplicadas.
- [ ] Produzir, uma por vez, as marcas de Atena, Hermes, Ares, Hades, Atlas e Cronos com referências do Viajante e revisão de animação.
- [ ] Recolorir ou gerar um primeiro conjunto de impactos compatível com cada afinidade; VFX quentes do pack serão referência do Arauto, não efeito genérico do jogador.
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
- [ ] Validar a Sentinela de Mármore manualmente antes de promover o Golem Ort reinterpretado como segundo inimigo pesado; nenhum pack entra em massa no runtime.
- [~] Completar a paridade das salas da vertical slice no Godot. Câmara,
  Jardins, altar, persistência, combate, áudio inicial e Santuário já são
  nativos; Arquivo da Memória e Limiar da Liberdade ainda não entram até a
  validação manual do micro-loop e do encontro de referência.
- [ ] Configurar export Windows/Steamworks somente após a paridade de gameplay e uma build desktop reproduzível.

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
- [ ] Criar contratos nativos reutilizáveis para ator, combate, animação,
  hitbox/hurtbox, pivô visual e câmera.
- [x] Substituir o tremor aleatório duplicado por `CameraDirector`, com
  look-ahead e impacto determinístico reutilizáveis; preservar a landing por
  uma janela real em vez de apagá-la no mesmo tick.
- [~] Reconstruir o Vaso com estados completos e uma única família visual: a
  máquina nativa agora diferencia idle, caminhada, preparação/subida/queda do
  pulo, aterrissagem, dash, ataque, dano, morte e bloqueio. Falta a validação
  manual de movimentação, ataque, hitstop e aterrissagem na Câmara de QA.
- [ ] Portar o primeiro inimigo ao novo contrato e validar IA, telegraph,
  stagger, morte e ancoragem antes de reintroduzir Sentinela e Arauto.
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
  das áreas da vertical slice.
- [x] Versionar e migrar o perfil salvo: checkpoints, Eco e derrotas passam por
  validação defensiva; um save antigo/inválido não aponta a build para cena ou
  posição inexistentes.
- [x] Registrar checklist manual reproduzível para a Câmara de QA: presença,
  janelas de dano, Ecos, IA, câmera, HUD, áudio e limpeza de morte têm critério
  de aceite antes de qualquer promoção de sala ou asset.
- [~] Transformar Câmara do Despertar em abertura dirigida, com HUD reutilizável
  e narrativa ambiental. O fluxo público agora termina na escolha de Eco e na
  transição aos Jardins; o corredor/chefe legado foi removido do enquadramento.
  A primeira composição de três planos, luz-guia, correntes e estátua sem rosto
  foi implementada manualmente. O primeiro fundo lateral aprovado pelo Retro
  Diffusion já substitui a camada genérica. O kit modular foi retirado da cena
  pública após revelar fundo opaco e escala incompatível; o salto inicial e a
  altura opcional agora usam geometria de ruína sem assets com caixa preta.
  Falta validar escala/colisão em jogo.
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
- [~] Reconstruir Jardins Mortos como micro-loop explorável antes de adicionar
  a próxima área ou habilidade. A rota principal agora tem santuário de
  checkpoint, Sentinela de passagem e portão do Santuário; raízes no próprio
  trajeto escondem a memória persistente **Raiz no Mármore**, sem um platô
  artificial. Falta a validação manual da leitura visual em 640×360 e do
  retorno após morte.
- [x] Corrigir composição horizontal dos Jardins Mortos: o plano de fundo agora
  cobre os 1600px da sala sem a câmera revelar vazio à direita.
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

Gameplay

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
