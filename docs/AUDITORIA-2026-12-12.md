# Auditoria — 2026-12-12

Branch `rewrite/biblia-steam`, HEAD `20164bb`. Testes: **27/27** (`tools/run_tests.sh`).

## Código

- `player.gd` 1.254 linhas: responsabilidades demais (movimento, combate, animação, HUD). Refatorar por componentes antes de crescer mais. 5 lookups por string restantes.
- `game_state.gd` 356 linhas: save transacional com backup, migração v7, checkpoint, bosses, colecionáveis — saudável. Risco: checkpoint legado pode apontar para coordenadas de layout antigo (corredores mudaram spawns); `_normalize_legacy_checkpoint` cobre parte.
- `scene_transition_director.gd` 126 linhas: véu + load threaded. Risco conhecido: gate dentro da área de spawn causa loop (já corrigido nos gates atuais; regra no teste de travessia).
- HUD 145 linhas: fade de título/dica OK; fonte lisa em alta resolução sobre pixel art (mixels de UI) — trocar por fonte pixelada.
- Sem TODO/FIXME/print nos scripts. 65 scripts GDScript.

## Cenas (5 salas + corredores)

- Entrada+Galeria Funerária: backdrop pintado antigo (estátua gigante, arco) briga com props novos; retouch pendente. Escadaria removida até pesquisa dedicada.
- Nave: hub funcional, galeria alta jogável; face da laje com textura RD nova aguardando ligação.
- Scriptorium+Ponte: fundo contínuo corrigido; plataformas com corbels; spawn livre (teste).
- Santuário+corredor do silêncio: esqueleto, composição mínima.
- Limiar: piso RD com densidade unificada, pilar de sustentação novo; estruturas à direita ainda pedem ancoragem completa; névoa atmosférica e luz quente nas lamparinas pendentes.

## Assets

- 838 imagens, 227 referenciadas diretamente, 611 sem referência direta (~31 MB). Atenção: parte é sequência de frames carregada dinamicamente (props animados, sprites) — não remover sem checar carregamento por pasta.
- Mortos seguros (fontes antigas grandes): backgrounds `-v1`, `-v2-source`, `*-framed-640` não usados somam >15 MB. Mover para fora do repo ou apagar após confirmar.
- Duplicados prováveis: paredes GameLab 640/1280 aposentadas, vistas RD removidas (limiar-rd-arch-wall, sanctuary-rd-wall).
- Mixels: piso do Limiar corrigido; HUD e alguns props Meshy antigos ainda com densidade divergente.
- Fora da paleta: peças do kit catedral com iconografia cristã (não ligadas — manter fora); orbes azul/roxo pendentes de recolor.

## Gerar (Meshy, 118 créditos, 3/imagem) vs corrigir com código

Gerar, em ordem:
1. Escadaria perfil puro após pesquisa de arquitetura (não gerar antes).
2. Névoa/atmosfera: não gerar — código (overlay).
3. Pilares de ancoragem do Limiar: já gerado 1; gerar variante quebrada (3 créditos) só se o playtest pedir.
4. Lanterna pendurada acesa perfil lateral para corredores (3 créditos) — luz guia.
5. Porta monumental perfil lateral para fim de corredor (3 créditos) — antecipação de destino.

Corrigir com código, sem gastar: névoa sobre fundo, PointLight2D quente nas lamparinas, fonte pixelada da HUD, ligar textura RD da Nave, remover assets mortos, refatorar player.gd.

Reserva recomendada: gastar no máximo ~15 créditos agora; guardar o restante para a escadaria pós-pesquisa e revisões de sala.
