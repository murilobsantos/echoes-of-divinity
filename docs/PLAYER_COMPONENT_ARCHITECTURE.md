# Arquitetura incremental do Vaso

`player.gd` é o facade/coordenador do `CharacterBody2D`: recebe input, decide o
estado exclusivo e aplica resultados físicos. As seis responsabilidades abaixo
são nós reais de `Player/Components`, não objetos órfãos criados pelo script.
Seus cálculos permanecem pequenos e testáveis sem duplicar estado no facade.

| Responsabilidade | Componente | Fonte de verdade |
| --- | --- | --- |
| Combate | `PlayerCombatIntent` + `AttackTimeline` | press/hold, buffer e janelas startup/active/recovery |
| Movimento | `PlayerMovementModel` | aceleração vertical e respostas cinemáticas reutilizáveis |
| Habilidades | `PlayerAbilityRules` | custos, afinidades válidas e verbo de cada Eco |
| Apresentação | `PlayerPresentationClock` | animações cíclicas e one-shot sem reinício da morte |
| Recursos | `PlayerResources` | Essência, Vigor, imunidade, gasto atômico e morte |
| Áudio | `PlayerAudioRouter` | reprodução local segura, inclusive em execução headless |

O facade preserva temporariamente propriedades como `health` e `energy` para
não quebrar HUD, cenas e testes. Elas encaminham para `PlayerResources`; não são
uma segunda cópia do estado.

## Eventos de apresentação e sockets

`PlayerPresentationClock` publica `animation_changed`, `frame_entered` e
`phase_changed` somente quando o valor realmente muda. O facade reexpõe esses
eventos como sinais do Vaso. Áudio, partículas e efeitos futuros podem reagir ao
primeiro frame correto sem copiar timers de ataque, consultar a textura atual ou
inferir a fase pelo nome do estado.

`Player/VFXSockets` contém quatro âncoras semânticas: `BodyCenter`, `WeaponArc`,
`Feet` e `EchoCore`. O contêiner acompanha o facing e `get_vfx_socket()` entrega
o marcador solicitado. Esses sockets são pontos de integração, não VFX
provisórios; nenhum deles desenha geometria ou altera os frames aprovados.

O primeiro consumidor real são os passos: `PlayerAudioRouter` reage aos frames
1 e 4 da caminhada, ainda exigindo contato com o chão e velocidade horizontal.
O antigo intervalo independente de 220 ms foi removido; desaceleração, hit-stop
e cadence visual não podem mais dessincronizar pé e som.

O som da lâmina também pertence ao Vaso. No primeiro frame `active`, o facade
abre a hitbox, publica `attack_active` e pede ao `PlayerAudioRouter` a assinatura
da variante: combo crescente, carregado grave ou execução aérea aguda. Scripts
de sala continuam responsáveis por câmera, impacto no ambiente e áudio dos
inimigos, mas não reproduzem o corte do jogador. Isso evita silêncio em salas
novas e reprodução dupla nas salas antigas.

Contato ofensivo e dano recebido seguem a mesma fronteira. `CombatImpact` toca
somente depois de `CombatHitDispatcher` confirmar dano; impactos radiais no
mesmo tick passam por debounce de 35 ms para não reiniciar o sample por alvo.
`Hurt` reage a todo dano aceito, inclusive proteção consumida pelo Óbolo. Assim,
Jardins e salas modulares têm o mesmo foley das âncoras sem conhecer seus nós de
áudio. A sala ainda decide tremor, ambiência e sons físicos do cenário/chefe.

## Contrato de fase e quadro de contato

`AttackTimeline` é a autoridade única para `startup`, `active` e `recovery`.
`PlayerPresentationClock` não divide a duração total por quantidade de imagens:
cada sequência aprovada possui bandas explícitas por fase. Assim, o quadro de
contato da espada coincide com a hitbox, o ataque aéreo chega aos quadros 3–5 e
a recuperação segura o último quadro corporal em vez de exibir células que têm
somente partículas. O Arauto obedece ao mesmo contrato e publica a entrada de
fase para que arena, áudio e câmera reajam ao impacto, não ao início do tell.

As três transições da timeline são idempotentes, inclusive quando um frame
atravessa mais de uma fronteira. Startup zero publica `active_started` na
primeira atualização e `finished` nunca reaparece depois de `completed`. Isso
permite criar contra-ataques, hazards instantâneos e futuros parries sem timers
paralelos nem eventos perdidos na borda temporal.

`attack_active` e `CombatHitbox.begin_strike()` ficam depois da seleção da
variante, nunca dentro do ramo básico. Carregado e aéreo apenas substituem dano,
duração, alcance, ID e tags antes de atravessar esse ponto comum. O contrato de
runtime exige um único evento e uma janela física monitorada para cada variante.

## Buffer e saída transacional do ataque

O buffer de salto não ignora mais o estado exclusivo do ator. `HURT`,
`ECHO_CAST`, `DASH`, morte e bloqueio mantêm seu compromisso; `IDLE`, `WALK` e
`LAND` aceitam o salto normalmente. Durante `ATTACK`, ele só pode ser consumido
depois que `AttackTimeline.active_finished` confirma o encerramento físico do
golpe. Isso preserva startup/contato e remove latência inútil da recuperação.

Toda transição que sai de `ATTACK` passa pela mesma limpeza transacional:
desarma a hitbox e seu relógio, restaura escala, zera variante/combo/hold,
descarta a timeline e oculta o indicador. Salto, dash, dano, checkpoint e
scripts de sala não mantêm mais resíduos distintos conforme o caminho usado.
`try_consume_jump_buffer()` retorna a decisão para que o contrato seja validado
sem simular teclado, mas a física continua pertencendo ao facade.

## Contrato de contato e defesa futura

`CombatHitRequest` transporta fonte, dano, direção, ID e tags semânticas do
golpe. `CombatHitDispatcher` entrega a requisição a qualquer alvo e normaliza a
resposta em `CombatHitResult`: `hit`, `blocked`, `parried` ou `ignored`.
`CombatHitbox`, projéteis e hazards usam o mesmo caminho; somente `hit` publica
o sinal legado `connected`, portanto block/parry não produzirão hit-stop de dano.

IDs e tags descrevem intenção (`melee`, `air`, `charge`, `ground_wave`, `echo`),
mas não decidem balanceamento. O parry permanece deliberadamente desativado até
existirem input, janela, animação e feedback aprovados. Quando entrar, o Player
resolverá a requisição com base nesses dados, sem condicionais por classe ou
nome de inimigo e sem alterar cada fonte ofensiva.

Na auditoria de 01/08/2026, `AnimationPresenter` passou a selecionar sequências,
índices de ataque e perfis de pose; `PlayerAudio` passou a possuir o foley. O
facade caiu para 1.108 linhas, mas continua acima do ideal. A próxima extração
deve responder a risco observado em playtest (VFX, habilidades ou transições),
e não ser uma reescrita abstrata antes da validação humana.

## Regras de evolução

1. Regra nova entra primeiro no componente correspondente e recebe teste puro.
2. `player.gd` pode manipular nós, colisão e VFX, mas não duplica cálculo de regra.
3. Um componente não conhece HUD, `GameState`, nome de sala nem singleton visual.
4. Migrações preservam o contrato público até todos os consumidores mudarem.
5. Não fazer uma reescrita total do ator durante produção de conteúdo.
6. Defesa nova responde a `CombatHitRequest`; não intercepta `take_damage` em
   scripts de sala e não infere tipo de ataque por nome do atacante.
7. Som ou VFX sincronizado usa eventos/sockets de apresentação; não cria um
   segundo relógio com `Timer` ou offsets duplicados na sala.
