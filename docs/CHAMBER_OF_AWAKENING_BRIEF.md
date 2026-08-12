# Câmara do Despertar — ficha de reconstrução

## Função na vertical slice

É a abertura jogável de cinco minutos: ensina caminhar, pulo, primeiro corte e
escolha de Eco sem explicar a queda dos deuses em texto. A pergunta visual é:
**quem deixou um Vaso sem rosto sob a coroa de uma estátua decapitada?**

## Leitura em três planos (640×360)

1. **Distante — silêncio e escala:** uma máscara colossal sem rosto está
   soterrada sob colunatas e uma coroa quebrada. A câmara é uma ilustração
   contínua, não cópias espelhadas; não recebe colisão.
2. **Médio — a ruína fala:** pedras partidas, raízes e correntes formam uma
   arquitetura enterrada. Um feixe âmbar suave atravessa o arco oriental e
   aponta a saída sem agir como uma seta de UI.
3. **Frente — decisão e navegação:** pedra modular, entulho baixo e marcas no
   próprio piso. Não há platôs avulsos: a abertura ensina no solo até a escolha
   do Eco. O relicário de mármore/raízes é o marco seguro, não um objeto neon.

## Roteiro espacial

| Trecho | Ação ensinada | Informação ambiental | Recompensa |
| --- | --- | --- | --- |
| Vigília | caminhar e salto curto | máscara colossal rachada, espada gigante cravada | orientação por luz |
| Nave central | primeiro corte em selo frágil | correntes partem a arquitetura, não o Vaso | passagem aberta |
| Altar | interagir e escolher Eco | coroa enterrada ao lado da máscara sem rosto | Eco dominante + checkpoint |
| Saída | testar habilidade uma vez | o templo se abre para os Jardins Mortos | transição, não texto longo |

## Paleta e iluminação

- Base: azul-noite, ardósia, bronze gasto e mármore quase preto.
- Acentos: ouro antigo apenas em fissuras, raízes e luz de saída; nunca em UI
  genérica nem em marcadores flutuantes.
- Fonte principal: feixe âmbar do arco oriental. Bordas caem em sombra; névoa
  e cinza se movem sem ocultar hitboxes.

## Produção de assets

| Asset | Função | Origem preferida | Estado |
| --- | --- | --- | --- |
| Piso funerário contínuo de mármore negro | solo horizontal sem ilhas | Retro Diffusion + correção de paleta no Godot | aprovado como `chamber-funerary-floor-v1.png`; tileset PixelLab roxo-verde rejeitado |
| Altar acorrentado / raiz de checkpoint | landmark e escolha | asset atual + PixelLab/Retro somente se falhar leitura | revisar |
| Câmara da máscara sem rosto | narrativa de escala e luz-guia | OpenAI Image Generation | aprovada em `assets/backgrounds/chamber-awakening-faceless-v1.png` |
| Mão colossal com coroa rompida | memória ambiental e recompensa | Retro Diffusion + shader de curadoria | aprovada como landmark interativo, sem halo de UI |
| Selo do juramento | primeiro corte, obstáculo e feedback físico | Retro Diffusion + `BreakableOathSeal` | aprovado; quebra por hitbox, persiste e deixa a passagem limpa |
| Limiar oriental quebrado | materializar a transição e receber a luz-guia | Retro Diffusion + shader de curadoria | aprovado como arco atravessável em `GardensExit`; o trigger não é mais invisível |
| Painel HUD discreto | apresentação, sem competir com a cena | PixelLab Pixflux | moldura aprovada; conteúdo permanece dinâmico |

Nada entra em `assets/` sem inspeção em 1×, transparência correta, licença/origem
registrada e teste no contexto da cena. A IA produz material; composição,
colisão, parallax e iluminação permanecem decisão manual.
