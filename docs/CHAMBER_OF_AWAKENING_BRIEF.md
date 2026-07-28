# Câmara do Despertar — ficha de reconstrução

## Função na vertical slice

É a abertura jogável de cinco minutos: ensina caminhar, pulo, primeiro corte e
escolha de Eco sem explicar a queda dos deuses em texto. A pergunta visual é:
**quem deixou um Vaso sem rosto sob a coroa de uma estátua decapitada?**

## Leitura em três planos (640×360)

1. **Distante — silêncio e escala:** céu de tempestade fraco, fachada de templo
   afundada e a cabeça/coroa colossal partida, em azul quase preto. Parallax
   lento; não recebe colisão.
2. **Médio — a ruína fala:** colunas quebradas, correntes pendentes e uma
   inscrição ilegível parcialmente iluminada. Um feixe ciano aponta para o
   altar, não uma seta de UI.
3. **Frente — decisão e navegação:** pedra escura modular, raízes, entulho
   baixo e plataformas que ensinam altura/queda sem parecerem blocos de editor.
   O altar acorrentado é o único brilho saturado inicial.

## Roteiro espacial

| Trecho | Ação ensinada | Informação ambiental | Recompensa |
| --- | --- | --- | --- |
| Vigília | caminhar e salto curto | máscara colossal rachada, espada gigante cravada | orientação por luz |
| Nave central | primeiro corte em selo frágil | correntes partem a arquitetura, não o Vaso | passagem aberta |
| Altar | interagir e escolher Eco | coroa na mão da estátua sem cabeça | Eco dominante + checkpoint |
| Saída | testar habilidade uma vez | o templo se abre para os Jardins Mortos | transição, não texto longo |

## Paleta e iluminação

- Base: azul-noite, ardósia, violeta apagado e mármore quase preto.
- Acentos: ciano para orientação/interação; ouro antigo apenas em fissuras,
  nunca em UI genérica.
- Fonte principal: altar ciano baixo e feixe lunar oblíquo. Bordas devem cair
  em sombra; névoa e cinza se movem sem ocultar hitboxes.

## Produção de assets

| Asset | Função | Origem preferida | Estado |
| --- | --- | --- | --- |
| Tiles lateral de pedra, bordas quebradas e musgo seco | solo/plataforma repetível | PixelLab `create_sidescroller_tileset` | gerar para `artifacts/`; não promover imagem com fundo opaco ou perspectiva de diorama |
| Altar acorrentado / raiz de checkpoint | landmark e escolha | asset atual + PixelLab/Retro somente se falhar leitura | revisar |
| Silhueta de estátua/coroa colossal | narrativa do plano médio | PixelLab objeto/Retro | gerar depois do tileset |
| Painel HUD discreto | apresentação, sem competir com a cena | PixelLab UI | gerar depois do contraste da sala |

Nada entra em `assets/` sem inspeção em 1×, transparência correta, licença/origem
registrada e teste no contexto da cena. A IA produz material; composição,
colisão, parallax e iluminação permanecem decisão manual.
