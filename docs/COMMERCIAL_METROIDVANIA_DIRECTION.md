# Direção de produto — do vertical slice ao metroidvania comercial

**Projeto:** Echoes of Divinity
**Direção aprovada:** 31/07/2026
**Objetivo:** transformar a sequência demonstrativa atual em um microcosmo de
metroidvania 2D que prove combate, exploração, progressão e identidade suficientes
para uma primeira impressão de Steam Next Fest.

Este documento substitui a busca por polimento isolado. Uma alteração só entra
se melhorar a experiência, a qualidade percebida, a identidade dos Ecos ou a
capacidade de expandir o jogo.

## Diagnóstico sem concessões

Echoes of Divinity já possui uma premissa vendável, cenários monumentais, um
protagonista reconhecível e uma base de testes incomum para um protótipo. Ainda
não comprova, porém, a fantasia de um metroidvania comercial. O fluxo público é
predominantemente uma corrente de cinco cenas; os Ecos têm mais força temática
que sistêmica; fragmentos quase não alteram o jogador; três atores não formam um
ecossistema; o áudio e a UX estão abaixo da ambição visual; e a arte denuncia
fontes produzidas em momentos diferentes.

O problema não será resolvido adicionando mais props. A lacuna é de densidade
sistêmica e coesão.

## Princípios extraídos das referências

- **Blasphemous:** início dirigido, abertura posterior, regiões organizadas em
  distritos/zonas/cenas, atalhos que fecham loops e checkpoints próximos o
  bastante para preservar ritmo. Referência de processo:
  <https://www.gamedeveloper.com/design/how-i-blasphemous-i-level-design-iterates-on-classic-metroidvanias>.
- **Blasphemous II:** armas e verbos de travessia também definem builds e
  topologia; o mundo precisa responder à expansão do kit.
- **Nine Sols:** uma promessa central de combate — defletir e converter defesa
  em contra-ataque — organiza inimigos, chefes, feedback e progressão.
- **Ender Lilies:** exploração recompensa novas formas de lutar; habilidades e
  relíquias permitem estilo pessoal sem dissolver a identidade da protagonista.
- **Symphony of the Night:** o retorno ganha valor quando o jogador reconhece
  um espaço antigo com mobilidade, conhecimento ou poder novos.

Nenhum conteúdo, iconografia ou layout será copiado. Os princípios usados são:
clareza de promessa, coerência de mundo, domínio progressivo e recompensa por
curiosidade.

## Fantasia central

> O Vaso carrega vontades divinas incompatíveis. Cada Eco muda a forma como ele
> luta, interpreta ruínas e decide o destino de um mundo construído para deuses
> que já morreram.

O jogador deve sentir essa frase no controle e no mapa, não apenas lê-la.

## Pilares de produto

### 1. Combate como diálogo de vontades

O ataque básico responde no pressionamento. Peso vem de antecipação legível,
contato, compromisso e recuperação — nunca de atraso de input.

- **Ordem:** postura, quebra de guarda e domínio de espaço. Ataques lentos
  recebem tenacidade e convertem preparação correta em stagger.
- **Memória:** marca, recordação e repetição. O último golpe pode deixar um Eco
  que repete parte da ação ou revela a intenção de um inimigo marcado.
  A recordação é uma entrega confirmada: proteção transitória adia o segundo
  dano em vez de apagá-lo, e nenhum feedback é publicado antes da aceitação.
- **Liberdade:** mobilidade e cancelamento. Dash, correção aérea e reposição
  sacrificam dano bruto por agência.

Cada inimigo deve formular uma pergunta; cada Eco oferece resposta diferente.

### 2. Mundo que fecha sobre si mesmo

A slice-alvo contém entre 12 e 18 salas agrupadas em quatro zonas, com pelo
menos dois loops, dois atalhos persistentes, três bloqueios antecipados e uma
revisita obrigatória curta. Portais entre telas continuam válidos, mas precisam
representar adjacência espacial coerente.

Topologia-alvo inicial:

```text
                               Memorial da Raiz
                                      │
Câmara ─ Galeria Funerária ─ Jardins ─ Ágora Quebrada ─ Arquivo
  │            │                │            │              │
  └── atalho ──┘                └─ Ossuário ─┘       parede de Memória
                                               │              │
                                          Limiar ─── Cripta do Vento
                                               │
                                           Santuário
```

### 3. Progressão que muda decisões

Fragmentos deixam de ser contador sem função. O altar oferece escolhas
irreversíveis dentro da run da demo:

- ampliar Essência;
- ampliar Vigor;
- aprimorar o verbo do Eco equipado.

Uma relíquia ativa e duas passivas são suficientes para provar build. Toda
recompensa deve gerar poder, informação, atalho, narrativa, paisagem ou música.

### 4. Ecossistema, não catálogo

Elenco mínimo da slice:

1. Hoplita — alcance e compromisso frontal;
2. Sentinela — controle de espaço e quebra de ritmo;
3. Oráculo Cego — projétil anunciado e zona de negação;
4. Harpia de Mármore — pressão aérea e mergulho;
5. Portador de Estela — escudo/guarda que pede quebra ou flanqueamento;
6. Arauto — exame cumulativo, não apenas inimigo maior.

As salas combinam papéis gradualmente: introdução, conjunção e tensão.

### 5. Ruína helênica autoral

- Fundo: baixo contraste, azul/cinza, escala monumental.
- Arquitetura intermediária: mármore envelhecido, bronze, história espacial.
- Plano jogável: borda clara e contato físico inequívoco.
- Ameaça/interação: contraste reservado às cores de Eco.
- Protagonista e inimigos compartilham pixel density, outline, direção de luz,
  sombra de contato e resposta de material.
- Nenhum asset entra apenas porque é bonito isoladamente.

### 6. Narrativa com causalidade

O texto poético permanece, mas ganha contraste dramático. A slice deve conter:

- uma pergunta clara na Câmara;
- uma vontade concreta da Criança dos Ecos;
- uma mentira ou omissão do Arauto;
- uma alteração persistente causada pela decisão do Arquivo;
- reencontro que reconheça Eco, relíquia e decisão;
- resposta parcial no epílogo e uma nova pergunta para o jogo completo.

### 7. Som como matéria

Passos distinguem pedra, madeira e metal. Mármore, bronze, tecido e energia têm
ataques próprios. Telegraphs podem ser lidos com os olhos fechados. Cada zona
possui cama ambiental, assinatura e transição; cada Eco possui intervalo,
material e impacto próprios.

### 8. UX de produto

- mapa de salas com visitado, saída descoberta, bloqueio e objetivo opcional;
- remapeamento de teclado e controle;
- glifos adaptativos;
- volume mestre, música e efeitos separados;
- tela cheia, escala de HUD e intensidade de tremor;
- opções de alto contraste e redução de flashes;
- slots/perfis ou decisão explícita de slot único para a demo;
- prompts contextuais que ensinam, depois desaparecem.

## Problemas específicos a corrigir

### Ataque básico

O fluxo `press → CHARGE_PREP → release → ataque` cria latência percebida. O
primeiro golpe deve nascer no press. O carregado será uma ramificação por hold
com janela explícita, não um pedágio para todo ataque.

### Arauto

A fase dois não pode ser apenas mais rápida. Deve recombinar ataques, modificar
arena e reagir ao Eco. A Manifestação Divina é conversão cara de oportunidade,
nunca botão de pular fase.

### HUD

Nome da área é pontuação temporária. O HUD persistente deve priorizar recursos;
valores numéricos são opcionais. A moldura precisa preservar a composição.

### Arquitetura técnica

`player.gd` não continuará acumulando responsabilidades. A migração será
incremental para componentes testáveis:

```text
Player
├── MovementController
├── CombatController
├── AbilityController
├── AnimationPresenter
├── PlayerVitals
└── PlayerAudio
```

Ataques, habilidades, recompensas, encontros e conexões de mapa serão definidos
por `Resource` ou dados validados. Scripts de sala orquestram; não implementam
sistemas universais.

## Metas mensuráveis da slice

- 20–35 minutos para primeira conclusão sem mortes.
- 12–18 salas públicas e quatro zonas legíveis.
- Dois loops e dois atalhos persistentes.
- Três bloqueios vistos antes da solução; pelo menos dois revisitados.
- Cinco inimigos comuns com papéis diferentes e um chefe.
- Três filosofias de Eco perceptíveis em combate e exploração.
- Uma relíquia ativa, duas passivas e três escolhas de altar.
- Nenhum ataque comum espera `button release` para responder.
- Nenhuma colisão invisível ou prop flutuante.
- Telegraphs principais legíveis sem texto de HUD.
- Mapa, remapeamento, mix separado e opções de impacto.
- Zero asset legado ou de identidade divergente no runtime.
- Suíte automatizada verde e playtest instrumentado em hardware-alvo.

## Ordem de execução

### P0 — sensação e promessa

1. Resposta imediata do ataque e buffer/cancelamento coerentes.
2. Componentização incremental do Player.
3. Verbos próprios dos três Ecos.
4. Três novos arquétipos de inimigo grayboxados.
5. Topologia de 12–18 salas com mapa e primeiro loop.

### P1 — progressão e clímax

6. Economia de fragmentos, altar e relíquias.
7. Bloqueios/revisitas por Eco.
8. Arauto com fase dois transformativa.
9. Reação narrativa persistente.

### P2 — acabamento comercial

10. Passe de integração visual e HUD compacto.
11. Foley, mix e assinaturas regionais.
12. Remapeamento, acessibilidade e glifos.
13. Telemetria local de playtest e rodada humana.
14. Performance, limpeza e build final.

## Critério de conclusão

Não basta cada sistema existir. A slice só passa quando um jogador externo:

1. entende o objetivo sem instrução oral;
2. descreve a diferença entre os três Ecos;
3. lembra onde usar ao menos uma habilidade em uma sala anterior;
4. reconhece dois inimigos pela pergunta de combate;
5. identifica por que perdeu para o Arauto;
6. deseja explorar uma saída ainda bloqueada ao terminar a demo.

## Auditoria de execução — 01/08/2026

O passe de fechamento não aceitou a existência de um sistema como prova de
qualidade. Código, cenas, captura real e documentação foram cruzados novamente.

### Divergências encontradas e corrigidas

- O mapa possuía coordenadas fora do canvas e não explicava saídas, bloqueios ou
  rumor. Agora enquadra o grafo dinamicamente, distingue estado atual/visitado,
  exibe gates por Eco, objetivo opcional e não disputa pausa com outro modal.
- `player.gd` afirmava componentização, mas os auxiliares não faziam parte da
  árvore. Movimento, combate, habilidades, apresentação, recursos e áudio agora
  são nós reais em `Player/Components`; apresentação e foley possuem ownership
  explícito. O facade caiu para 1.108 linhas, mas ainda é grande e permanece como
  dívida incremental — não autoriza outro big-bang antes do playtest.
- Salas autorais não alimentavam uniformemente mapa/telemetria e algumas trocas
  ignoravam o roteador canônico. As cinco agora chamam `visit_room(ROOM_ID)` e
  usam `GameState.transition_to`; adjacência de cenas genéricas é testada contra
  o grafo.
- Gates genéricos de Eco eram logicamente bloqueados, porém invisíveis e
  atravessáveis. O selo agora possui arquitetura, linguagem cromática e colisão
  sincronizadas.
- As sete salas expandidas eram grayboxes sobre fundos vazios; pisos duplicados,
  altares sem apoio e blocos azuis suspensos repetiam exatamente a falha de
  “asset flutuando”. Elas agora usam vistas autorais por distrito, linha de chão
  única, galerias gregas com apoios até o piso e layouts de introdução/conjunção.
  Ossuário e Adro ficam deliberadamente planos para descanso e preparação.
  Uma revisão por captura mostrou que quatro vistas ainda terminavam em vazio:
  Ágora, Anexo, Cripta dos Ventos e Ponte agora usam alvenaria explícita em
  y=304; salas com primeiro plano pintado preservam a composição original.
- Os spawns genéricos herdavam `y=296` apesar de sua superfície estar em
  `y=304`, causando uma queda de oito pixels ao entrar. Cena e fallback agora
  nascem diretamente na superfície pintada.
- As cinco salas âncora repetiam o problema em escala maior: entradas e saves
  usavam `y=120`, `200` ou `240` contra o piso `y=298`. O formato de save v6
  migra apenas os pares históricos conhecidos, e cada fallback é validado em
  runtime; o retorno alto do Arquivo usa uma cornija real em vez de queda livre.
- Mix existia em buses separados, mas o produto só expunha mestre. Menu inicial
  e pausa agora controlam Master/Music/SFX/Ambience, tela cheia e persistência;
  páginas de áudio, vídeo, acessibilidade e controles não se sobrepõem.
- Cinco fundos conceituais eram carregados em resolução integral e reduzidos de
  modo anisotrópico pela GPU. O runtime agora usa derivados `*-pixel-v1.png`
  nearest-neighbor no footprint lógico efetivo; os originais continuam como
  source art. PNGs caíram de 11.566.986 para 5.467.001 bytes (-52,7%) e a
  captura preserva enquadramento/chão com densidade mais coerente com o Vaso.
- Vida do Vaso e do Arauto saltava entre valores e a barra do chefe ainda usava
  aparência padrão do engine. Um apresentador reutilizável agora aplica o valor
  físico no mesmo frame, preserva brevemente a quantidade perdida e mantém a
  moldura visível; cura não acumula atraso. A captura em GPU real passou sem
  sobreposição dos dois HUDs.
- Saves e relatórios de playtest podiam ser truncados durante uma interrupção e
  uma passagem vazia pelo menu substituía a última sessão útil. Ambos agora usam
  promoção transacional com backup; telemetria schema 4 arquiva cada rodada,
  correlaciona sala, intenção, contato, dano e progressão, e protege evidência
  contra boot vazio sem coletar identificadores pessoais. Frame pacing é
  agregado por faixas e usa relógio real, sem registrar milhares de amostras.
- O schema anterior ainda exigia leitura manual e podia induzir conclusões por uma taxa
  isolada. O analisador local agora falha fechado para integridade/privacidade,
  separa cobertura factual de sinais exploratórios e gera Markdown anexável à
  rodada; decisões continuam exigindo vídeo, entrevista e severidade humana.
- Mortes terrestres ainda podiam separar corpo, colisão e sombra: ao desligar o
  colisor, a gravidade enterrava Hoplita, Sentinela e Arauto sob o piso. O
  contrato agora mantém apoio enquanto a queda é necessária, congela o corpo
  quando a colisão some, sincroniza dissipação/sombra e cancela também a janela
  lógica da hitbox. O Arauto permanece no quadro final do encerramento.
- A Manifestação Divina entrou no Santuário ainda acoplada à hitbox de Memória:
  seu alcance era deformado temporariamente, o contato aplicava marca e a
  telemetria o chamava de Memória. Agora usa círculo próprio de 140 px alinhado
  ao VFX, impacto único de 8, evento `Divindade`, cancelamento forte e impacto
  de câmera também na luta pública; o GIF composto continua fora do runtime.
- O Arauto chamava o primeiro frame ativo de `attack_landed`: corte e investida
  tocavam impacto pesado e tremiam a câmera mesmo quando o jogador esquivava,
  enquanto dano real no Santuário não tinha reação própria. Execução ambiental
  e contato confirmado agora são sinais separados; apenas Ruptura conserva o
  impacto forte no piso sem alvo.
- O gate final foi refeito após essas alterações: 23/23 contratos, 7/7 smokes
  de cena e smoke da export passaram. As 12 salas mediram 123,4–145,0 FPS no
  runner headless; a build canônica contém somente um executável.

### O que ainda impede declarar nível comercial

- sessão humana completa em hardware-alvo, com rota, mortes, hesitação e leitura
  dos três Ecos;
- tuning sensorial do Arauto e do Vaso a partir dessa sessão, não por captura;
- morte corporal dedicada para a Harpia. Dezenove sequências autorais já
  cobrem locomoção, ataque, reação e os colapsos de Oráculo e Portador; os slots
  e contratos restantes existem, mas fabricar poses por deformação do bitmap
  aprovado violaria a direção de arte;
- após a sessão, substituir apenas telegraphs que ainda pareçam debug em
  movimento e reduzir o facade do Player somente onde houver risco observado.
