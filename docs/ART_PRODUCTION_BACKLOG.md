# Backlog de arte própria — Echoes of Divinity

## Regra de direção

O vertical slice precisa parecer o primeiro capítulo de um mundo maior, não uma
coleção de referências. Arte pronta licenciada acelera fundação, colisores,
efeitos genéricos e som; arte que define mitologia, chefes, NPCs e relíquias
precisa ser própria. Sempre revisar em escala real, com transparência, ponto de
apoio no chão e paleta antes de promover para `assets/`.

Paleta-base: sombras violeta/azul-petróleo; chama e Eco em ciano; Ordem em ouro
envelhecido; Memória em índigo/runa; Liberdade em ciano elétrico. Vermelho e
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

## Não promover diretamente

- cruzes, capelas ou lápides com simbologia cristã: úteis como composição,
  mas exigem releitura para estátuas decapitadas, estelas, raízes e arquitetura
  helênica em ruínas;
- VFX rosa/laranja do pack livre como efeito genérico do jogador: use-os como
  referência para o Arauto ou recolora para a afinidade ativa;
- chefes humanoides genéricos: cada chefe deve misturar mito, arquitetura,
  matéria orgânica e um conceito divino quebrado.
