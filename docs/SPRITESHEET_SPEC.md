# Echoes of Divinity — contrato de animação ritual

Cada pose é produzida como PNG transparente de 64×64 e só entra no jogo após
composição local e revisão. Não promovemos folhas geradas cuja grade não seja
determinística.

| Estado | Frames | Intenção | Faixa atual |
| --- | ---: | --- | --- |
| Idle | 8 | Respiração, capa e ponta da espada com micro movimento | nova folha 8×1 |
| Caminhada | 8 | Passos deliberados; a espada determina o balanço do corpo | nova folha 8×1 |
| Corrida | 10 | Corpo inclinado e capa horizontal | nova folha 10×1 |
| Preparação de pulo | 3 | Agachar e carregar a espada | nova folha 3×1 |
| Subida | 3 | Joelhos dobrados e espada atrás | nova folha 3×1 |
| Queda | 3 | Pernas estendidas e capa descendo | nova folha 3×1 |
| Aterrissagem | 4 | Peso, espada no chão e poeira | nova folha 4×1 |
| Ataque 1 | 10 | 3 preparar, 3 arco/impacto, 4 recuperação | nova folha 10×1 |
| Dash (C) | existente | Preservado do sheet atual | linha atual de skill |
| Skill (Q) | existente | Preservada do sheet atual | linha atual de skill |

## Regras do motor

- A hitbox nasce no frame de impacto, nunca na preparação.
- `F` segue 190ms de preparação, 95ms de impacto e 235ms de recuperação.
- Dash e skill preservam os frames existentes até substituição deliberada.
- O personagem é ancorado pelo pé opaco do frame, não pela borda do PNG.
- Folhas novas serão montadas por script local a partir de poses aprovadas;
  Retro Diffusion é usado para criar as poses, não como editor automático de
  grades.
