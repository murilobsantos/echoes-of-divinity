# Pipeline de animação dos arquétipos

## Decisão

Oráculo Cego, Harpia de Mármore e Portador de Estela partem de silhuetas-base
128×128 aprovadas. Folhas corporais entram por estado e nunca substituem a
identidade do ator só porque passaram por um gerador. O runtime não escala, gira
ou deforma bitmaps para simular animação; `ActorFrameAnimator` recebe somente
quadros curados e mantém apresentação separada de IA, colisão e dano.

## Contrato de entrega

Cada sequência usa PNGs numerados com alpha real e canvas fixo:

```text
assets/sprites/enemy_archetypes/animations/<ator>/<estado>/
  00.png
  01.png
  02.png
```

Pastas reconhecidas pelo runtime:

| Ator | Estados |
| --- | --- |
| `blind_oracle` | `watch`, `foretell`, `recover`, `stagger`, `hurt`, `defeated` |
| `marble_harpy` | `hover`, `tell`, `dive`, `recover`, `stagger`, `stagger_recover`, `hurt`, `defeated` |
| `stele_bearer` | `guard`, `walk`, `slam`, `broken`, `hurt`, `defeated` |

Regras de aprovação:

- 128×128 em todos os quadros, sem recorte na borda;
- pivô corporal imutável; atores terrestres preservam a baseline da cena;
- sinalização, corpo e VFX não são fundidos quando exigem tempos diferentes;
- antecipação, contato e conclusão devem ocupar quadros distintos;
- `hurt`, `stagger/broken` e `defeated` são execuções únicas, nunca ciclos;
- nenhuma sequência entra no runtime se mudar rosto, materiais ou silhueta.

## Curadoria e proveniência

Toda saída externa chega primeiro em
`artifacts/enemy-animation-review/<ator>-<estado>-<job>/`. O comando abaixo
produz uma folha de contato (`folha-contato.png`) e uma auditoria
(`auditoria.json`) e só então copia os PNGs aprovados, sem
redimensionar, deslocar, interpolar ou recolorir:

```powershell
python tools/curate_enemy_animation.py <entrada> <referência> <runtime> `
  --baseline-tolerance 2
```

Transições podem declarar o segundo endpoint com `--alternate-reference`;
`--indices` promove apenas quadros aprovados, preservando todo o lote original
para auditoria. A porta automática verifica canvas, alpha, bordas, massa opaca,
centro, sobreposição de silhueta e baseline. Ela não decide atuação. Depois dela,
uma revisão humana ainda rejeita sequências que mentem sobre o estado — por exemplo,
um `hurt` no qual apenas o sigilo pulsa ou uma morte que continua parecendo voo.
Cada lote registra provedor, trabalho, semente, custo, fontes e decisão em
`proveniencia.json`.

## Estado da produção

| Ator | Aprovado no runtime | Ainda bloqueado por arte |
| --- | --- | --- |
| Oráculo Cego | `watch`, `foretell`, `recover`, `stagger`, `hurt`, `defeated` | — |
| Harpia de Mármore | `hover`, `tell`, `dive`, `recover`, `stagger`, `stagger_recover`, `hurt` | `defeated` |
| Portador de Estela | `guard`, `walk`, `slam` (ancoragem ritual), `broken`, `hurt`, `defeated` | — |

## Sincronia com a jogabilidade

Cada cena declara `state_cycle_durations`. O controlador divide essa duração
pelo número real de quadros, fazendo a sequência caber na janela da IA sem
valores copiados no script do ator. `frame_entered` fornece sockets para som,
poeira, luz e futuros eventos de contato. Dano continua pertencendo à hitbox e
à timeline física; um frame visual nunca resolve dano por conta própria.

No Portador, `slam` representa a ancoragem ritual da estela: o contato vertical
começa próximo de 0,74 s e a fissura/hitbox resolve em 0,82 s. A placa permanece
atrás do corpo, coerente com a silhueta-base, enquanto o VFX no piso comunica a
direção frontal. Tentativas que faziam a estela atravessar o corpo, golpear para
trás ou incorporar arcos coloridos foram preservadas apenas como rejeições.

No Oráculo, `defeated` ocupa 0,72 s em cinco quadros aterrados: o foco de
Memória se extingue, a lanterna perde sustentação e o corpo termina curvado
sobre o mesmo piso. A dissipação de 0,34 s começa somente depois dessa atuação;
assim, transparência não apaga a leitura do colapso nem antecipa a remoção da
colisão.

Na Harpia, a física do `CharacterBody2D` já produz a queda vertical e o contato
com o cenário. A folha de `defeated` deve comunicar apenas perda de sustentação:
pescoço e garras relaxam, as asas deixam de bater e fecham de modo assimétrico.
Animar avanço horizontal, voo descendente ou pouso dentro do bitmap duplicaria
a física, deslocaria a hurtbox e faria a morte parecer outro mergulho.
Das alturas canônicas de y=112–120 até pisos em y=298–304, a queda dispõe de
até 0,90 s para encontrar a superfície. Ao iniciar a dissipação, velocidade e
posição ficam congeladas; a colisão pode então ser desarmada sem deixar o corpo
atravessar o piso durante a transparência.

### Revisão adicional da morte da Harpia — 10/08/2026

Três novas tentativas foram preservadas em `artifacts/enemy-animation-review/`:

- `marble-harpy-defeated-161d8c79`: fecha parcialmente as asas, mas termina em
  giro/planeio e clareia a asa; a curadoria também detectou deriva de centro;
- `marble-harpy-defeated-settle-384e0031`: partiu do endpoint anterior, porém
  reabre a asa e volta a sugerir sustentação;
- `marble-harpy-grounded-pose-ba496040`: `img2img` com paleta forçada preserva
  materiais, mas ainda desenha uma pose aérea e não pode ancorar interpolação.

Nenhum resultado entrou em `assets/`. A morte continua sendo uma dependência
de arte autoral: o endpoint precisa mostrar tronco horizontal apoiado, cabeça
baixa, asas fechadas para baixo e membros recolhidos. Aprovação geométrica sem
essa leitura humana não basta.

### Endpoint aterrado e novas interpolações — 11/08/2026

O imagegen incorporado finalmente produziu uma composição inequivocamente
aterrada. Ela foi reduzida para 128×128 **somente como referência de pose** em
`marble-harpy-grounded-concept-imagegen-34ea49e3`: linha de contato e massa
horizontal são úteis, mas cabeça, placas das asas e densidade não preservam a
identidade o bastante para runtime.

Duas interpolações PixelLab usaram o quadro autoral `stagger/04.png` como
origem e o conceito como endpoint, a uma geração cada:

- `marble-harpy-defeated-b113d1f1`: o quadro 03 clareia a asa, desloca o centro
  em 11,09 px e duplica no bitmap a queda já governada pela física;
- `marble-harpy-defeated-ff958a24`: a restrição de pivô reduz a deriva para
  7,28 px, mas a asa esticada faz a transição ler como voo horizontal.

Ambas foram rejeitadas pelo gate e pela atuação; nenhum arquivo entrou em
`assets/`. O avanço concreto é um endpoint de pose documentado para o artista,
não uma flexibilização das métricas. Resta uma geração PixelLab, preservada
porque repetir a mesma interpolação sem um endpoint redesenhado à mão seria
gasto sem evidência de melhora.

No Portador, `defeated` parte da guarda já quebrada e ocupa 0,70 s em cinco
quadros. O corpo cede até apoiar a mão no piso enquanto a estela inclina para
trás como massa sem sustentação. Corpo e sombra só dissipam nos 0,34 s
seguintes. Como a colisão já está desativada, o estado de morte também zera a
velocidade e não reaplica gravidade; isso impede a pose aterrada de atravessar
o cenário durante a apresentação.

Clips ausentes retornam `has_clip == false` e preservam a textura base. Assim,
a integração pode ser preparada antes da arte sem erro, caixa geométrica ou
personagem provisório.

## Carregamento e cache

`FrameAnimationLibrary` enumera e ordena uma sequência válida somente na
primeira solicitação. Instâncias posteriores recebem uma cópia do array e
reutilizam os mesmos `Texture2D`, evitando reabrir dezenas de PNGs quando uma
sala instancia vários atores ou props. A cópia impede um consumidor de
reordenar os frames de outro.

Diretórios ausentes não entram no cache. Essa exceção é deliberada: uma folha
corporal adicionada durante a sessão do editor passa a ser encontrada pela
próxima instância, sem reiniciar o projeto nem exigir um placeholder temporário.
