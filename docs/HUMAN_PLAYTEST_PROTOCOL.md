# Protocolo de playtest humano — vertical slice

Este teste valida o que automação não mede: leitura, prazer, ritmo, identidade e
vontade de continuar. Use a build canônica
`build/windows/EchoesOfDivinity.exe`, em 1280×720, sem explicar controles,
objetivo, Ecos ou rota antes da sessão.

## Preparação

- Começar com save limpo e áudio ligado.
- Gravar tela, mãos/controle e comentários espontâneos, se houver consentimento.
- O observador não ensina nem corrige; só pergunta o que o jogador pensa.
- Marcar hardware, dispositivo, resolução, duração e familiaridade com
  metroidvanias.
- Após encerrar, copiar o `session-<timestamp>-<serial>.json` correspondente em
  `%APPDATA%/Godot/app_userdata/Echoes of Divinity/playtests/` junto das
  anotações. `latest-session.json` é apenas um atalho transacional para a rodada
  mais recente; arquivos `.backup` são recuperação, não outra sessão.
- Gerar o relatório local com
  `python tools/analisar_playtest.py --arquivo <sessão.json> --saida <rodada.md>`.
  Se a integridade falhar, recuperar a evidência antes de discutir tuning. Se
  passar, cruzar os sinais com vídeo e entrevista; nunca copiá-los diretamente
  para a lista de bugs.

No Windows, o fluxo acima pode ser executado sem copiar arquivos manualmente:

```powershell
# Confere build, hash e caminhos sem abrir o jogo:
.\tools\executar_playtest.ps1 -SomentePreparar

# Abre a build, espera o encerramento e arquiva sessão/diagnóstico/registro:
.\tools\executar_playtest.ps1

# Somente quando for deliberado continuar o save pessoal existente:
.\tools\executar_playtest.ps1 -UsarPerfilExistente
```

Por padrão, o executor fornece à build um `%APPDATA%` temporário: `user://`
começa limpo sem apagar ou alterar o save pessoal. Ao encerrar, sessão e save
final são copiados para `artifacts/playtests/` e o perfil temporário é removido.
`-UsarPerfilExistente` é opt-in explícito. A estratégia segue o
[caminho oficial de dados do Godot no Windows](https://docs.godotengine.org/pt-br/4.x/tutorials/io/data_paths.html),
onde `user://` deriva de `%APPDATA%`. O executor não grava tela nem responde às
perguntas pelo observador; hardware não inclui hostname ou nome de usuário.

O [schema 4](TELEMETRIA_PLAYTEST.md) inclui sequência e tempo por sala, amostras
de posição, distância, dano por golpe/fonte, mortes por sala, hesitações, ações,
uso/acerto dos Ecos, fatos de progressão e frame pacing agregado. As amostras
móveis ocorrem no máximo uma vez por segundo; permanência parada é resumida a
cada quatro segundos, permitindo heatmap sem inflar o relatório. Desempenho
registra somente contagens/média/pior frame; interrupções acima de 250 ms ficam
separadas para não confundir alt-tab com travamento.

## Roteiro de 25–35 minutos

1. **Primeiros cinco minutos:** o jogador deve sair da Câmara, identificar
   ataque, salto, Eco e direção sem instrução oral.
2. **Jardins Mortos:** observar leitura de chão, apoios, inimigos e altar. Não
   tolerar colisão invisível, ator no ar ou prop sem contato/material de apoio.
3. **Primeiro loop:** verificar se o jogador percebe uma passagem bloqueada,
   entende que deve retornar e reconhece visualmente o lugar depois.
4. **Arquivo/Limiar:** pedir que descreva Ordem, Memória e Liberdade sem usar os
   nomes do HUD. A resposta deve mencionar verbos ou decisões, não apenas cor.
5. **Economia:** observar se fragmentos, altar e relíquia parecem recompensa e
   se o custo/consequência da compra é compreensível.
6. **Adro/Arauto:** registrar por que cada dano aconteceu, se a fase dois é uma
   transformação perceptível e se a reação ao Eco altera a estratégia. Depois,
   comparar a causa declarada com `damage_by_attack`; divergência revela falha
   de leitura, não erro da telemetria.
7. **Epílogo:** perguntar o que mudou no mundo por causa da decisão do jogador e
   qual caminho ele gostaria de revisitar.

## Perguntas pós-sessão

1. Qual era seu objetivo nos primeiros cinco minutos?
2. O que cada Eco faz de diferente em combate e exploração?
3. Onde você voltaria com uma habilidade nova?
4. Quais dois inimigos exigiram respostas diferentes?
5. Por que você recebeu dano ou morreu contra o Arauto?
6. Qual imagem, som ou momento você lembrará amanhã?
7. O que ainda parece protótipo, genérico ou fora do mundo?
8. Você adicionaria o jogo à lista de desejos? Por quê?

## Severidade e critérios de decisão

- **P0 — interrompe a sessão:** crash, softlock, save perdido, colisão invisível,
  objetivo impossível de inferir ou progressão bloqueada.
- **P1 — quebra a promessa:** ataque parece atrasado, Eco não tem identidade,
  inimigo/chefe causa dano ilegível, rota principal confunde por mais de 90 s,
  arte ou áudio quebra a unidade da cena.
- **P2 — reduz polimento:** sobreposição de HUD, transição áspera, repetição
  visual, mix inconsistente, microtravamento ou detalhe de grounding.

A slice só é aprovada quando não há P0, os P1 observados foram corrigidos e o
jogador cumpre os seis critérios externos do documento de direção. Um único
teste encontra falhas; três jogadores com perfis distintos dão sinal suficiente
para tuning. Não usar média para esconder um bloqueio individual.

## Registro mínimo da rodada

```text
Build/data:
Hardware/dispositivo:
Experiência com metroidvania:
Duração total:
Rota percebida:
Mortes e causa declarada:
Hesitações > 2,5 s:
P0:
P1:
P2:
Momento mais memorável:
Intenção de wishlist e motivo:
Correções decididas:
Relatório do analisador:
```
