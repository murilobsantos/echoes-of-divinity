# Migração para Godot

## Decisão

O vertical slice de **Echoes of Divinity** passa a ter o Godot 4 como runtime principal. O protótipo DOM/JavaScript permanece no repositório como referência de regras, conteúdo e testes durante a migração; ele não é a base para novos sistemas de gameplay.

Essa mudança remove limitações que já estavam aparecendo no protótipo web: física improvisada, câmera sem ferramentas próprias, animação acoplada ao CSS, efeitos difíceis de sincronizar e um caminho pouco adequado para a distribuição Steam.

## Base atual

- Entrada: `project.godot`
- Cena jogável: `godot/scenes/vertical_slice.tscn`
- Jogador: `godot/scripts/player.gd`
- Cena reutilizável do jogador: `godot/scenes/player.tscn`
- Fluxo da Câmara do Despertar: `godot/scripts/chamber_awaken.gd`
- Assets: a pasta existente `assets/`, sem duplicação.

O runtime usa sprites individuais já aprovados, física `CharacterBody2D`, colisor separado do visual, câmera nativa, filtro nearest-neighbor e um altar `Area2D` com escolha de Ordem, Memória ou Liberdade. O singleton `GameState` salva em `user://` o checkpoint, o Eco e chefes derrotados.

Persistência não sobrescreve mais o único arquivo em uso. Cada gravação cria e
valida `echoes_of_divinity_save.pending.json`, move o perfil anterior para
`.backup.json` e só então promove o pendente. Se o principal estiver truncado
na próxima abertura, o backup é migrado, carregado e promovido novamente. O
contrato automatizado corrompe intencionalmente uma cópia isolada em `user://`
para provar recuperação sem tocar no save real do jogador.

## Marcos de migração

1. **Fundação nativa** — movimento, pulo, ataque, dash, habilidade e HUD na cena Godot. Em andamento.
2. **Paridade de slice** — inimigo-base, chefe, diálogo, altar/Ecos e uma sala conectada executando no Godot. Hoplita, Arauto, altar, persistência, Ecos funcionais, áudio inicial e a primeira rota Câmara → Jardins Mortos já foram transportados; as demais salas e o acabamento de produção continuam pendentes.
3. **Polimento de produção** — AnimationPlayer/AnimationTree, áudio, partículas, câmera de impacto, checkpoints e telas de menu.
4. **Empacotamento** — presets de exportação Windows, Steamworks somente quando houver App ID e uma demo validada.

## Critérios para abandonar o runtime web

- A cena Godot contém o ciclo completo da vertical slice sem depender do DOM.
- Controles, colisões, feedback de ataque e boss são testados no runtime nativo.
- Saves, pausa e resolução são estáveis em exportação Windows.

## Verificação local

Após instalar Godot 4.7 ou superior, abra `project.godot` no editor ou rode:

```powershell
godot --path . --editor
```

Para uma validação sem janela, use `godot --headless --path . --quit-after 3`.
