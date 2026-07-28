# O Vaso Divino — direção do protagonista

## Princípio

O protagonista não troca de roupa, arma ou classe. A armadura ritualística, a
capa e a espada são a sua única silhueta reconhecível; os Ecos tentam ocupar
esse mesmo corpo e deixam **Marcas Divinas** cumulativas. O crescimento é uma
invasão, não uma progressão de equipamento.

O rosto deve ser uma máscara lisa de mármore rachada, com somente um olho
visível. A máscara é a âncora de identidade: toda transformação começa por
essa rachadura, nunca por uma skin inteira que apaga o personagem anterior.

## Camadas, em ordem de leitura

| Camada | O que pode mudar | O que nunca muda |
| --- | --- | --- |
| Máscara/olho | cor da fissura, brilho, fumaça ou estrelas | recorte quebrado da máscara e olho único |
| Capa | forro, bordas, símbolos, partículas e movimento | forma/queda da capa-base |
| Lâmina | veios, rastro, brilho no impacto e som | silhueta e peso do espadão |
| Armadura | uma placa, ombro ou runa por marca | corpo-base e leitura de cavaleiro ritualístico |
| Postura | idle, recuperação e corrida em marcos altos | controles, hitbox e timings fundamentais |

Nenhuma camada duplica a espada ou substitui o PNG do jogador no meio de uma
ação. A troca é feita por sobreposições separadas e só depois que cada marca
passar por revisão em idle, caminhada, salto, ataque e morte.

## Marcas iniciais

As afinidades da vertical slice continuam sendo **filosofias de decisão**;
elas não serão renomeadas artificialmente para deuses. Relíquias e chefes
posteriores concedem marcas específicas, e cada marca pertence a uma afinidade.

| Marca | Afinidade | Primeira manifestação | Evolução visual | Consequência de jogo |
| --- | --- | --- | --- | --- |
| Fragmento de Atena | Ordem | olho esquerdo dourado | linhas geométricas e ombro de mármore claro | ruptura/parry pesado |
| Fragmento de Hermes | Liberdade | símbolo na ponta da capa | tecido rasgado, vento e rastros dourados | dash e mobilidade |
| Fragmento de Ares | Ordem | veio rubro discreto na lâmina | espada rachada e armadura mais pesada | golpe carregado/risco |
| Fragmento de Hades | Memória | fumaça violeta na fissura da máscara | interior da capa estrelado, sombra acompanhante | revelação e invocação |
| Fragmento de Atlas | Ordem | poeira de pedra no ombro esquerdo | ombro mineral e postura mais firme | resistência/impacto |
| Fragmento de Cronos | Memória | uma placa de armadura envelhecida | metal em idades conflitantes e runas quebradas | lentidão/eco temporal |

## Conflito divino

O jogador não soma todas as marcas como bônus. Cada marca possui intensidade
de 0–3 e uma **dominante** visível. Ao fortalecer uma marca incompatível, a
camada anterior recua visualmente, mas não desaparece: deixa uma cicatriz.

Exemplo: Hermes dominante deixa a capa leve e fragmentada; Atlas ainda marca
um ombro de pedra. Isso cria protagonistas distintos sem exigir dezenas de
sprites completos nem invalidar a silhueta-base.

## Regras de produção

1. Começar por sobreposições estáticas de máscara/olho e VFX, nunca por uma
   folha inteira alternativa.
2. Criar uma marca por vez, com referências do próprio Viajante via Img2Img.
3. Validar transparência, âncora dos pés e leitura em 320×180.
4. Só então produzir versões animadas para as cinco ações essenciais.
5. Marcas de chefe precisam aparecer na arena, no drop e no personagem; não
   podem ser apenas um ícone de inventário.

## Meta da vertical slice

O final da demo mostra uma prévia do Vaso sendo ocupado pelo Fragmento do
Arauto: uma rachadura nova na máscara e um brilho breve na lâmina. Não é uma
transformação total; é a promessa de que o mesmo corpo continuará mudando.
