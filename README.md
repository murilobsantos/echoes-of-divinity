# Echoes of Divinity

Metroidvania 2D em pixel art ambientado nas ruínas de um panteão grego morto.
O jogador controla **O Vaso**, um guerreiro sem passado que absorve Ecos divinos
e transforma escolhas narrativas em combate, exploração e rotas alternativas.

> Estado atual: vertical slice jogável para Windows, em desenvolvimento ativo.
> O repositório contém o projeto Godot e as ferramentas de produção; builds e
> bibliotecas brutas de referência não fazem parte do histórico Git.

## Identidade do projeto

- Mitologia grega reinterpretada como ruína funerária, sem copiar iconografia de
  outros metroidvanias.
- Combate lateral baseado em preparação, janela ativa, recuperação, stagger,
  hit stop e leitura clara de telegraphs.
- Três Ecos com verbos próprios: **Ordem rompe**, **Memória marca** e
  **Liberdade atravessa**.
- Progressão persistente, altar de melhorias, relíquias, mapa diegético, atalhos
  e bloqueios que modificam o ambiente.
- Direção visual com mármore fraturado, bronze envelhecido, luz fria dos Ecos e
  fundos pixelados em múltiplos planos.

## Conteúdo do vertical slice

O percurso público atravessa cinco atos principais:

1. Câmara do Despertar
2. Jardins Mortos
3. Arquivo da Memória
4. Limiar da Liberdade
5. Santuário Final

O grafo completo da fatia possui 12 salas, dois loops, atalhos, revisitas,
encontros modulares e o confronto contra **O Último Arauto**. Oráculo Cego,
Harpia de Mármore e Portador de Estela complementam Hoplita e Sentinela com
funções de combate distintas.

## Tecnologia

- Godot 4.7 / GDScript
- Resolução lógica de 640×360, ampliada com filtro nearest
- Exportação Windows Desktop
- Arquitetura reutilizável de atores, hitboxes, timelines, câmera, HUD,
  transições e persistência
- Testes de contrato headless, smokes de cena e ferramentas Python/PowerShell
- Pipeline local para curadoria de pixel art e animações

O diretório [`legacy/web-prototype/`](legacy/web-prototype/) preserva apenas um
estudo anterior. Toda regra de gameplay e apresentação do produto vive em
`godot/` e `project.godot`.

## Executar no editor

Requisitos:

- Godot 4.7.x
- Windows, Linux ou macOS para o editor; a exportação canônica atual é Windows

Abra [`project.godot`](project.godot) no editor e pressione **F5**. No Windows,
também é possível usar:

```powershell
.\Executar-Godot.cmd
```

A cena principal é `godot/scenes/ui/main_menu.tscn`.

## Controles padrão

| Ação | Teclado | Controle |
|---|---|---|
| Mover | `A/D` ou setas | Analógico esquerdo |
| Pular | `Espaço`, `W` ou `↑` | `A` |
| Atacar / carregar | `F` | `X` |
| Usar Eco | `Q` | `Y` |
| Dash | `Shift` | `RB` |
| Interagir | `E` | `B` |
| Mapa | `M` ou `Tab` | `Select` |
| Relíquia ativa | `C` | `LB` |
| Pausa | `Esc` | `Menu` |

Teclado e gamepad podem ser remapeados. Os dois esquemas persistem entre
execuções e os prompts acompanham o último dispositivo utilizado.

## Validação

Execute toda a suíte objetiva:

```powershell
.\tools\validar_godot.ps1
```

Para regenerar a build Windows e executar também o smoke do executável:

```powershell
.\tools\validar_godot.ps1 -ExportarBuild
```

O gate atual cobre 23 suítes Godot, sete cenas críticas, ferramentas Python,
exportação e preparação reproduzível do playtest. O validador usa um `APPDATA`
temporário para não alterar saves ou telemetria pessoais.

Testes automáticos não certificam peso, leitura, câmera, mix ou qualidade
comercial. O roteiro humano está em
[`docs/HUMAN_PLAYTEST_PROTOCOL.md`](docs/HUMAN_PLAYTEST_PROTOCOL.md).

## Estrutura

```text
assets/                 Assets promovidos e usados pelo runtime
docs/                   Direção, arquitetura, métricas e QA
godot/scenes/           Salas, atores, UI e laboratórios
godot/scripts/          Gameplay, combate, mundo e apresentação
godot/tests/            Contratos automatizados
tools/                  Exportação, auditoria e pipeline de arte
legacy/web-prototype/   Protótipo histórico, fora da fonte de verdade
```

## Arte, áudio e licenças

O repositório combina arte autoral, material gerado especificamente para o
projeto e assets livres previamente revisados. Créditos, origem e condições de
uso estão em [`ATTRIBUTIONS.md`](ATTRIBUTIONS.md) e
[`docs/ASSET_AUDIT.md`](docs/ASSET_AUDIT.md).

Arquivos de referência, gerações rejeitadas, credenciais, caches e builds são
ignorados. Um asset só entra em `assets/` depois de revisão visual, validação de
licença e integração real ao jogo.

## Documentação essencial

- [`Todo.md`](Todo.md) — histórico de decisões e backlog atual
- [`docs/VERTICAL_SLICE_BIBLE.md`](docs/VERTICAL_SLICE_BIBLE.md) — visão da fatia
- [`docs/COMMERCIAL_METROIDVANIA_DIRECTION.md`](docs/COMMERCIAL_METROIDVANIA_DIRECTION.md) — direção comercial
- [`docs/LEVEL_DESIGN_METRICS.md`](docs/LEVEL_DESIGN_METRICS.md) — métricas de movimento e salas
- [`docs/PLAYER_COMPONENT_ARCHITECTURE.md`](docs/PLAYER_COMPONENT_ARCHITECTURE.md) — arquitetura do Vaso
- [`docs/QA_COMBAT_CHECKLIST.md`](docs/QA_COMBAT_CHECKLIST.md) — critérios manuais e automáticos

## Situação de publicação

Echoes of Divinity ainda não possui lançamento público nem licença aberta de
redistribuição. O código e os assets permanecem sob os direitos de seus autores
e titulares indicados. Steamworks, página da loja e distribuição pública são
gates futuros.
