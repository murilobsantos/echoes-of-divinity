# Upgrade Sprint 3 - “The Broken Pantheon OS” (Plano)

## Objetivo
Converter a percepção do grid em um “templo-sistema operacional”: estética (tiles/tokens) + feedback (glitch/brilho) + UI mitológica.

## Mudanças já implementadas no código
- Ecos com **tokens por afinidade** (Guerra/Memória/Liberdade).
- Portal com **token consistente**.
- CSS com **glowPulse** para ecos ativos (profundidade falsa visual).

## Próximas mudanças recomendadas (Sprint 4)
1. Partículas lentas de “poeira de memória” via CSS (pseudo-elementos) e/ou atualização leve por tick.
2. Glitch de HUD ao usar habilidade (Q/Teleport/Investida) e feedback ao absorver eco.
3. Troca estética de classes (paredes/solo) para incorporar runas/pedra com aparência única.
4. Consequência mecânica (absorver vs destruir vs ignorar) já existe como base; fortalecer com efeitos no mapa/combate.
5. Kit de combate com R (ruptura) — risco alto/alto impacto — adicionando estado e visual de quebra.

## Dev notes
- Manter loop 2D simples (div-grid) para MVP.
- Evitar refatorações grandes que quebrem o render atual.

