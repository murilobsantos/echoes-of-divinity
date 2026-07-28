# Plano de curadoria — Aekashics Librarium

Data da inspeção: 28/07/2026.

O acervo foi mantido em `exemplos assets/` e não entra automaticamente no
runtime. Ele adiciona quatro bibliotecas: Static Battlers (1.749 arquivos),
Animated Sideview para RPG Maker MV (62), DragonBones (74) e monstros frontais
(43). Os termos locais remetem a `akashics.moe/terms-of-use`; a origem livre foi
confirmada pelo titular do projeto. Antes da publicação comercial, confirmar a
versão vigente dos termos e registrar a URL/data da confirmação.

## Regra de promoção

1. Definir primeiro a função de jogo e a sala em que o asset entra.
2. Escolher **um** candidato e preservar a fonte em `exemplos assets/`.
3. Exportar/cortar somente os frames necessários para uma cópia em `assets/`.
4. Medir o retângulo opaco dos pés, criar `SpriteFrames` e validar idle,
   avanço, telegrafia, impacto, dano e morte em Godot.
5. Recolorir ou reinterpretar para a paleta do jogo: mármore escuro, bronze
   oxidado, ouro divino, energia violeta e ciano. Nenhuma arte de RPG Maker
   deve aparecer sem essa revisão.
6. Atualizar `ATTRIBUTIONS.md` e `docs/ASSET_AUDIT.md` na mesma alteração.

## Fila recomendada para a vertical slice

| Prioridade | Candidato | Papel em Echoes of Divinity | Ação |
| --- | --- | --- | --- |
| A | **Golem Ort** (MV) | Variante pesada da Sentinela de Mármore para a Câmara das Raízes. | Usar timing de avanço/soco; reinterpretar como guardião de pilares quebrados. |
| A | **Anubis** (MV) | Arauto funerário opcional no Santuário Final, não outro minotauro. | Recolorir para obsidiana/bronze e usar como mini-encontro ritualístico. |
| A | **Tiamat / Kraken Oceanos** (MV) | Referência de corpo colossal para um chefe futuro, não para a demo atual. | Extrair somente linguagem de silhueta e peso; gerar/recriar arte própria depois. |
| B | **Void Gargoyle / Leviathan** (Frontview) | Concept art para estátua viva e criatura aérea. | Não usar a folha frontal no cenário lateral; servir de guia para PixelLab/Retro Diffusion. |
| B | **Jupiter** (MV) | Referência de iconografia divina degradada. | Evitar promoção literal: serve para transformar o conceito de deus em ruína grega original. |
| C | DragonBones | Estudos de cadência, oscilação e antecipação. | Avaliar adaptador somente após a vertical slice ter pipeline de `SpriteFrames` estável. |

## Decisão de escopo

O próximo uso prático do acervo será um **Golem Ort reinterpretado** apenas
depois da validação manual da Sentinela atual. Ele não substitui o Último
Arauto nem o Vaso; amplia o bestiário sem comprometer a identidade já aprovada.

## O que fica fora do runtime

- sprites frontais em batalhas laterais;
- assets com anatomia/tema que quebrem a mitologia em ruínas;
- qualquer arquivo sem pivô, colisão, licença rastreável e propósito de sala;
- cópias integrais de packs que aumentariam a build sem melhorar a demo.
