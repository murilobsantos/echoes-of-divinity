# Câmara de QA — checklist de aceite de combate

**Escopo:** Vaso, Hoplita Corrompido, Sentinela de Mármore, Oráculo Cego,
Harpia de Mármore, Portador de Estela e Último Arauto.
**Cena:** `res://godot/scenes/dev/combat_lab.tscn`.
**Regra:** uma caixa marcada só vale se for observada em execução; smoke tests
headless verificam carregamento, não peso, leitura ou sensação de jogo.

## Evidência automática de pré-playtest — atualizada em 11/08/2026

O gate objetivo abaixo está aprovado e reduz o playtest ao que realmente exige
percepção humana:

- suíte integral em 12/08/2026: **5/5 contratos Python**, **23/23 contratos
  Godot** e **7/7 smokes aprovados** em execução sequencial, evitando disputa
  do cache/importador do Godot;

- `combat_contract_test.gd`: timeline, invulnerabilidade, morte e um acerto
  físico por alvo; também prova resolução distinta de hit/parry/ignored e
  preservação de ID, tags e direção do ataque; interrupções encerram a Area2D e
  seu relógio interno no mesmo frame, sem consulta física órfã; startup zero
  não perde a janela ativa e conclusão não republica eventos; a repetição de
  Memória aguarda proteções transitórias, confirma uma única entrega e expira
  sem feedback falso quando o alvo permanece indisponível;
- `player_runtime_test.gd`: poses aéreas distintas, estados, dano, dash,
  consumo de Vigor e marcas/recursos dos três Ecos; a Manifestação possui
  círculo próprio de 140 px, um impacto de 8, evento `Divindade`, não herda a
  marca de Memória e encerra dano sob interrupção; salto aceita chão/pouso e a
  recuperação já inofensiva do ataque, mas não atravessa startup, active,
  hitstun ou dash, limpando todos os resíduos ofensivos ao cancelar;
- `accessibility_contract_test.gd`: os oito verbos públicos, inclusive a
  Manifestação, possuem glifo adaptativo e remapeamento; tokens semânticos
  eliminam `E/B`, `F/X` e `Q/Y` fixos das salas públicas, atualizam HUD, mapa e
  controles ao alternar dispositivo e ignoram drift analógico; teclado e botão
  de gamepad persistem juntos, com leitura retrocompatível do formato legado;
- `last_herald_contract_test.gd`: três ataques, fase dois, morte imóvel após o
  colisor ser desarmado, sombra coerente com o colapso, quadro de contato dentro
  da fase ativa e stagger merecido durante um golpe comprometido, aplicado após
  recovery; a marca de Memória que vence durante a cartela permanece pendente
  e resolve uma única vez após a fase aceitar dano; também executa a transição
  pública do Santuário e prova separação entre execução/contato, reação de
  câmera apenas ao dano real, enquadramento simultâneo das duas silhuetas, HUDs
  sem sobreposição, arena fraturada, Estágio 2, devolução de controle, prompt
  adaptativo, habilitação e
  impacto de câmera da Manifestação;
- `enemy_archetypes_test.gd`: interrupção limpa, frente/costas, hitbox de
  mergulho, trajetória corporal travada e tell com a distância física exata,
  projétil autoral alinhado ao eixo visual do sigilo, apoio físico e
  dissipação sincronizada de corpo e
  sombra para Hoplita/Sentinela, desarme de colisão na morte e fissura ritual da
  Estela sincronizada ao startup, sem placa de graybox; atravessar o Portador
  durante o tell não vira corpo/fissura/hitbox no último instante; a Sentinela separa o
  peso do soco no ar do contato que realmente reduz vida;
- `actor_frame_animator_test.gd`: slots de arte opcionais preservam a pose
  aprovada; 19 sequências corporais curadas de Oráculo, Harpia e Portador validam
  contagem, duração, canvas e alpha; eventos, conclusão e execução única com
  retorno não reiniciam a IA;
- `combat_lab_contract_test.gd`: a Câmara interna instancia em sequência os
  seis inimigos e o Vaso, mantém piso/câmera até a última estação e expõe
  Estágio 2, Manifestação e Arauto ativo sem depender das salas públicas;
- `level_design_metrics_test.gd`: salas modulares sem réguas de colisão claras,
  com suportes, baseline, look-ahead e impacto de câmera compartilhados; quatro
  vistas abertas exigem cornija, leito e fundação na linha física, enquanto as
  três com primeiro plano pintado proíbem piso duplicado;
- `vertical_slice_flow_test.gd`: cinco cenas e transições de ida/volta;
- `scene_transition_test.gd`: carregamento threaded, cobertura, exclusão mútua
  e troca atômica sem veil residual;
- `persistence_input_contract_test.gd`: migração defensiva, promoção atômica e
  recuperação da última cópia válida após JSON truncado;
- `playtest_telemetry_test.gd`: schema 4 correlaciona rota/tempo por sala,
  intenção e contato ofensivo, habilidade, dano por fonte, morte e progressão;
  frame pacing usa relógio real e separa suspensão acima de 250 ms da média;
  também prova privacidade, arquivo individual, proteção da última sessão
  contra boot vazio e isolamento de todos os drivers de captura; o runner
  genérico limita drivers à suíte de QA e permite executá-los pela CLI; a prova
  em GPU gerou 14 imagens sem alterar o hash da última sessão;
- `tools/tests/test_analisar_playtest.py`: cinco contratos validam schemas 3/4,
  compatibilidade legada, bloqueio de campos sensíveis/runtime fora da allowlist,
  coerência cronológica, faixas de desempenho e geração determinística de
  Markdown/JSON; os sinais impressos permanecem hipóteses para o observador,
  não veredictos de design;
- `presentation_audio_contract_test.gd`: HUD compacto, contato visual e rastro
  de dano sem atraso do valor autoritativo; cura sincroniza as duas camadas;
- `anchor_spawn_runtime_test.gd` e `grounding_contract_test.gd`: entradas de
  runtime, pés, props e superfícies pintadas compartilham a mesma baseline;
  saves v5 são migrados pelo contrato de persistência para o formato v6 sem
  preservar quedas iniciais;
- smoke tests: menu, cinco áreas e Câmara de QA carregam **7/7 sem erro**;
- `executar_playtest.ps1 -SomentePreparar`: build, hash e diretório local de
  evidência são resolvidos sem abrir o jogo ou alterar saves; um probe headless
  confirmou que o `APPDATA` temporário cria `user://` isolado, preserva a sessão
  real e é removido após o processo;
- `validar_godot.ps1`: testes, smokes e o executável exportado também usam um
  perfil descartável. Apenas o editor recebe o perfil real durante a exportação
  para localizar os templates instalados; a build nunca recebe esse acesso;
- build: `build/windows/EchoesOfDivinity.exe` (129.797.448 bytes; SHA-256
  `921AB4DCDCCB7AE32E9B78C9941198C7B03A26DE33C64741333A20CD6B29E1F2`)
  exportada e encerrada pelo teste sem interface com código 0 em 12/08/2026; a pasta contém
  somente esse executável e exclui também os laboratórios internos de QA.

Esses resultados não marcam automaticamente as caixas subjetivas abaixo.
Peso, leitura, conforto de câmera, mix e balanceamento continuam sendo
responsabilidade do playtest humano.

## Como executar

1. Abra `project.godot` no Godot 4.7.
2. Rode `combat_lab.tscn` com `F6` (ou defina-a temporariamente como cena
   principal). Não teste uma janela DEBUG já aberta: feche-a e execute de novo.
3. Percorra da esquerda para a direita: Hoplita, Sentinela, Arauto, Oráculo,
   Harpia e Portador. Os intervalos mantêm cada aquisição fora do alcance da
   estação anterior; recarregue a cena para restaurar todos os atores.
4. Registre versão/commit, resolução 640×360 e qualquer falha abaixo antes de
   promover uma sala ou asset.

`capture_combat_lab_extended.tscn` teleporta o Vaso para a ala nova e grava uma
captura de GPU em `tmp/audit-captures/`; ela verifica composição/presença, não
substitui o percurso manual nem marca as caixas abaixo.

Para repetir a auditoria das sete salas modulares em GPU real:

```powershell
godot --path . --script res://godot/tests/capture_runner.gd -- `
  --driver=res://godot/tests/capture_expanded_rooms.gd
```

## Vaso — presença, movimento e colisão

- [ ] Parado no chão e nas plataformas: os pés tocam a superfície; sombra,
  sprite e collider não sugerem flutuação.
- [ ] A/D: inicia, acelera e para sem deslize perceptível; olhar acompanha a
  direção e não espelha a arma de forma errada.
- [ ] Espaço: buffer, coyote time, subida e queda variável funcionam; o pouso
  tem poeira, compressão curta e não fica preso em `landing`. Salto digitado na
  recuperação do ataque responde, mas não cancela preparação, contato, dano
  recebido ou dash.
- [ ] Shift: dash respeita direção, tem afterimage/poeira e termina em estado
  previsível, sem atravessar o chão.
- [ ] Após levar dano, o Vaso recupera controle, não fica invulnerável para
  sempre e não troca a silhueta/base do espadão.
- [ ] Entrar, retornar ou renascer em qualquer sala começa com os pés na
  superfície visível, sem queda de acomodação ou sobreposição com altar.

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
- [ ] Vaso e Arauto não deixam a faixa pintada pelas laterais; após morrer, a
  nova tentativa restaura vida, fase, ruínas e sequência do chefe.
- [ ] Arauto fase 1: cleave possui startup, active e recovery legíveis.
- [ ] Arauto fase 2: ruptura é reconhecível e alterna cleave/investida; a
  investida força reposicionamento, não é apenas aumento de velocidade.
- [ ] Arco, rastro e selo pixelados aparecem no primeiro frame ativo e somem
  sem cobrir recovery; direção e largura coincidem com a área anunciada.
- [ ] Morte de qualquer ator não congela a cena, não deixa timer/Area2D ativo
  e não produz erro no Output.

## HUD, câmera, áudio e robustez

- [ ] HUD permanece no viewport, não acompanha a câmera e atualiza Eco,
  Essência, Vigor e prompt sem scripts locais das salas manipularem labels.
- [ ] Ao receber dano, Essência cai imediatamente e o rastro mostra a perda sem
  mascarar a borda; cura sincroniza as camadas. A barra do Arauto faz o mesmo.
- [ ] Look-ahead acompanha só a direção necessária; impactos são curtos,
  determinísticos e não deslocam a câmera permanentemente.
- [ ] SFX de ataque/impacto não dispara em loop; silêncio, música e efeitos de
  chefe preservam leitura de combate.
- [ ] Repetir 10 ataques, 10 dashes, 5 danos e 3 mortes não gera erros nem
  degradação visual perceptível.
- [ ] Morrer em sala âncora ou modular retorna ao último checkpoint e restaura
  inimigos, hazards e timers; nenhum Vaso morto permanece preso na sala.
- [ ] Comungar no altar restaura Essência/Vigor, salva posição e faz a morte no
  Arauto retornar ao Adro, sem travessia longa ou altar suspenso.

## Critério de promoção

O encontro só sai da Câmara de QA quando todas as linhas relevantes estiverem
marcadas, o Output estiver limpo de erros de runtime e houver uma captura curta
registrada no PR/commit. Falhas de pivô, dano fora da janela, asset desconexo ou
HUD móvel bloqueiam a promoção mesmo que a cena abra.
