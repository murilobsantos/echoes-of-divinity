# Transição e carregamento de salas

## Decisão

Toda troca pública passa por `GameState.request_scene()` e pelo autoload
`SceneTransitionDirector`. Menus, portais, morte, reinício e retorno ao título
não chamam `change_scene_to_file()` diretamente.

O diretor inicia `ResourceLoader.load_threaded_request()` enquanto a cena atual
continua viva, cobre o viewport em 160 ms e só entrega o `PackedScene` quando o
carregamento terminou. A nova sala recebe dois frames cobertos para concluir
`_ready`, posicionar o checkpoint e estabilizar a câmera; a revelação dura
220 ms. Input e mouse ficam bloqueados durante todo o ciclo.

```text
pedido válido -> carregamento threaded + cobertura -> PackedScene pronto
              -> troca atômica -> 2 frames cobertos -> revelação
```

## Regras

- `GameState.transition_to()` continua sendo a autoridade para registrar a sala
  anterior e resolver o spawn de retorno.
- Hit-stop é cancelado antes da cobertura para não contaminar o relógio do menu
  ou da próxima sala.
- Uma segunda solicitação retorna `ERR_BUSY`; ela nunca substitui o destino em
  andamento.
- Recurso inexistente ou falha de thread remove o veil e preserva a cena atual.
- A troca síncrona em `GameState` existe apenas como proteção para ferramentas
  que instanciem o estado fora do projeto e, portanto, sem autoloads.

`scene_transition_test.gd` prova destino inválido, exclusão mútua, cobertura,
troca de cena, sinais de início/fim e remoção do veil.
