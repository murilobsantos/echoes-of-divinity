# Auditoria de assets — 27/07/2026

| Grupo | Diagnóstico | Decisão |
| --- | --- | --- |
| Mino v1.1 Free | Sprites laterais de ótima qualidade: 16 idle, 12 walk, 16 ataque e UI de vida. Licença gratuita confirmada pelo titular do projeto. | Promovido como O Último Arauto no Santuário. |
| Fantasy RPG Music Vol.3 | OGG pronto para web; página oficial declara uso comercial gratuito. | Integrado com atribuição. |
| Sample idle & walk | Animação fluida, mas o personagem e licença não conversam com o protagonista ritualístico. | Referência de timing; não integrar. |
| Pixel Crawler Free Pack | Licença interna compatível, porém direcionado a mapas top-down. | Referência de paleta/props; não misturar ao cenário lateral. |
| Eco da Ordem — PixelLab | Variante do Viajante ritualístico, revisada em 128×128 com idle e caminhada laterais. | Mantida como referência em `assets/sprites/ritual/order/`; não é aplicada no runtime até existir uma camada visual sobreposta e consistente para todas as ações. |
| Hoplita Corrompido — PixelLab | Inimigo lateral próprio, 96×128, com identidade estável entre idle, caminhada, lança, dano e morte. | Promovido para `assets/sprites/hoplite/` e colocado no Arquivo da Memória. A morte lateral revisada permanece em cena até o corpo se dissipar. |
| Sentinela Fragmentada — PixelLab | Guardião lateral de mármore violeta, máscara de bronze, núcleo ciano e punho de pedra. | Promovida para `assets/sprites/sentinel/` como o confronto de passagem da Passagem da Guerra; idle, patrulha e soco revisados. |
| Pack `assets` (SFX e sprites) | SFX de golpe, dano, descoberta, item e porta; sprites são de fantasia genérica e paleta incompatível. | Áudio promovido por possuir função imediata. Sprites de goblin, slime e dungeon ficam como referência; não entram no mundo grego. |
| Cemitério — Anokolisa | Lua, nuvens, vegetação e peças modulares laterais; parte do pack usa iconografia cristã explícita. | Promovida somente a camada neutra `Background_0` para o Limiar da Liberdade. Cruzes/capela ficam como referência, nunca como cenário final sem releitura grega. |
| Effect and FX Pixel All Free | Grande biblioteca de VFX quentes (laranja/rosa), útil para estudar impacto, poeira e quebra de pedra. | Referência para impactos do Arauto; qualquer promoção para o Viajante exige recoloração/edição para as paletas Ordem, Memória ou Liberdade. |
| VFX autorais — geração de imagem | Quatro efeitos isolados, com croma removido e redução nearest-neighbor: corte ritual, Ruptura de Atena, Revelação de Hades e Dash de Hermes. | Promovidos em `assets/vfx/`; substituem gradientes e a lâmina/projétil desconexo do corte antigo. |
| Último Arauto — conceitos de duas fases | Dois conceitos Img2Img, com croma removido: guardião de mármore/bronze e prisão rompida ouro-violeta. | Referência em `artifacts/retro-diffusion/`; não promovidos, pois conceitos isolados não preservam a matriz de 12 frames nem o pivô do Mino v1.1. |
| Último Arauto — Retro Diffusion (28/07) | Img2Img revisado com referência RGB sem alpha: a fase I preserva o minotauro e a fase II neutra preserva corpo/arma, mas ambas foram geradas como frames de estudo isolados. A tentativa de ataque da fase II distorceu o arco e foi rejeitada. | Mantidos em `artifacts/retro-diffusion/` como guia para a folha final. Não promover até haver os 12 idle, 12 walk e 12 attack com a mesma âncora dos pés. |

Próxima promoção de arte: concluir a revisão das animações PixelLab pendentes (pulo do protagonista e Sentinela Fragmentada) e somente então substituir os placeholders do combate. A fila de arte única do vertical slice está em [`ART_PRODUCTION_BACKLOG.md`](ART_PRODUCTION_BACKLOG.md).
