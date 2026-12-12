# Visual Quality Standard — Echoes of Divinity

Fonte de verdade visual do projeto (2026-12-12). Todo asset novo e toda sala
devem passar por estas regras antes de entrar no jogo. Bíblia governa lore e
paleta; este documento governa hierarquia e composição.

## Princípio central

O jogo não precisa parecer mais elaborado. Precisa parecer mais intencional.
Hollow Knight ensina simplificação e silhueta para legibilidade; Blasphemous
ensina massas de luz/sombra e profundidade. Echoes combina os dois com
identidade própria (mitologia grega, mármore/bronze/ouro velho), sem tentar
reproduzir o nível de detalhe de Blasphemous.

## As três regras de plano

1. **Fundo**: menos contraste, detalhes agrupados, dessaturado e levemente
   desfocado. Movimento parallax 0.15. Nunca compete com o plano jogável.
2. **Plano jogável**: arquitetura e plataformas claramente identificáveis.
   Plataforma precisa de apoio visível (mísula, coluna, corrente) — nada flutua.
3. **Elementos importantes**: maior contraste reservado ao Vaso, inimigos,
   interativos e ameaças. Um acento quente por tela (orbe, velas, braseiro).

## Regras mensuráveis

- **Base mais escura que o topo**: razão de luminância base/topo entre
  0,43–0,55 (referências). Piso nunca é a forma mais clara da tela.
- **Piso unificado e escuro**, borda superior irregular (entulho, grama seca,
  pedras quebrando a linha reta), sombra de contato sob props e personagens.
- **Um elemento dominante por trecho de sala**; o resto recua em valor.
- **Família de escala de atores**: Vaso ~88px lógicos, humanoides ~96px.
  Props proporcionais à arquitetura; corrente com elos menores que o jogador.
- **Paleta Bíblia**: cinzas, bronze, mármore branco, ouro velho, roxo Eco,
  vermelho profundo, azul frio. Sem saturado/cartoon, sem ciano/neon.
  Ecos: Ordem dourado, Memória azul/turquesa, Liberdade roxo.
- **Densidade de pixel consistente** entre fundo, props e personagens;
  fundo pode ser mais fino, nunca mais grosso que o plano jogável.
- **Escada só onde o terreno sobe de verdade** (com colisão) e levando a
  algum lugar: recompensa, encontro ou rota. Escadaria pintada é cenário
  de fundo, nunca promessa de navegação.
- **HUD discreto**: pequeno, sem ornamentação competindo; título da sala
  some após alguns segundos; dica inferior só quando há ação disponível.
- **Luz com função**: cada fonte ilumina algo que importa; brilho excessivo
  (altar, sacerdote branco) rouba hierarquia e deve ser reduzido.

## Avaliação

Toda sala nova é avaliada em duas passadas: escala de cinza (valores,
hierarquia, massas) e cor (paleta, acento quente, disciplina de matiz).
Render real (tools/shot.gd) + playtest do Murilo decidem; headless não prova
sensação visual.

## Estado em 2026-12-12

- Scriptorium é o padrão da casa (verticalidade, identidade, hierarquia).
- Entrada: mural integrado ao nicho; ainda disputa de foco por trecho.
- Nave: excesso de informação; galeria alta deu rota vertical real.
- Piso escuro unificado, correntes menores, luz do altar reduzida,
  personagens espaçados, estantes recuadas — aplicados nesta data.

## Lição Blasphemous (screenshots Team17, 2026-12-12)

O ambiente é sujo e cheio de informação, mas harmonioso, porque:
- **Espaço negativo domina**: grandes vazios quase pretos ocupam metade da
  tela; o detalhe se concentra nas bordas da arquitetura, não em tudo.
- **Piso é uma faixa fina e escura** com a ornamentação na parte inferior
  (mísulas, franja), não uma superfície larga cheia de entulho por cima.
- **Um acento saturado por cena** (vitral vermelho, chama) sobre fundo
  dessaturado; o resto é massa escura.
- Personagem pequeno diante da arquitetura; inimigos/efeitos são o contraste.

Erro nosso a evitar: preencher cada pixel (parede + prop + entulho + corrente
no mesmo plano). Asset novo só entra se substituir algo ou contribuir sem
disputar com a tela; avaliar a composição em volta ANTES de gerar.
