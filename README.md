# Echoes of Divinity

Protótipo de ação e exploração em plataforma lateral 2D sobre ecos, afinidades e escolhas permanentes.

## Runtime principal — Godot 4

O projeto entrou em migração para **Godot 4.7** visando builds desktop e Steam.
Abra [project.godot](./project.godot) pelo editor Godot e execute a cena principal.
O primeiro marco nativo já possui movimento, pulo, colisão, câmera, HUD, ataque,
Ruptura de Atena e Eco Dash usando os mesmos assets revisados do projeto.

O código web abaixo continua disponível somente como referência durante a paridade
de migração; ele não será a base do lançamento Steam.

## Executar a build atual

O produto em desenvolvimento é exclusivamente a build **Godot**. Feche qualquer
janela `DEBUG` que já esteja aberta antes de executar de novo: cenas e scripts
não recebem hot reload em uma sessão em execução.

No Windows, dê duplo clique em `Executar-Godot.cmd`, abra `project.godot` pelo
editor Godot 4.7 ou execute:

```powershell
& "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.1-stable_win64_console.exe" --editor --path .
```

No editor, use **F6** para a cena atual ou **F5** para a cena principal. A cena
principal configurada é `godot/scenes/vertical_slice.tscn`.

## Protótipo web legado

O código web foi isolado em [`legacy/web-prototype/`](legacy/web-prototype/).
Ele não é a build de QA, apresentação ou futura Steam; mudanças de gameplay
devem ser feitas em `godot/`.

Requer Node.js. A partir da pasta legada, execute:

```powershell
cd legacy/web-prototype
node serve.js
```

Abra `http://127.0.0.1:5173`.

## Controles

- `A/D` ou setas laterais: mover
- `W`, seta para cima ou espaço: pular (segurar prolonga o arco)
- `E`: abrir o altar de um eco ou usar portal
- `F`: toque para o ataque básico; segure para preparar e soltar um golpe pesado
- `Q/R`: habilidade desbloqueada
- `Shift/C`: Eco Dash quando desbloqueado
- `1/2/3`: escolher Ordem, Memória ou Liberdade no altar
- `Enter`: iniciar ou recomeçar após derrota/final

## Vertical slice

O objetivo é atravessar as cinco salas, absorver ecos para desbloquear
habilidades, chegar ao Santuário e derrotar **O Último Arauto**. A Fase 3 prioriza
confiabilidade do loop, feedback visual e balanceamento antes de ampliar o
conteúdo.

A lógica usa plataformas sólidas, gravidade, pulo variável e uma câmera
horizontal. A primeira Sentinela de Pedra possui patrulha, perseguição,
telegrafia, investida, hitbox e reação a golpes. Os ecos são ativados em altares:
cada escolha aumenta uma afinidade persistente em vez de conceder XP.

## Animações do jogador

O jogo ativo usa frames laterais individuais em `assets/sprites/ritual_v4/`
para idle e caminhada e em `assets/sprites/ritual/attack/` para a sequência de
ataque curada. A seleção, os pivôs e as timelines vivem em
[`godot/scripts/player.gd`](godot/scripts/player.gd); a folha top-down e o
renderer DOM permanecem apenas como referência no legado.

## Automação de arte (Retro Diffusion)

O pipeline local fica em `tools/retro_diffusion.py`. Ele nunca lê chave de
argumento, não substitui assets de produção e grava resultados em
`artifacts/retro-diffusion/`, pasta ignorada pelo Git.

```powershell
# Após criar uma chave nova no Retro Diffusion:
$env:RD_API_KEY = 'sua-chave-local'
python tools/retro_diffusion.py status
python tools/retro_diffusion.py check --all
python tools/retro_diffusion.py generate --job guardian-walk-sheet --yes
```

Edite `tools/retro_jobs.json` para adicionar prompts. Primeiro use `check`; a
geração só acontece com `--yes`, pois consome saldo. Avalie o resultado em
`artifacts/` antes de promovê-lo manualmente para `assets/`.

Os tiles ativos são `assets/tile_chao.png` e `assets/tile_parede.png`.
`server.js` concentra a função server-side
`requestRetroAsset()` para checagem de custo/geração sem expor `RD_API_KEY` ao
browser; `serve.js` continua sendo o servidor estático de desenvolvimento.

### Gateway local e catálogo visual

Em outro terminal, inicie o gateway local:

```powershell
node server.js
```

Ele aceita apenas jobs pré-definidos no manifesto e fica em
`http://127.0.0.1:8787`. As rotas `POST` são `/gerar-ui`,
`/gerar-dialogo`, `/gerar-inimigo`, `/gerar-vfx` e `/gerar-prop`; cada uma
recebe somente um `kind` permitido. Assim, prompts arbitrários e a chave nunca
entram no cliente. A página não dispara geração automaticamente.

Para inimigos e novas poses do herói, use jobs Img2Img com uma referência local,
`denoising_strength: 0.65` e a paleta dark fantasy/neon cyan do manifesto. Props
e decoração usam `remove_background` e o pipeline traduz isso para o parâmetro
compatível da API. Resultados são inicialmente gravados em `artifacts/`; apenas
assets aprovados visualmente são promovidos para `assets/`.

O HUD tem fallback CSS, aceita molduras geradas em `--asset-ui-*` e já utiliza
os ícones e o impacto VFX aprovados em `assets/ui/` e `assets/vfx/`. O renderer
expõe `spawnVfx()` e `generateDevAsset()` como pontos de extensão, sem acoplar a
lógica de jogo a um arquivo de imagem específico.

O projeto também pode usar o MCP do PixelLab para assets pontuais. O primeiro
asset aprovado por esse fluxo é `assets/props/echo-altar.png`: um altar de Eco
64×96 com transparência, revisado antes de entrar no jogo. Gerações do PixelLab
devem sempre ir primeiro para `artifacts/pixellab/`; só arquivos aprovados são
promovidos para `assets/`.

O protagonista ritualístico segue a mesma regra: seus frames laterais ficam em
`assets/sprites/ritual/` e são selecionados pelo adaptador
`data/playerFrames.js`, em vez de depender de offsets de uma folha top-down.
Isso permite que cada estado de combate seja promovido e revisado separadamente.
Os Ecos não trocam a folha-base do Viajante durante uma ação. A marca
permanente e as variações visuais serão promovidas somente quando cada uma
tiver arte sobreposta própria e aprovada; até lá, os Ecos se expressam por
VFX, habilidades e escolhas de rota, sem duplicar armas ou personagens.

## Áudio e proveniência

O primeiro passe de áudio toca ambiente após a primeira interação do jogador,
troca para confronto no Santuário e usa impacto nos acertos. Os arquivos e seus
direitos estão documentados em [ATTRIBUTIONS.md](./ATTRIBUTIONS.md). Consulte
também [docs/ASSET_AUDIT.md](./docs/ASSET_AUDIT.md) antes de promover qualquer
arquivo de `exemplos assets/`: material sem origem/licença verificável não entra
no build distribuível.

Para a automação local, defina `RD_API_KEY` no ambiente ou crie um `.env`
ignorado pelo Git com `RD_API_KEY=sua_chave`. A ferramenta nunca imprime,
serializa ou adiciona a chave aos artefatos gerados.

## Teste manual mínimo

1. Inicie com `Enter` e confirme que a Câmara do Despertar aparece.
2. Absorva o eco com `E` e use o portal.
3. Nos Jardins Mortos, salve no santuário, alcance a rota alta opcional e então
   enfrente a Sentinela; observe o telegraph e teste ataque, habilidade e dash.
4. Deixe a Essência chegar a zero para confirmar a tela de derrota; use `Enter` para reiniciar do Despertar.
5. Chegue ao Santuário, derrote O Último Arauto e confirme a tela de encerramento.

### Fluxo da primeira fatia

Na Câmara do Despertar, o HUD guia movimento, pulo, ataque e a interação com o
Altar. A escolha não é cosmética: Ordem libera Ruptura em `Q`, Memória revela
selos ocultos e Liberdade libera Eco Dash em `Shift/C`. O primeiro portal só
abre após a escolha; o seguinte só abre após a queda da Sentinela. Um toque em
`F` permite um combo de até três cortes quando pressionado novamente na janela
correta; segurar e soltar `F` prepara um golpe pesado; no ar, `F` vira um golpe
descendente.

## Teste automatizado

```powershell
$godot = "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.1-stable_win64_console.exe"
& $godot --headless --path . --scene res://godot/scenes/vertical_slice.tscn --quit-after 1
& $godot --headless --path . --scene res://godot/scenes/gardens_dead.tscn --quit-after 1
& $godot --headless --path . --scene res://godot/scenes/sanctuary_final.tscn --quit-after 1
```

Os smoke tests verificam carregamento de cenas; o checklist manual de combate e
presença está em [`docs/QA_COMBAT_CHECKLIST.md`](docs/QA_COMBAT_CHECKLIST.md).
Os antigos testes Node continuam junto do protótipo legado e não certificam o
produto Godot.
