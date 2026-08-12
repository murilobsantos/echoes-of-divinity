# O Vaso — direção oficial do rework

## Decisão

**Aprovado como nova direção oficial do protagonista.**

Os estudos em `exemplos assets/the vessel/` resolvem a principal fraqueza do
personagem anterior: faltava uma silhueta que pudesse ser reconhecida fora do
contexto do HUD e do cenário. A nova direção já possui quatro assinaturas:

1. cabelo branco longo como massa clara dominante;
2. manto escuro assimétrico;
3. vestimenta ritual grega com bronze restrito;
4. espada divina fragmentada, reconstruída por energia ciano.

O conjunto comunica “recipiente humano invadido por uma relíquia divina” sem
depender de texto. Esta é uma fundação melhor para key art, gameplay e retrato.

## O que deve permanecer invariável

- Proporção de cabeça, tronco, braços e pernas.
- Comprimento e massa do cabelo.
- Forma externa do manto.
- Paleta-base: branco frio, carvão, bronze envelhecido e ciano restrito.
- Uma única espada. Fragmentos e duplicações só podem ser partes dessa espada.
- Direção lateral principal voltada para a direita.
- Mesma altura percebida e mesmo centro de massa em todas as ações.
- Pés assentados na mesma baseline em todos os estados de chão.

## Regra da espada fragmentada

A arma deve ser o verbo visual central do Vaso.

- Em repouso, os fragmentos ficam reunidos ou quase reunidos.
- Durante preparação, pequenas separações antecipam a liberação de poder.
- No contato, a lâmina pode se alongar, abrir ou reconstruir o arco.
- Na recuperação, os fragmentos retornam com atraso e peso.
- Projeções transparentes, afterimages e arcos devem ser VFX separados do corpo.
- A arma nunca vira duas espadas independentes.

Isso transforma uma possível inconsistência entre lâmina sólida e lâmina
quebrada em uma regra narrativa e mecânica.

## Stage 2

O Stage 2 precisa ser reconhecível apenas pela silhueta, mesmo em escala 1× e
sem partículas. Recolorir cabelo ou adicionar brilho não é suficiente.

Manter a anatomia e alterar no máximo três camadas:

1. fragmentos maiores orbitando a espada e o ombro dominante;
2. manto aberto ou parcialmente desfeito por dentro;
3. coroa/halo quebrado atrás da cabeça, sem formar um círculo perfeito.

O Stage 2 não deve parecer outra pessoa, outra roupa ou uma skin. Deve parecer
o mesmo corpo incapaz de conter a divindade.

## Ajustes antes da animação final

- Escurecer a região dos olhos ou adicionar uma fratura de bronze/ciano para o
  rosto não desaparecer dentro do cabelo branco.
- Consolidar o desenho da guarda, cabo e fragmentos da espada.
- Escolher uma única versão de botas, bainha e fechos do manto.
- Reduzir pequenas mudanças de comprimento do cabelo entre poses.
- Separar corpo, espada e VFX nos arquivos-fonte quando houver afterimage,
  fantasma, poeira ou arco ciano.
- Evitar poses frontais dentro das animações laterais de gameplay.

## Pacote mínimo de produção

Os números abaixo são guias de key poses, não metas artificiais de quantidade.
Holds e repetição intencional valem mais que interpolação sem função.

| Estado | Faixa recomendada | Critério |
| --- | ---: | --- |
| Idle | 8–12 | respiração, cabelo e fragmentos em ritmos diferentes |
| Walk | 8–10 | contato, passagem, elevação e descida com peso |
| Run | 8–10 | centro de massa inclinado; não acelerar apenas a caminhada |
| Jump start | 3–4 | compressão clara antes de abandonar o chão |
| Rise | 2–3 | pose compacta, arma atrasada pela inércia |
| Apex | 1–2 | pequeno hold legível |
| Fall | 2–3 | pernas procurando o chão, cabelo e manto ascendentes |
| Land | 4–6 | contato, compressão e retorno de controle |
| Dash | 6–8 | silhueta baixa; afterimage separado |
| Ataque leve 1 | 8–10 | corte rápido de abertura |
| Ataque leve 2 | 8–10 | direção corporal diferente do primeiro |
| Finalizador | 10–14 | maior antecipação, contato e recuperação |
| Carregado | 12–16 | tensão crescente e liberação inequívoca |
| Ataque aéreo | 8–10 | preparação, queda comprometida, contato e pouso |
| Dano | 5–7 | direção do impacto e retorno curto de controle |
| Morte | 12–16 | queda do corpo e atraso dos fragmentos |
| Transformação Stage 2 | 16–24 | ruptura corporal curta, sem cartela longa |

## Entrega técnica

As imagens atuais são folhas de contato de conceito com fundo opaco. Não devem ser
recortadas automaticamente como sprites finais.

Para cada animação:

- PNG com transparência real;
- uma célula fixa por quadro, preferencialmente `128×128`;
- sem margem variável entre quadros;
- personagem inteiro dentro da célula;
- baseline e pivô documentados;
- nomes sequenciais `0.png`, `1.png`, `2.png`;
- corpo, arma e VFX separados quando precisarem de timing independente;
- folha Stage 1 e Stage 2 com exatamente o mesmo pivô;
- nenhuma escala, blur ou antialiasing aplicado após o pixel art final.

Estrutura de entrega proposta:

```text
assets/sprites/vessel_rework/
  stage_1/
    idle/
    walk/
    run/
    jump_start/
    rise/
    apex/
    fall/
    land/
    dash/
    attack_1/
    attack_2/
    finisher/
    charged/
    air_attack/
    hurt/
    death/
  stage_2/
    ...
  vfx/
  source/
```

## Gate para integração — concluído em 29/07/2026

A troca no Godot só começa quando existirem pelo menos:

- idle, caminhada, pulo completo, dash, dano;
- combo de três golpes;
- ataque carregado e ataque aéreo;
- uma transformação e um idle de Stage 2;
- transparência, pivô e escala consistentes.

O gate foi cumprido pelo pipeline `tools/extract_vessel_rework.py`. Os quadros
promovidos vivem em `assets/sprites/vessel_rework/stage_1/`, com canvas 128×128,
alfa real, base comum e escala de apresentação validada em 1280×720. O Stage 2

### Contrato das habilidades — revisão de 29/07/2026

Ordem, Memória e Liberdade precisam mover o corpo do Vaso. Um efeito solto
sobre idle não constitui animação de habilidade e não pode permanecer como
solução final. Cada habilidade terá oito poses próprias:

- antecipação legível;
- comprometimento corporal coerente com a função;
- ápice sincronizado à janela física;
- recuperação que devolve controle sem trocar de identidade.

As folhas Retro Diffusion usam o idle do rework como referência e células
fixas de 128×128. O tratamento não pode recortar e ampliar cada quadro
individualmente: isso altera cabeça, pixel density e presença do personagem.
`tools/process_vessel_ability_sheet.py` apenas separa as células, remove o
croma e rejeita bordas, células vazias e variação opaca extrema.

O ataque aéreo segue o mesmo gate. A montagem provisória de `fall`, `fall` e
`land` deve ser removida quando a execução aérea dedicada for aprovada.
usa o mesmo corpo e altera a silhueta com halo fragmentado; sua prancha segue
como referência para um futuro pacote integral de animações exclusivas.

## Auditoria do `advanced motion.gif`

O GIF possui `1024×1024`, oito quadros, loop infinito e duração uniforme de
`150 ms` por quadro (`1,2 s` por ciclo, aproximadamente `6,67 FPS`). Ele reforça
a aprovação da direção porque demonstra movimento secundário independente:

- o cabelo possui atraso e mudança de arco;
- o ciano pulsa sem recolorir o corpo inteiro;
- fragmentos e lâmina parecem existir em tensão, não como uma arma estática;
- a personagem continua reconhecível mesmo quando o efeito cresce.

### Aprovado para servir como referência

- Cadência geral do idle.
- Respiração visual do cabelo e da energia.
- Movimento orbital da espada em repouso.
- Linguagem dos rastros ciano.
- Relação entre pixels sólidos e transparências sugeridas.

### Ainda não é animação de gameplay final

O arquivo anima uma folha de contato inteira com fundo opaco. Em vários blocos, a
mudança acontece sobretudo no cabelo e no VFX enquanto braços, quadril e pernas
permanecem na mesma key pose. Isso não substitui sequências completas de
corrida, ataque, dano, aterrissagem ou morte.

Regras para aprofundamento:

- Idle e flutuação podem manter 120–170 ms por quadro.
- Corrida precisa de contato/passing/up/down; não apenas cabelo oscilando sobre
  uma pose de corrida.
- Ataques devem usar tempos não uniformes: antecipação longa, contato muito
  curto, hold de impacto e recuperação perceptível.
- Dano não pode formar loop; deve indicar direção do golpe e retornar ao
  controle.
- Morte deve ser one-shot e terminar imóvel. O último quadro nunca retorna ao
  primeiro automaticamente.
- Transformação de Stage 2 também é one-shot; o idle de Stage 2 começa somente
  depois do último quadro.
- A órbita da arma precisa de um quadro de transição entre 7→0 para não produzir
  um salto perceptível na energia.
- Cabeça e caixa craniana permanecem ancoradas; apenas cabelo, tecido e energia
  recebem grande movimento secundário.

### Timing inicial sugerido

| Sequência | Duração por key pose |
| --- | --- |
| Idle | 130–170 ms |
| Walk | 85–120 ms |
| Run | 65–95 ms |
| Antecipação leve | 90–140 ms |
| Contato leve | 35–55 ms |
| Antecipação pesada | 180–280 ms |
| Contato pesado | 55–80 ms |
| Hold de impacto | 45–75 ms |
| Recuperação | 100–240 ms, conforme compromisso |

Esses valores são ponto de partida. A `AttackTimeline` do runtime será ajustada
às poses finais, nunca o contrário.
