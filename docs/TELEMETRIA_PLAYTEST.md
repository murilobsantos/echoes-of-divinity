# Telemetria de playtest — schema 4

A telemetria existe para explicar onde o jogador encontrou atrito durante uma
sessão consentida. Ela não substitui observação, entrevista nem julgamento de
game feel. O arquivo responde perguntas factuais; o protocolo humano determina
se esses fatos representam problema e com qual severidade.

## Fronteira de privacidade

O runtime não coleta nome, conta, hostname, endereço, texto digitado, áudio,
imagem, identificador persistente nem caminho do usuário. O bloco `runtime`
contém somente versão do Godot, sistema operacional, renderer e viewport — os
quatro dados necessários para reproduzir crash, escala e desempenho. Eventos
usam IDs internos de sala, golpe, Eco, item e progressão.

Arquivos ficam apenas no computador local em `user://playtests/`. Não há envio
de rede. A gravação de tela e comentários só ocorre fora do jogo e exige o
consentimento descrito no protocolo humano.

## Resumo da sessão

| Campo | Pergunta que responde |
| --- | --- |
| `rooms` | Qual foi a sequência real de navegação e retorno? |
| `room_time_seconds` | Onde o jogador gastou tempo ou ficou preso? |
| `route_samples` / `distance_travelled` | Quais trajetos, retornos e concentrações ocorreram? |
| `hesitations` | Onde houve paradas livres superiores a 2,5 s? |
| `damage_taken` / `damage_by_attack` | Quanto dano ocorreu e qual golpe/hazard o causou? |
| `deaths` / `deaths_by_room` | Onde as tentativas terminaram? |
| `action_counts` | Quantos ataques, acertos, habilidades e fatos de progressão ocorreram? |
| `echo_uses` / `echo_hits` | O jogador usa cada Eco e consegue convertê-lo em contato? |
| `performance` | A sessão manteve frame pacing estável no hardware real? |
| `events` | Em qual ordem e instante cada fato relevante ocorreu? |

`damage_by_attack` acumula dano, não quantidade de contatos. O evento `damage`
preserva também tags semânticas e a fonte estável, permitindo distinguir
`herald_cleave`, `herald_charge`, `herald_rupture`, hazards e dano ambiental.

## Eventos instrumentados

- combate: `attack`, `attack_hit`, `ability_used`, `echo_hit`,
  `divine_manifestation_released`, `damage`, `death`;
- transformação: `vessel_stage_changed`;
- navegação: `room_entered`, `room_transition`, `checkpoint_saved`;
- progressão: `echo_selected`, `collectible_found`, `archive_decision`,
  `upgrade_purchased`, `relic_purchased`, `boss_defeated`;
- atrito espacial: `hesitation` e amostras de rota.

O Vaso publica ações comprometidas somente depois de o recurso ser gasto. Dano
detalhado nasce de `CombatHitRequest`; portanto o relatório não infere a causa
por proximidade, animação ou nome da sala. `GameState` publica fatos de domínio
por sinal e permanece independente do coletor.

## Frame pacing agregado

O schema 4 mede o intervalo real entre frames com relógio monotônico, sem ser
deformado por `Engine.time_scale` ou hitstop. Apenas gameplay após a entrada em
uma sala é contado. O arquivo preserva número de frames, média, pior intervalo e
contagens acima de 20, 33,3 e 50 ms — nunca uma lista de milhares de amostras.

Intervalos acima de 250 ms ficam fora da média e aparecem como interrupções.
Eles podem representar alt-tab, suspensão, breakpoint ou travamento; vídeo e
observação determinam a causa. As faixas são sinais de investigação, não uma
certificação automática de 60 FPS nem prova isolada de microtravamento.

## Robustez e limites

- uma sessão vazia não substitui `latest-session.json`;
- drivers visuais chamam `CaptureRuntimeGuard` antes de instanciar cenas
  públicas; telemetria desabilitada ignora inclusive chamadas diretas de sala,
  dano e morte, portanto captura de QA não se apresenta como jogador; o guard
  também falha cedo sem renderer real, antes de acessar textura de viewport;
- cada rodada recebe timestamp e serial, evitando colisão no mesmo milissegundo;
- escrita principal, pendente e backup usa `AtomicJsonStore`;
- rota é limitada a 3.600 amostras e eventos a 5.000;
- frame pacing é agregado em sete números de tamanho constante;
- contatos radiais continuam sendo eventos físicos individuais, enquanto o SFX
  possui debounce próprio; análise não confunde áudio agregado com hit real;
- tempo por sala é acumulado em precisão completa e arredondado somente na
  cópia persistida.

## Uso correto

Compare `ability_used` com `echo_hit`, mas não conclua automaticamente que uma
taxa baixa é defeito: o jogador pode usar mobilidade ou exploração. Cruze dano
por golpe, vídeo e resposta verbal para decidir se houve falha de leitura.
Nunca use média de três sessões para esconder um P0/P1 individual.

## Analisador local

O JSON não precisa ser interpretado manualmente. A ferramenta
`tools/analisar_playtest.py` valida os schemas 3/4, a ordem temporal, a soma dos
contadores e a allowlist de privacidade antes de produzir qualquer leitura de
comportamento. Sem argumentos, ela abre a última sessão do diretório padrão do
Godot:

```powershell
python .\tools\analisar_playtest.py

# Sessão arquivada e relatório Markdown para anexar às notas da rodada:
python .\tools\analisar_playtest.py `
  --arquivo "$env:APPDATA\Godot\app_userdata\Echoes of Divinity\playtests\session-<timestamp>-<serial>.json" `
  --saida ".\artifacts\playtests\rodada-01.md"

# Saída estruturada para outra ferramenta local:
python .\tools\analisar_playtest.py --json
```

O processo retorna `0` quando a integridade está válida, `2` quando o arquivo
não pode ser lido e `3` quando o contrato foi violado. Um relatório inválido
não exibe métricas comportamentais: primeiro recupere o `.backup` ou corrija a
instrumentação.

Os limiares são deliberadamente exploratórios. Concentração de tempo, morte ou
dano, baixo contato e hesitações criam **sinais para revisão humana**, não bugs
automáticos. Um Eco com zero contatos pode ter sido usado corretamente para
mobilidade; uma sala longa pode conter exploração voluntária. Cruze cada sinal
com gravação, rota e resposta verbal do jogador. A ausência de sinais também
não aprova game feel ou qualidade comercial.

Os cinco contratos da ferramenta rodam junto de `tools/validar_godot.ps1` e
cobrem extração de métricas, privacidade/schema, compatibilidade legada,
consistência cronológica e a interface de linha de comando.

O roteiro e os critérios de severidade estão em
[Protocolo de playtest humano](HUMAN_PLAYTEST_PROTOCOL.md).
