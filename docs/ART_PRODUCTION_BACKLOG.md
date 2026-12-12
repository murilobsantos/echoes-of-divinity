# Backlog de arte própria — Echoes of Divinity

## Regra de direção

O vertical slice precisa parecer o primeiro capítulo de um mundo maior, não uma
coleção de referências. Arte pronta licenciada acelera fundação, colisores,
efeitos genéricos e som; arte que define mitologia, chefes, NPCs e relíquias
precisa ser própria. Sempre revisar em escala real, com transparência, ponto de
apoio no chão e paleta antes de promover para `assets/`.

Paleta-base (fonte de verdade: Bíblia): cinzas, bronze, mármore branco, ouro velho,
roxo Eco, vermelho profundo, azul frio; sem cores saturadas/cartoon, sem ciano/neon.
Ecos: Ordem = dourado; Memória = azul/turquesa; Liberdade = roxo. Vermelho e
laranja são reservados a ameaça, impacto do Arauto e fogo hostil.

## Prioridade A — entra na vertical slice

| Entrega | Função de jogo | Rota | Primeiro corte aceitável |
| --- | --- | --- | --- |
| Viajante, variantes de Eco | A forma do jogador comunica a escolha dominante. | **IA (PixelLab Img2Img)** sobre a forma aprovada; edição manual de paleta e VFX. | Idle, caminhada, ataque, pulo e dash coerentes para uma afinidade por vez. |
| O Último Arauto | Chefe final: cadáver ritualístico, touro, correntes e armadura quebrada. | **itch.io** para base licenciada já integrada; **IA** apenas para arena, efeitos e possível releitura visual. | Idle, passo, telegrafia, golpe, dano/morte e UI sem texto embutido. |
| Hoplita Corrompido | Primeiro inimigo exclusivo recorrente; ensina bloqueio/contra-ataque. | **IA (PixelLab)** para a silhueta e caminhada; próxima recarga deve gerar ataque de lança e dano a partir da mesma base. | Patrulha aprovada em artefato; ataque de lança, dano e morte ainda bloqueiam a promoção. |
| Estátua Viva | Inimigo lento de peso; reforça ruínas divinas. | **IA** para conceito/sprite ou criação manual de 4–6 frames. | Dorme, desperta, golpe de braço e quebra. |
| Criança dos Ecos | NPC curto que introduz escolha sem exposição longa. | **IA** para retrato/sprite; caixa de diálogo manual. | Idle, olhar e uma pose de apontar para altar. |
| Fragmento do Arauto | Recompensa e escolha pós-chefe; centro do gancho dos Ecos. | **IA** para relíquia isolada com transparência. | 1 sprite, brilho e três variações de cor por escolha. |
| Limiar da Liberdade | Sala de transição com lua, vento e ruína; já ganhou a camada neutra licenciada. | **itch.io** para base neutra; **IA** para colunas/estátua sem iconografia cristã. | Parallax, névoa, duas props e um ponto de luz que guie o portal. |

### Promoção recomendada: Sentinela de Mármore

O pack **Mecha-stone Golem 0.1** substitui a necessidade de gerar essa criatura
do zero. A direção é convertê-lo em uma sentinela de mármore rachado, com núcleo
de Eco ciano e detalhes de bronze — não um robô. A primeira implementação deve
ser um encontro de passagem nos Jardins Mortos, não outro chefe: vida alta,
avanço lento, telegrafia longa, um golpe de chão e janela de punição.

O Executioner e o Samurai entram apenas como folhas de animação de referência:
o primeiro define a proporção startup/active/recovery do Arauto; o segundo
define o espaçamento de quadros do ataque do Vaso. O Flying Demon orienta uma
Harpia de Mármore/Eco Aéreo posterior, depois que o vertical slice tiver o
combate terrestre estável.

## Prioridade B — pós-demo, mas deve orientar o mundo

| Entrega | Papel narrativo | Rota recomendada |
| --- | --- | --- |
| Biblioteca dos Ecos + Guardião | Hub de memórias, builds e lore ambiental. | IA para arquitetura colossal e NPC; manual para UI/interação. |
| Jardim das Moiras + Sacerdotisa sem rosto | Região de destino e escolhas irreversíveis. | IA para cenário e personagem; itch.io apenas para vegetação base. |
| Forja Divina + Ferreiro | Evolução de arma e materiais. | IA para forja/ferreiro; manual para menu e economia. |
| Oráculo Cego | Chefe de leitura e rastreamento por som. | IA Img2Img para design e poses; efeitos manuais. |
| Colosso de Atlas / Eco de Zeus / Atena Caída | Chefes de capítulos posteriores, não conteúdo de MVP. | IA para conceito e blocagem; animação final manual/assistida. |
| Relíquias: lança de Atena, corrente de Cronos, coroa de Hades, coração de Prometeu | Expansão de build e rotas. | IA para ícones isolados; manual para regras e descrição. |

## Pipeline obrigatório para qualquer item gerado

1. Conceito pequeno, paleta e silhueta antes de gerar animação.
2. Img2Img com referência aprovada, `denoising_strength` aproximado de `0.65` e
   instrução explícita de paleta escura/ciano/violeta quando a ferramenta permitir.
3. Remoção de fundo em props; validar alpha e base dos pés em sprites.
4. Recortar frames, nomear por ação e medir hitbox separada da arte.
5. Só então integrar no `renderer`, em uma sala de teste, com colisão, z-order,
   impacto, som e leitura a 320×180/escala de jogo.

## Lote PixelLab — 28/07/2026

Foram consumidas **40/40 gerações** como biblioteca de pré-produção. Os PNGs
ficam deliberadamente em `artifacts/`, fora do runtime e do commit de jogo, até
passarem pelo pipeline acima. O único ativo promovido deste lote é o **Hoplita
Corrompido**: idle, caminhada, investida de lança e dano estão em
`assets/sprites/hoplite/` e já possuem encontro no Arquivo da Memória.

O lote contém: Atlas, Eco de Zeus, Atena Caída, Oráculo Cego, Hermes Partido e
Titã de Cinzas; cinco NPCs; as cinco relíquias prioritárias; quatro inimigos;
sete cenários/props; moldura de HUD, dois VFX e três espíritos de Eco. A morte
do Hoplita foi rejeitada visualmente, portanto não foi promovida.

## Polimento de movimento e Jardins — 28/07/2026

O Vaso recebeu um segundo passe de animação assistida por PixelLab: idle de
respiração e caminhada de nove frames foram promovidos, pois mantêm a mesma
máscara, capa e espada. A tentativa de ataque foi mantida fora do runtime: a
recuperação perdeu a silhueta e não justifica substituir a folha curada.

O saldo Retro Diffusion foi usado para estudar ambiente, plataforma, altar,
VFX e poses. A inspeção em cena reprovou também ruínas lunares, altar e kit de
plataforma: alpha, escala e composição não sobreviveram ao contexto jogável.
A regra agora é explícita: uma geração só passa após teste dentro da sala, em
movimento e com HUD. Personagem estranho, cenário dentro de VFX, perspectiva
top-down, paleta errada, fundo sólido ou vazio de composição significam
referência, não asset de produção.

## O Último Arauto — bíblia de duas fases

Os conceitos de fase um e dois foram produzidos como **referência de direção**
em `artifacts/retro-diffusion/`; eles não entram diretamente no jogo. A geração
automática preserva a paleta e a tragédia do personagem, mas não garante a
âncora dos pés, o enquadramento ou os 12 frames que o combate já usa.

| Fase | Leitura | Arte de produção exigida |
| --- | --- | --- |
| I — Guardião | General ritualístico controlado; bronze, mármore, ouro gasto, pano carmesim e um chifre partido. | Releitura Img2Img de `idle_1..12`, `walk_1..12` e `atk_1_1..12`, mantendo 288×160, pivô e silhueta da base licenciada. |
| II — Prisão rompida | As correntes caem; as fissuras deixam ouro e violeta escapar. Continua reconhecivelmente o mesmo minotauro, não outro personagem. | Mesmo conjunto e mesmas âncoras da fase I; pedra solta, energia violeta e núcleo do machado devem ser mudanças locais, nunca um PNG inteiro sobreposto. |

Para cada frame, usar a arte correspondente do Mino v1.1 como `input_image`,
paleta `bronze/mármore/carmesim/ouro/violeta`, `denoising_strength` próximo de
`0.65`, fundo removido e revisão manual de alpha. Só promover após um contact
sheet comprovar que a animação não gira, troca de lado ou flutua.

O script local já normaliza a referência para PNG RGB em base64 puro e usa o
parâmetro `strength` do contrato Img2Img. A remoção de fundo deve acontecer em
pós-processamento: o campo `remove_bg` anexado à inferência atual causa falha
do provedor e não deve ser reintroduzido.

## Não promover diretamente

- cruzes, capelas ou lápides com simbologia cristã: úteis como composição,
  mas exigem releitura para estátuas decapitadas, estelas, raízes e arquitetura
  helênica em ruínas;
- VFX rosa/laranja do pack livre como efeito genérico do jogador: use-os como
  referência para o Arauto ou recolora para a afinidade ativa;
- chefes humanoides genéricos: cada chefe deve misturar mito, arquitetura,
  matéria orgânica e um conceito divino quebrado.
