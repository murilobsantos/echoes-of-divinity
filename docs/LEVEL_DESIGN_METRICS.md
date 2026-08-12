# Métricas de Level Design — Echoes of Divinity

## Intenção

Estas regras transformam a movimentação atual do Vaso em uma linguagem de
construção previsível. A referência é o rigor de metroidvanias de precisão; a
identidade permanece própria: ruínas helênicas funerárias, deuses mortos e Ecos
que alteram a percepção ou a matéria do mundo.

## Grade e câmera

- Viewport lógico: **640×360**, apresentado em 1280×720.
- Grade primária de graybox: **16 px**. Ajustes finais podem usar múltiplos de
  4 px, mas colisões principais não devem nascer de coordenadas arbitrárias.
- Faixa de leitura segura do chão: y **280–304** em salas horizontais.
- Mudança vertical acima de 96 px deve ser revelada pela câmera ou antecipada
  por arquitetura, luz, partículas ou áudio.
- Uma sala deve possuir um marco dominante e no máximo dois focos secundários.

## Envelope atual do Vaso

Valores canônicos em `godot/scripts/player.gd`:

| Ação | Parâmetro | Envelope teórico | Envelope seguro |
|---|---:|---:|---:|
| Corrida | 230 px/s | — | 3,7 tiles/s |
| Pulo | impulso 610; gravidade 1800/2460 | ápice ≈ 103 px | subida de 64–80 px |
| Pulo correndo | arco ≈ 0,63 s | ≈ 145 px | vão de 96–120 px |
| Dash | 560 px/s por 0,18 s | ≈ 101 px | travessia de 72–88 px |
| Coyote/buffer | 0,12 s | tolerância | não justifica salto obrigatório |

O envelope teórico serve para QA extremo, não para layout comum. Caminhos
principais usam a coluna segura. Limites de 85–95% ficam reservados para
recompensas opcionais claramente anunciadas. Nenhum salto obrigatório depende
de coyote time, pixel perfeito ou dash sem ensiná-lo antes.

## Enquadramento de retorno

A origem horizontal da `Camera2D` coincide com o Vaso. `CameraDirector` aplica
look-ahead simétrico de 72 px conforme o facing; nenhum offset positivo pode
ficar embutido na cena. Isso reserva aproximadamente 61% do viewport lógico à
rota observada e 39% às costas, tanto no avanço quanto no retorno. Limites de
sala continuam impedindo que essa composição revele o clear color: o próprio
`offset` é limitado pela metade visível do viewport, porque o clamp nativo da
`Camera2D` acontece antes dele. Salas com exatamente 640 px não têm margem de
look-ahead; o deslocamento cresce naturalmente quando o Vaso deixa a borda.

Impacto de câmera usa somente `offset` transitório e retorna ao look-ahead. Uma
sala não altera `Camera2D.position.x` para corrigir composição local; ajusta
arquitetura, spawn ou limites de câmera.

Em duelos com um alvo único, `CameraDirector.set_combat_focus()` substitui
temporariamente o look-ahead pela metade da distância entre Vaso e alvo, até
220 px. Isso mantém duas silhuetas de 128 px dentro da margem segura enquanto a
separação de combate permanece em até 512 px. O Vaso continua sendo o dono da
câmera; separações extremas saturam o deslocamento em vez de abandoná-lo.

## Gramática de sala

Cada família de desafios deve seguir três exposições:

1. **Introdução:** uma ameaça isolada em piso seguro.
2. **Conjunção:** a ameaça combinada com inimigo, mudança de altura ou tempo.
3. **Tensão:** a combinação dominada, agora com custo de falha maior e
   checkpoint proporcionalmente próximo.

Morte instantânea não será o padrão do slice. Abismos, esmagamento ou espinhos
precisam de silhueta, contraste e consequência ensinada antes da versão letal.

### Cadência de aquisição dos inimigos

No avanço oeste → leste, `Cripta das Raízes`, `Anexo dos Nomes` e `Cripta dos
Ventos` apresentam respectivamente Portador, Oráculo e Harpia como ameaças
isoladas. `Ágora Fraturada` e `Ponte Processional` são conjunções: a segunda
ameaça só pode adquirir o Vaso ao menos **120 px de avanço** depois da primeira.

O alcance de aquisição também faz parte da composição de câmera. Com viewport
de 640 px e look-ahead de 72 px, todo telegraph deve começar com a origem do
inimigo pelo menos **24 px dentro da borda frontal**. O Oráculo usa alcance de
360 px; o valor anterior de 520 px permitia lançar profecias fora do quadro.
Posição de spawn, desnível e alcance são avaliados juntos, não apenas pela
distância horizontal.

Aquisição não significa rastreamento irrestrito. O Oráculo fixa facing, origem
e vetor quando começa seus 720 ms de previsão. Mover-se depois do anúncio é a
resposta esperada do jogador; o projétil não pode corrigir a mira no frame de
disparo. Harpia, Portador, Hoplita e Sentinela obedecem ao mesmo princípio de
compromisso espacial: entrar ou cruzar a silhueta durante a antecipação é uma
esquiva conquistada, não autorização para inverter hitbox no último frame.

## Progressão por Ecos

- **Memória:** revela inscrições, testemunhos, apoios esquecidos e caminhos
  ilusórios. A geometria precisa parecer ter pertencido ao lugar.
- **Ordem:** recompõe selos, alinha mecanismos e estabiliza estruturas.
- **Liberdade:** rompe amarras, atravessa correntes de ar ou converte impulso em
  passagem; não substitui a legibilidade de um salto básico.

Todo bloqueio opcional mostra sua forma incompleta antes do Eco correto. A
recompensa é lore, relíquia, atalho, encontro, paisagem ou música.

## Arquitetura e direção de arte

- Vocabulário: colunas dóricas/jônicas, tholoi funerários, estelas, meandros,
  pedimentos, teatros soterrados, bronze votivo e mármore fraturado.
- Claro-escuro próprio: luz fria dos Ecos contra bronze envelhecido e mármore.
- Plataformas artificiais são proibidas. Toda superfície precisa de coluna,
  contraforte, corrente, raiz, parede ou ruína contínua até outra massa.
- Paralaxe alvo: céu/abismo, silhueta monumental, arquitetura intermediária,
  faixa jogável e foreground, com separação tonal clara.
- Props contam um rito ou catástrofe. Um objeto sem relação espacial ou
  narrativa deve ser removido.

## Contrato de apresentação do solo

Colisão não é apresentação. Toda sala modular declara um dos dois modos abaixo
e o teste `level_design_metrics_test.gd` verifica a escolha:

- `painted`: o fundo possui primeiro plano opaco e legível exatamente em y=304;
  o runtime acrescenta apenas uma junta de contato escura e subpixel;
- `masonry`: o fundo termina em abismo ou massa distante; o runtime compõe uma
  cornija helênica contínua, leito de pedra e fundação opaca sobre a colisão.

Não se decide o modo pela existência de um arquivo de fundo. A decisão depende
da captura em 640×360: se os pés, inimigos ou props parecem apoiados numa linha
preta ou no ar, a sala exige `masonry` ou revisão da pintura. O piso arquitetônico
usa variantes sobrepostas porque margens alpha de atlas jamais podem criar um
trecho caminhável sem superfície visível.

Galerias elevadas seguem a mesma regra de causalidade visual: cada colisão tem
dois apoios que chegam à superfície inferior e cada sala alterna ao menos duas
das três cornijas autorais do atlas. A variação não muda largura, altura ou
envelope de salto; ela remove a leitura de peça copiada sem transformar arte em
regra física implícita.

## Checklist de graybox

- O caminho principal cabe no envelope seguro?
- O opcional é visto antes de ser alcançado?
- A colisão coincide com a superfície pintada?
- A câmera mostra pouso e ameaça antes do compromisso?
- O inimigo possui espaço para telegraph, ataque e recuperação?
- Existe alternância entre exploração, tensão e repouso?
- O marco orienta também no retorno?
- O Eco altera a leitura ou a topologia do espaço?
