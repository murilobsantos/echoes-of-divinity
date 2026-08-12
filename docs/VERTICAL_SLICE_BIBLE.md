# Echoes of Divinity — Bíblia da Vertical Slice

## Objetivo

Entregar uma demo de **25–40 minutos** que pareça o primeiro capítulo de um
metroidvania premium: movimento preciso, combate ritualístico pesado, narrativa
ambiental e uma escolha de Eco que modifica forma de jogar e ser percebido.

Não é uma tentativa de produzir um jogo completo. Cada sala deve comprovar uma
qualidade que a versão final poderá escalar.

## Gancho: Ecos Divinos

O protagonista não ganha níveis convencionais. Inimigos especiais, altares e
chefes deixam Ecos. O jogador só pode manter **um Eco dominante** equipado na
vertical slice; as escolhas são persistentes na sessão e têm leitura visual,
mecânica e narrativa.

| Eco | Filosofia | Alteração de jogo | Leitura visual |
| --- | --- | --- | --- |
| Ordem | Dominar o vazio | golpe carregado/ruptura: lento, largo e devastador | ouro antigo, runas simétricas, forro carmesim |
| Memória | Preservar o que caiu | revela selos, memórias e atalhos ilusórios | violeta rúnico, inscrições suspensas |
| Liberdade | Recusar correntes | Eco Dash e rotas de mobilidade | ciano, fragmentos e capa mais solta |

O Eco dominante muda pequenos diálogos, portas de afinidade e VFX de espada.
Sua leitura visual segue a regra do **Vaso Divino**: marcas cumulativas em
máscara, olho, capa, lâmina e armadura; nunca uma troca total de roupa ou uma
segunda arma. Veja [`DIVINE_VESSEL_BIBLE.md`](DIVINE_VESSEL_BIBLE.md).

## Estrutura da demo

1. **Câmara do Despertar — 5 min**
   Movimento, pulo, primeiro corte, altar inicial e uma inscrição sem explicação
   direta: uma estátua decapitada segura a própria coroa.
2. **Passagem da Guerra — 7 min**
   Sentinela de Pedra, primeiro Eco de combate, porta que responde à afinidade e
   atalho de retorno aberto após a vitória.
3. **Arquivo da Memória — 6 min**
   Sala vertical, parede falsa e memória ambiental. Memória revela selo; demais
   Ecos encontram uma rota física alternativa.
4. **Limiar da Liberdade — 7 min**
   Dash, pontes partidas, vento e risco de queda. Uma sala opcional entrega um
   fragmento cosmético/colecionável, não poder obrigatório.
5. **Santuário Final — 8–12 min**
   Silêncio, altar quebrado e **O Último Arauto**. A saída é a tela final curta,
   não uma explicação de lore.

## Padrão obrigatório de combate

Todo golpe do jogador e inimigo tem startup legível, active frames, recovery,
desaceleração, hit stop, leve tremor de câmera, flash, faíscas, poeira e
knockback. O dano só ocorre nos active frames. A animação define o timing; não
o contrário.

O espadão do protagonista é ritualístico: preparação longa, arco amplo e retorno
pesado. A Ordem amplia o compromisso; Memória deixa traço rúnico; Liberdade
favorece deslocamentos curtos. Nenhuma afinidade transforma o personagem num
espadachim acrobático genérico.

## Chefe da demo — O Último Arauto

Um minotauro funerário não é "um monstro aleatório": é o carcereiro do último
altar, com ouro rachado preso aos chifres e correntes que arrastam fragmentos de
templo. A família autoral promovida traduz essa ideia como um executor de
mármore/bronze, laurel quebrado, pano ritual e arma sagrada única; cada verbo
do encontro possui sequência própria.

- **Arena:** nave destruída, estátua colossal sem rosto, chão rachado e chamas
  azuis nas extremidades. Sem plataformas decorativas inúteis.
- **Fase 1:** aproximação pesada, golpe de machado/arma com telegraph longo e
  investida curta.
- **Fase 2 (50%):** correntes se rompem, crateras ficam acesas, janela de
  recovery menor e o Eco dominante altera uma reação visual do chefe.
- **Drop:** Fragmento do Arauto; libera a primeira transformação temporária
  apenas como teaser no encerramento, não como sistema inteiro da demo.

## Pipeline de produção

| Necessidade | Estratégia preferida | Critério de promoção |
| --- | --- | --- |
| Protagonista e variantes de Eco | PixelLab `create_character_state`, depois animações herdadas/geradas | mesma silhueta, armas e face; revisão manual de idle/walk/attack |
| VFX, props únicos, luz e fundos | geração autoral (Retro Diffusion, PixelLab ou OpenAI Image Generation) | transparência limpa quando necessária, sem texto, paleta limitada e leitura em cena |
| Tile modular, partículas genéricas, sons e música | itch.io licenciado | licença registrada em `ATTRIBUTIONS.md`, compatibilidade lateral e baixa repetição |
| Timing, hitboxes, câmera, HUD e composição | criação manual em Godot/GDScript | contratos físicos, smoke tests, captura e playtest; não delegar física a geração visual |

## Regra de qualidade

Nenhum asset é promovido automaticamente. Cada geração vai primeiro para
`artifacts/`, é inspecionada no contexto do jogo e só então entra em `assets/`.
Uma sala só entra quando tem função de navegação, combate, narrativa ambiental
ou recompensa; corredores vazios são proibidos.
