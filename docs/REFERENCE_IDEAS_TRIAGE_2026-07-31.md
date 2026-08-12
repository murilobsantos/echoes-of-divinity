# Triagem de ideias externas — 31/07/2026

Fonte: texto de análise que cruza a Bíblia de Echoes of Divinity com práticas
de Blasphemous e Godot 4. O conteúdo é referência editorial, não especificação
canônica. Toda recomendação abaixo foi comparada ao runtime atual.

## Promover agora

### Simetria de exploração entre Ecos

Memória já revela a parede falsa do Arquivo. Liberdade já muda a relação com o
vento no Limiar. Ordem ainda é predominantemente uma habilidade de combate.

Próximo protótipo aprovado: **Selo de Ordem**, uma arquitetura quebrada cuja
geometria é recomposta pelo Eco da Ordem. A superfície deve existir visualmente
em estado incompleto antes de ganhar colisão; outros Ecos mantêm uma rota
pública mais longa. Será conteúdo opcional, nunca bloqueio da campanha do slice.

### Hierarquia cromática por profundidade

- Distância: azul frio e cinza, contraste baixo.
- Faixa jogável: marfim, mármore e bronze, contraste de borda alto.
- Interação/ameaça: ouro antigo, roxo de Eco, ciano frio e vermelho profundo.

Esta regra complementa `LEVEL_DESIGN_METRICS.md` e deve orientar a revisão de
Jardins, Arquivo e Limiar. Não aplicar um filtro global que destrua valores já
curados nos fundos; corrigir por camada e por sala.

### Função explícita de sala

Adotar como pergunta de revisão, não como cronômetro literal: a cada segmento o
jogador deve encontrar mudança de leitura, decisão, ameaça, revelação, repouso
ou recompensa. Silêncio contemplativo continua válido quando constrói escala,
antecipação ou narrativa ambiental.

## Já implementado ou coberto

- Grade de graybox de 16 px, envelopes reais, buffer de 120 ms e coyote time:
  `LEVEL_DESIGN_METRICS.md` e `player.gd`.
- Introdução–conjunção–tensão: Pêndulos de Prometeu no Limiar.
- Responsabilidades separadas: atores reutilizáveis, hitboxes, timelines,
  câmera, grounding e armadilha possuem scripts/cenas próprios.
- Paleta dessaturada, monumentalidade, poeira e atmosferas móveis já existem
  nas cinco áreas; falta consistência de camadas, não presença indiscriminada.
- Marcas persistentes de Ordem, Memória e Liberdade preservam a mesma silhueta
  do Vaso.
- Entrada, telegraphs, fase dois, ruptura, derrota e recompensa do Último
  Arauto já possuem contratos e implementação autoral.

## Manter como pós-slice condicionado a profiling

- `RoomManager` genérico: extrair somente quando três salas realmente repetirem
  o mesmo ciclo de estado/câmera. Uma abstração precoce ocultaria diferenças de
  direção entre áreas.
- Object pooling para partículas e projéteis: implementar apenas se o profiler
  apontar churn, picos de frame ou garbage collection. As salas atuais usam
  poucos objetos e não justificam uma infraestrutura global.
- Migração ampla para `TileMapLayer`: útil para produção de áreas extensas, mas
  não deve desmontar agora cinco cenas autorais estáveis. O próximo tileset deve
  nascer modular; fundos pintados continuam como planos sem colisão.
- `CanvasModulate` global e luzes dinâmicas: testar por sala. Não impor sobre
  backgrounds que já possuem claro-escuro pintado e poderiam ficar ilegíveis.

## Rejeitar

- Dimensões 16×32, pulo de 48 px, alcance de 64 px e dash de 48 px: pertencem a
  outro controlador. O Vaso usa corpo físico 34×62, ápice teórico de 103 px,
  corrida 230 px/s e dash teórico de 101 px. Alterar isso invalidaria cenas,
  animações e contratos aprovados.
- Coyote time de 80 ms: o runtime usa 120 ms e o valor atual está coberto por
  teste. Não existe evidência de que 80 ms melhore controle ou identidade.
- Hitstop como apoio para pousar sobre inimigos: mistura feedback audiovisual
  com geometria e transforma um acerto em plataforma imprevisível. Hitstop
  permanece feedback de impacto, nunca requisito de navegação.
- Poeira via `GPUParticles2D` obrigatória em todas as telas: atmosfera deve
  responder à matéria da área. Arquivo pode usar tinta/pergaminho; Limiar usa
  vento; Santuário usa cinza. Repetir a mesma poeira reduz identidade.
- Retornar o Arauto ao conceito de minotauro: o asset antigo foi removido por
  não conversar com o projeto. O Arauto de mármore, bronze, fissuras ciano e
  machado ritual é a fonte canônica.
- Trocar a fase dois atual por plataformas móveis e linhas geométricas nesta
  etapa: aumenta simultaneamente carga visual, precisão e escopo da arena antes
  do playtest humano fechar o combate corporal existente.
