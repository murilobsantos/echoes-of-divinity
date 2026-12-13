# Topologia e Ritmo da Demo — Mapa de Trabalho

Reestruturação aprovada por Murilo em 2026-12-12, a partir da proposta
`proposta_reestruturacao_topologia_echoes_of_divinity.md`. Corredor não é
preenchimento: cada trecho tem uma razão (ambientação, movimento, narrativa,
exploração ou antecipação). Se remover um corredor e nada mudar, ele não
precisava existir.

## Gramática de exploração

1. **Sala de interesse** — combate importante, NPC, checkpoint, descoberta.
2. **Corredor de exploração** — corrida, saltos, arquitetura, recompensa opcional.
3. **Trecho de travessia** — escadas, desníveis, correntes, pontes quebradas.
4. **Ponto de descoberta** — desvio curto, memória, relíquia, atalho.

Cada trecho tem vocabulário próprio de props; não espalhar o mesmo kit em
todos os corredores.

## Fluxo da primeira região (estado e destino)

| # | Espaço | Função | Estado |
|---|--------|--------|--------|
| 1 | Entrada da Catedral | despertar, mural, altar | pronta |
| 2 | Galeria Funerária (corredor Entrada→Nave) | corrida, arquitetura, desvio opcional | esqueleto pronto (parede ashlar), compor |
| 3 | Nave das Colunas | hub, Sentinela, galeria alta | pronta |
| 4 | Ponte Processional (corredor Nave→Scriptorium) | travessia, antecipação | a construir (substitui portal-teleporte) |
| 5 | Scriptorium da Ordem | descoberta, decisão do códice | pronta; atalho de volta à Entrada |
| 6 | Corredor Nave→Santuário | silêncio antes do chefe | a construir |
| 7 | Santuário do Último Arauto | chefe, Eco da Ordem | pronta |
| 8 | Limiar | contemplação pós-chefe | pronta |

Loops/atalhos: Scriptorium→Entrada (existe); Galeria Funerária↔Nave (a
desenhar quando a ponte existir).

## Meta de duração

20–35 min sem inflar: exploração 7–10, combates 6–9, travessias 3–5,
descobertas 3–5, chefe 3–6. Medir com playtester que não conhece o mapa.

## Regras herdadas

- Visual Quality Standard (`docs/VISUAL_QUALITY_STANDARD.md`) vale para
  corredores: espaço negativo, um foco por trecho, asset só substitui ou
  contribui sem disputar.
- Escada só onde o terreno sobe com colisão e leva a algum lugar — nos
  corredores, ela finalmente tem onde existir.
- Spawn nunca sob plataforma; gate nunca dentro da área de spawn.

## Critério de corredor (2026-12-12)

Produção de novos corredores pausada até um corredor funcionar como espaço
jogável. Ao atravessar, o jogador precisa perceber progressão — espacial,
narrativa, visual ou exploratória. Se a experiência se resume a "andei para
a direita até a próxima sala", ainda não chegamos lá. Corredor existente não
é progresso concluído; é espaço a avaliar. Objetivo: o mundo parecer que
merece ser explorado, não ficar maior.

Corredor-teste: Galeria Funerária. Beats a construir e validar em playtest:
1. Saída da Entrada: arquitetura conhecida recua, silêncio.
2. Meio: desvio opcional com recompensa (nicho/memória) fora do caminho reto.
3. Foco quente único (braseiro) como marco de metade do caminho.
4. Aproximação: a Nave se anuncia (luz, som, silhueta da Sentinela ao longe)
   antes do gate — antecipação, não corte seco.

## Linguagem visual dos corredores (pranchas 2026-12-12)

Referências em `docs/referencias/corredores-proposta-{1,2}.png`.
Sequência de ritmo: **1. Entrada — compressão** (passagem estreita, foco
próximo) → **2. Expansão — descoberta** (teto alto, visão do cenário) →
**3. Interrupção — interesse** (nicho, estátua, desvio opcional) →
**4. Antecipação — destino** (a próxima sala já aparece).
Três camadas sempre: segundo plano (arquitetura distante, atmosfera),
plano intermediário (nichos, estátuas, narrativa), primeiro plano
(colunas, entulho, enquadramento). Kits por tema: Galeria Funerária,
Ponte Processional, Arquivo, Ruínas — vocabulário próprio por trecho.
Luz como guia visual; variar escala e profundidade; sem repetição de
composição entre corredores.

## Escadaria da Galeria: pausada (2026-12-12)

Tentativas de escadaria monumental removidas após playtest: alinhamento
rampa/arte/piso não convergiu. Corredor volta a plano até pesquisa dedicada
de arquitetura real e implementação correta (rampa invisível alinhada ao
ângulo da arte, base no piso, patamar com continuidade, corrimão frontal).
