# Pesquisa: escadaria side-scroller (2026-12-12)

## Conclusão
Rampa invisível é a abordagem certa, mas exige três alinhamentos que
faltaram: ângulo limpo, colisão seguindo a superfície da arte exatamente,
e CharacterBody2D configurado para slopes.

## Regras
1. Ângulos limpos em pixel art: 45° (1:1) ou 26,6° (1:2). Outros ângulos
   geram linhas serrilhadas e desencontro pé/degrau.
2. Polígono de colisão desenhado seguindo a superfície dos degraus,
   não uma rampa genérica por baixo da arte.
3. Godot CharacterBody2D: floor_snap_length 4-8px (maior que o movimento
   por frame), floor_max_angle acima do ângulo da rampa, floor_stop_on_slope
   ligado, floor_constant_speed ligado para velocidade constante.
4. Base da escada no nível do piso, patamar no topo alinhado à porta,
   andar superior contínuo até o destino.
5. Corrimão frontal em camada acima do jogador; corpo atrás.
6. Arte em perfil puro 90°, sem superfície superior dos degraus.

## Plano de implementação
- Gerar arte com subida 1:2 (26,6°) travada no prompt, ou desenhar degraus
  por código com textura RD e medir o ângulo real antes de ligar.
- Medir o ângulo da arte gerada (regressão sobre a silhueta) e construir
  a rampa com o mesmo ângulo — nunca chutar.
- Configurar snap/ângulo no player e testar descida sem bounce.
- Renderizar e conferir composição inteira antes de sincronizar.
