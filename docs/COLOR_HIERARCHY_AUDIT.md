# Auditoria de hierarquia cromática — Vertical Slice

## Regra

1. **Distância:** azul frio/cinza, baixo contraste e baixa saturação.
2. **Massa jogável:** mármore, marfim e bronze com borda legível.
3. **Interação e ameaça:** cores de Eco reservadas a informação funcional.

Não aplicar `CanvasModulate` global sobre fundos com iluminação pintada. O
contraste é curado por camada e por sala.

## Estado por área

| Área | Distância | Faixa jogável | Cor funcional | Próxima correção |
|---|---|---|---|---|
| Câmara | máscara e ruína azul-cinza | piso funerário contínuo | altar/selo em Eco | reduzir competição entre altar e HUD apenas após captura humana |
| Jardins | colosso frio e dessaturado | ruínas e galerias em mármore terroso | âmbar de Memória | conferir se fragmento alto vence a Sentinela em contraste |
| Arquivo | violeta-azulado profundo | cornijas marfim/violeta | roxo de Memória | testar parede falsa sem prompt; fissura deve ser pista, não neon |
| Limiar | céu e abismo azul-frio | ponte votiva marfim/bronze | ouro da Ordem, ciano no peso | aprovado estruturalmente; validar pêndulos contra o fundo em movimento |
| Santuário | arena fria e cinza | piso/chefe em mármore e bronze | ciano do Arauto e ouro de ruptura | preservar leitura do machado durante fase dois |

## Decisão aplicada

O Selo de Ordem usa três estados cromáticos coerentes:

- quebrado: mármore frio, bronze apagado e sigilo incompleto de baixo contraste;
- materializado: cornija marfim completa e linhas douradas contínuas;
- colisão: existe somente no segundo estado, sincronizando cor, forma e física.

## Gate humano

- Nenhuma cor funcional pode parecer pickup quando é ameaça.
- O Vaso permanece legível durante partículas e luzes de Eco.
- Elementos distantes nunca têm bordas mais contrastadas que o piso.
- Ouro significa Ordem ou rito; roxo significa Memória; ciano significa energia
  divina/ruptura. Exceções precisam ser documentadas.
