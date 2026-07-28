# Câmara de QA — checklist de aceite de combate

**Escopo:** Vaso, Hoplita Corrompido, Sentinela de Mármore e Último Arauto.
**Cena:** `res://godot/scenes/dev/combat_lab.tscn`.
**Regra:** uma caixa marcada só vale se for observada em execução; smoke tests
headless verificam carregamento, não peso, leitura ou sensação de jogo.

## Como executar

1. Abra `project.godot` no Godot 4.7.
2. Rode `combat_lab.tscn` com `F6` (ou defina-a temporariamente como cena
   principal). Não teste uma janela DEBUG já aberta: feche-a e execute de novo.
3. Registre versão/commit, resolução 640×360 e qualquer falha abaixo antes de
   promover uma sala ou asset.

## Vaso — presença, movimento e colisão

- [ ] Parado no chão e nas plataformas: os pés tocam a superfície; sombra,
  sprite e collider não sugerem flutuação.
- [ ] A/D: inicia, acelera e para sem deslize perceptível; olhar acompanha a
  direção e não espelha a arma de forma errada.
- [ ] Espaço: buffer, coyote time, subida e queda variável funcionam; o pouso
  tem poeira, compressão curta e não fica preso em `landing`.
- [ ] Shift: dash respeita direção, tem afterimage/poeira e termina em estado
  previsível, sem atravessar o chão.
- [ ] Após levar dano, o Vaso recupera controle, não fica invulnerável para
  sempre e não troca a silhueta/base do espadão.

## Espadão e Ecos — janela física, não distância global

- [ ] `F`: cada golpe do combo tem preparação visível, uma janela ativa e
  recovery; nenhum alvo recebe dano no startup ou no retorno.
- [ ] Um mesmo alvo recebe no máximo um dano por golpe; hit stop, faísca,
  recuo e impacto só ocorrem quando a hitbox toca um alvo válido.
- [ ] Ordem (`Q`): Ruptura só atinge à frente e mantém a arma única do Vaso.
- [ ] Memória (`Q`): Revelação atinge ao redor, sem resolver dano por distância
  em código de sala.
- [ ] Liberdade (`Q`): Eco Dash oferece mobilidade e não cria dano invisível.
- [ ] Trocar/usar Eco não duplica espada, sprite, aura permanente nem hitbox.

## Inimigos — leitura, peso e encerramento

- [ ] Hoplita patrulha/aborda, telegrafa a lança, acerta somente na janela
  ativa, recebe stagger e conclui morte antes de remover corpo/colisor.
- [ ] Sentinela tem preparação longa, base ancorada, soco físico e dissipação
  que remove colisão; não deixa corpo invisível na arena.
- [ ] Arauto olha para o Vaso, não anda/ataca de costas, mantém os pés no
  chão e não tem barra/nome duplicados.
- [ ] Arauto fase 1: cleave possui startup, active e recovery legíveis.
- [ ] Arauto fase 2: ruptura é reconhecível e alterna cleave/investida; a
  investida força reposicionamento, não é apenas aumento de velocidade.
- [ ] Morte de qualquer ator não congela a cena, não deixa timer/Area2D ativo
  e não produz erro no Output.

## HUD, câmera, áudio e robustez

- [ ] HUD permanece no viewport, não acompanha a câmera e atualiza Eco,
  Essência, Vigor e prompt sem scripts locais das salas manipularem labels.
- [ ] Look-ahead acompanha só a direção necessária; impactos são curtos,
  determinísticos e não deslocam a câmera permanentemente.
- [ ] SFX de ataque/impacto não dispara em loop; silêncio, música e efeitos de
  chefe preservam leitura de combate.
- [ ] Repetir 10 ataques, 10 dashes, 5 danos e 3 mortes não gera erros nem
  degradação visual perceptível.

## Critério de promoção

O encontro só sai da Câmara de QA quando todas as linhas relevantes estiverem
marcadas, o Output estiver limpo de erros de runtime e houver uma captura curta
registrada no PR/commit. Falhas de pivô, dano fora da janela, asset desconexo ou
HUD móvel bloqueiam a promoção mesmo que a cena abra.
