# Echoes of Divinity

Metroidvania 2D em pixel art, ambientado nas ruínas de um panteão grego morto. Você é um guerreiro sem nome que absorve Ecos divinos — fragmentos da vontade dos deuses — e transforma escolhas narrativas em combate, exploração e rotas alternativas.

> **Status:** em reescrita para uma **demo pública de 25–45 minutos** (branch `rewrite/biblia-steam`), com a primeira região — a **Catedral da Ordem** — e o primeiro chefe, o **Último Arauto**, que concede o **Eco da Ordem**. Não há demo pública ou release neste momento.

## A demo

Menu principal → **Novo Jogo** começa na **Entrada da Catedral**; **Continuar** retoma do último altar visitado. O caminho atravessa a **Nave das Colunas** e o **Scriptorium da Ordem** até o **Santuário do Último Arauto**; derrotar o Arauto concede o Eco da Ordem e abre o **Limiar**. Altares salvam o progresso e são o ponto de retorno após a morte — quando o Eco se dispersa, você volta ao último altar.

## Destaques

- Combate lateral com preparação, janela ativa, recuperação, stagger, hit stop e telegraphs
- Eco da Ordem funcional — golpes pesados, escudos e contra-ataques, com transformação visual; Memória e Liberdade chegam como sistemas seguintes
- Exploração em salas conectadas, atalhos, revisitas e progressão persistente
- Direção de arte de mármore fraturado, bronze envelhecido e luz fria dos Ecos

## Capturas

![Exploração no vertical slice](docs/screenshots/jogabilidade.png)

![Combate no vertical slice](docs/screenshots/combate.png)

## Tecnologia

`Godot 4.7` · `GDScript` · resolução lógica de `640×360` ampliada por nearest-neighbor

## Desenvolvimento local

Abra o projeto no Godot 4.7. O repositório contém o projeto e ferramentas de produção; builds e bibliotecas brutas de referência não fazem parte do histórico Git.

Validações automatizadas não substituem playtest humano para avaliar peso, legibilidade, câmera, áudio e qualidade comercial.