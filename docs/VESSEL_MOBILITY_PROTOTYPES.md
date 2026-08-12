# Protótipos de mobilidade do Vaso

Estes movimentos existem somente no `mobility_lab.tscn`. Não escrevem save,
não abrem rotas e não entram na campanha enquanto o mapa completo não provar
que acrescentam decisões em vez de invalidar a exploração.

## Salto do Titã

- Entrada: **R/ombro esquerdo no chão**.
- Custo: **6 Vigor**.
- Impulso: **780 px/s**; ápice teórico aproximado de **169 px**.
- Cancelamento: soltar o botão normal de pulo aplica a gravidade de queda já
  usada pelo Vaso; ataque, Q, dano e estados travados impedem a ativação.
- Colisão: a cápsula física não muda; asas, poeira e poses são somente leitura.
- Papel candidato: alcançar massas monumentais claramente altas, nunca tornar
  o pulo básico obsoleto nem substituir o Selo de Ordem.

## Asas de Mármore

- Entrada: **R/ombro esquerdo no ar**.
- Custo: **8 Vigor**.
- Impulso: **470 px/s** para cima, uma vez até o próximo pouso.
- Cancelamento: não há hover; o arco volta imediatamente à gravidade normal.
- Colisão: idêntica ao Vaso. Fragmentos são limitados a oito polígonos e somem
  em 0,3 s, evitando ruído e custo persistente.
- Papel candidato: correção aérea cara e descoberta de rotas opcionais. Não é
  necessária para os gaps atuais do Arquivo ou do Limiar.

## Bancada

O Átrio das Medidas oferece uma cornija a 176 px do chão para o limite do
Salto do Titã e outra 64 px acima para testar a conjunção com as asas. As duas
possuem massa arquitetônica contínua até o piso: nenhuma colisão flutua.
