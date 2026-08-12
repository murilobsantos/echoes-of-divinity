# Manifestação Divina — contrato de produção

A Manifestação é o clímax jogável do Estágio 2. O Santuário a libera durante a
transição do Último Arauto; a Câmara de Combate permanece como bancada de QA.
O GIF original continua sendo referência de ritmo e escala, nunca uma folha
inteira renderizada sobre o Vaso.

## Contrato de gameplay

- Entrada padrão: **T/clique do analógico direito**. A ação está na página de
  controles, aceita remapeamento e todos os prompts usam o glifo corrente.
- Gate: somente **Estágio 2** e depois do desbloqueio explícito da sala; ataque,
  dano, dash, bloqueio de controles ou outra conjuração impedem a entrada.
- Custo: **20 Vigor**. O custo representa toda a barra inicial, embora upgrades
  possam deixar recurso residual; a habilidade não promete esvaziar todo máximo
  futuro.
- Atuação: **0,92 s**, com impacto em **0,52 s** e janela ativa de **0,20 s**.
- Dano: **8**, uma vez por alvo.
- Colisão: `DivineManifestationHitbox`, círculo dedicado de **140 px** centrado
  no núcleo corporal. O limite acompanha o raio máximo do VFX e não modifica a
  hitbox de Memória nem a cápsula física do Vaso.
- Identidade sistêmica: o contato publica `Divindade`; não aplica marca de
  Memória, pressão de Ordem ou outro efeito herdado por compartilhamento.
- Interrupção: dano, morte e bloqueio cancelam a janela física e seu relógio no
  mesmo frame.

## Apresentação

- Silhueta: oito quadros autorais de `stage_2_rite`, sem sprite legado.
- VFX: orçamento rígido de **18 raios e 2 anéis**, vida inferior a 0,5 s e
  extensão visual alinhada ao raio de colisão.
- Câmera: impacto 9 tanto no Santuário quanto na Câmara de Combate, passando
  pelo controle de intensidade/redução sensorial do `CameraDirector`.
- Evento: `divine_manifestation_released` permite áudio e direção de câmera sem
  acoplar a habilidade a uma sala específica.

## Gate humano pendente

O contrato técnico está promovido e coberto por runtime. O playtest ainda deve
provar que gastar 20 Vigor cria uma decisão melhor que dashes ou Ecos, que o
clarão não oculta o contra-ataque do Arauto e que dano/alcance não pulam uma
fase inteira. Ajustes sensoriais e numéricos dependem dessa observação.
