# Echoes of Divinity — Especificação da Bíblia de Game Design

> **Fonte:** `~/workspace/user/files/pasted-text.txt` — Bíblia completa, Volumes I a XXVII, 17.959 linhas.
> Volumes I–IX marcados "Versão 0.1"; Volumes X–XXVII marcados "Versão 1.0".
> Esta especificação é **fiel ao texto**: cada afirmação de design cita Volume/Capítulo.
> Onde a Bíblia é vaga, silenciosa ou contraditória, isso está sinalizado como
> **"a definir com o Murilo"** — nada foi inventado para preencher lacunas.
>
> **Verificação por grep (2026-12-09):** o termo "O Vaso" aparece **0 vezes** na Bíblia;
> os nomes das salas atuais do jogo (Jardins Mortos, Santuário, Arquivo, Câmara, Limiar)
> **não aparecem** na Bíblia (apenas "santuário" como conceito de checkpoint).

---

## 1. Visão e pilares do jogo

### 1.1 O que o jogo É

- **Gênero:** Metroidvania + Soulslike + Action RPG (Vol. I, cabeçalho).
- **Engine:** Godot 4.x. **Plataforma:** Steam, Windows inicialmente (Vol. I, cabeçalho).
- **Missão (Vol. I, §1):** "não pretende competir com jogos AAA em quantidade de conteúdo".
  O objetivo é uma experiência memorável através de: identidade visual, atmosfera,
  combate satisfatório, exploração inteligente, chefes inesquecíveis, narrativa
  ambiental e transformação constante do protagonista.
- **Fantasia central (Vol. I, §2):** "Como seria caminhar por um mundo onde os deuses
  morreram... mas sua vontade continua viva?" O jogador **não** controla um herói,
  um escolhido ou um rei — controla **um receptáculo vazio**, uma existência criada
  pelo colapso da Ordem, da Memória e da Liberdade. Ele não ganha equipamentos:
  **absorve fragmentos de divindades**, que alteram aparência, habilidades,
  comportamento, animações, efeitos, narrativa e finais.
- **Manifesto (Vol. I, Apêndice A):** o mundo "ainda resiste em aceitar a morte de seus
  deuses" — estátuas choram luz, altares ainda queimam sem sacerdotes, bibliotecas
  sussurram nomes esquecidos, pontes sustentadas por titãs petrificados permanecem
  de pé. Os inimigos não são monstros comuns: são consequências da ausência dos
  deuses (guardiões sem mestres, sacerdotes enlouquecidos, ecos cristalizados,
  heróis incapazes de morrer, campeões transformados em prisões vivas).
- **Manifesto do mundo (Vol. III, Apêndice):** "não é um jogo sobre matar deuses. É um
  jogo sobre caminhar entre as consequências da ausência deles." O conflito não é
  bem vs. mal, e sim **diferentes ideias de como o mundo deve continuar existindo**.
  O protagonista decide **quais Ecos permanecerão vivos** quando a mitologia antiga
  se extinguir.
- **Inspirações (Vol. I, cabeçalho):** Blasphemous I/II, Castlevania: Symphony of the
  Night, Hollow Knight, The Last Faith, Death's Gambit, Dark Souls, Elden Ring
  (exploração e narrativa ambiental).

### 1.2 Os cinco pilares (Vol. I, §3)

1. **Atmosfera acima de quantidade** — "É melhor possuir 4 áreas excelentes do que
   20 áreas esquecíveis. Cada tela precisa contar uma história. Mesmo sem NPCs.
   Mesmo sem diálogo."
2. **Todo chefe precisa ser memorável** — nenhum boss será "apenas forte, apenas
   grande, apenas rápido". Todo boss possui: história própria, silhueta única,
   trilha própria, arena própria, mecânica exclusiva, Eco próprio. "O jogador deve
   lembrar do chefe pelo nome. Não pela barra de HP."
3. **Exploração recompensa curiosidade** — todo caminho opcional oferece ao menos
   uma destas recompensas: Lore, Novo Eco, Relíquia, NPC, Atalho, Cenário, Música.
   **"Nunca esconder apenas moedas."**
4. **Transformação** — o protagonista nunca permanece igual (visual, narrativa,
   mecânica). "O jogador olha seu personagem após 15 horas e pensa: 'Ele já não
   parece mais humano.'" (A única referência de duração de campanha na Bíblia;
   ver §9 — o Vol. XXV, Cap. 30, fala em "um jogo excelente de 8 horas".)
5. **Peso** — tudo deve parecer pesado: espadas, chefes, portões, golpes, quedas,
   sons. "Nada pode parecer 'leve'."

### 1.3 Experiência do jogador (Vol. I, §4–§6)

Ciclo pretendido, que "nunca termina": Curiosidade → Exploração → Descoberta →
Medo → Vitória → Transformação → Nova curiosidade.

O jogador ideal gosta de explorar, observar, experimentar, descobrir atalhos,
aprender padrões, derrotar chefes difíceis e descobrir lore escondida. "Ele não
joga apenas para 'zerar'. Ele joga para entender aquele mundo." (Vol. I, §6)

### 1.4 O que o jogo NÃO é (Vol. I, §5)

Echoes of Divinity **NÃO é**: um Diablo; um Roguelike; um Hack'n Slash; um RPG de
loot; um MMORPG; um jogo baseado em builds infinitas.

**Princípios de ouro (Vol. I, §20):** todo novo sistema deve fortalecer ao menos um
destes objetivos — melhorar a atmosfera; tornar o combate mais satisfatório;
reforçar a identidade mitológica; aumentar a sensação de exploração; tornar os
chefes mais memoráveis; enriquecer a narrativa ambiental; dar mais significado às
escolhas. Se não contribuir para nenhum, deve ser questionado antes de entrar.

### 1.5 Lista proibida (Vol. XXV, Cap. 7)

Durante o desenvolvimento principal, **evitar adicionar**: multiplayer; PvP;
sistema procedural; criação de personagens; árvores gigantescas de habilidades;
dezenas de armas redundantes. "Esses recursos consomem meses."

---

## 2. Estrutura do mundo: áreas, ordem de progressão, conexões

### 2.1 O mundo

- O jogo inteiro acontece dentro de **um complexo colossal que é um continente**:
  "O jogo inteiro acontece dentro de um complexo colossal. Mas... Ele não é apenas
  um templo. Ele é um continente. Durante séculos. Civilizações inteiras viveram
  dentro dele." (Vol. III, Cap. 7). "O mapa inteiro é um único templo. O jogador
  apenas demora dezenas de horas para perceber isso." (Vol. VI, Cap. 1)
- "O mapa inteiro é um único organismo. Nada é desconectado. Cada região possui:
  História. Arquitetura. Fauna. Música. Paleta. Chefes. Relíquias. NPCs."
  (Vol. I, §13)
- Cada área representa um deus — não literalmente, mas sua influência. Exemplo
  dado: "Templo de Atena. Não é um templo bonito. É uma biblioteca onde livros
  cresceram dentro das paredes." (Vol. I, §8)
- O templo "não foi construído. Ele cresceu. Cada civilização acrescentou camadas.
  Durante milhares de anos. É uma cidade. Sobre outra cidade. Sobre outra cidade.
  Sobre outra cidade." (Vol. XI, Cap. 12). Existiram **dezenas** de civilizações,
  cada uma tentando resolver o mesmo problema e fracassando (Vol. XI, Cap. 13).
- Arquitetura: nada de medieval genérico — Grécia, Roma, Bizâncio, ruínas, templos,
  mosteiros, monólitos, esculturas, misturados com horror cósmico (Vol. III,
  Cap. 10; Vol. VIII, Cap. 8). "Criar arquitetura impossível. Escadas sem destino.
  Pontes sem apoio. Colunas gigantescas."
- Fauna (Vol. III, Cap. 11): animais normais quase não existem — corvos de mármore,
  veados cobertos por inscrições, serpentes transparentes, peixes que nadam no ar,
  borboletas douradas. "Todas parecem parcialmente divinas."
- Facções (Vol. III, Cap. 13): Guardiões (defendem templos sem saber por quê);
  Escribas (registram o mundo, mas cada livro muda sozinho); Peregrinos (viajam
  atrás dos Ecos, alguns enlouquecem); Dissidentes (acreditam que os Ecos devem
  desaparecer); Coletores (caçam Ecos para vendê-los).

### 2.2 As regiões — ATENÇÃO: três listas diferentes na Bíblia

A Bíblia **não possui uma lista única e canônica de regiões**. Há três listagens
que divergem entre si. **A definir com o Murilo qual lista vale para o jogo.**

**Lista A — Vol. III, Cap. 8 (6 regiões; cada uma "representa uma ideia, não um bioma"):**

| Região | Ideia / descrição |
|---|---|
| A Catedral da Ordem | Arquitetura impossível. Colunas infinitas. Relógios. Correntes. Estátuas olhando para o protagonista. Tudo perfeitamente alinhado. Até demais. |
| A Biblioteca Afogada | Milhões de livros. Água cobrindo o chão. Páginas vivas. Conhecimento que tenta fugir. |
| O Jardim das Raízes Eternas | Árvores cresceram sobre templos. As raízes parecem veias. As flores observam o jogador. |
| O Abismo das Correntes | Não existe chão. Apenas plataformas suspensas. Correntes ligam tudo. Gigantes petrificados seguram pontes. |
| O Mausoléu das Vozes | Cada passo produz um sussurro. As paredes repetem nomes. O jogador nunca sabe se ouviu um NPC... ou o próprio templo. |
| O Trono Partido | Centro do mundo. Onde os deuses desapareceram. Nenhuma música. Nenhum inimigo comum. Somente chefes. |

**Lista B — Vol. VI, Caps. 5–13 (9 regiões, com capítulos descritivos):**
Entrada, Vila dos Peregrinos, Catedral da Ordem, Biblioteca Afogada,
Jardim das Raízes Eternas, **Minas dos Ecos**, O Abismo, Mausoléu das Vozes,
Trono Partido. (A Lista B acrescenta Entrada, Vila e Minas à Lista A.)

**Lista C — Vol. XVI, Apêndice B, macro-mapa (10 regiões, com a ressalva expressa:
"Esse diagrama não representa um mapa definitivo, mas uma filosofia"):**
Observatório Celestial, Jardins Suspensos, Torre do Relógio, Biblioteca dos Ecos,
Grande Catedral, Palácio Quebrado, Catacumbas Antigas, Arsenal dos Arautos,
Prisão do Labirinto, Núcleo do Silêncio.

**Lista D — Vol. XVI, Cap. 2 (funções do templo como organismo, nesta ordem):**
Entrada → Centro religioso → Arquivo → Laboratórios → Prisão → Jardins →
Cripta → Observatório → Palácio → Núcleo.

**Descrições da Lista B (Vol. VI, Caps. 5–13):**

- **A Entrada (Cap. 5)** — primeira impressão; "não pode parecer pequena". Ensina
  movimento, ataque, checkpoints, exploração e narrativa ambiental. "Nenhum
  tutorial escrito."
- **Vila dos Peregrinos (Cap. 6)** — primeiro hub; "aqui vivem os últimos humanos.
  Poucos. Silenciosos. Cansados. Não é uma vila feliz. É um refúgio." NPCs retornam
  aqui após certas missões; o ambiente muda conforme o progresso.
- **Catedral da Ordem (Cap. 7)** — tema: Controle. Colunas gigantes, mármore
  branco, correntes douradas, relógios quebrados. Música: órgão, coral distante.
  Inimigos: guardiões, sentinelas, sacerdotes. Chefe: Último Arauto.
- **Biblioteca Afogada (Cap. 8)** — tema: Conhecimento. Água, livros, escadas,
  pontes. Som: gotas, papel, sussurros. Mecânica: água altera movimentação; livros
  escondem passagens.
- **Jardim das Raízes Eternas (Cap. 9)** — tema: vida após morte. "A natureza
  venceu. Templos desapareceram sob árvores. Gigantes permanecem de pé.
  Transformados em florestas."
- **Minas dos Ecos (Cap. 10)** — "Não são minas comuns. São escavações feitas para
  retirar fragmentos divinos. Tudo brilha. Cristais. Raízes. Pedra. Metal.
  O jogador entende. Os homens tentaram explorar os Ecos. E pagaram o preço."
- **O Abismo (Cap. 11)** — "Não existe chão. Apenas estruturas suspensas. Correntes.
  Pontes. Estátuas. Escuridão. A câmera trabalha para reforçar a sensação de altura.
  O jogador sente medo de cair. Mesmo sabendo que é apenas um jogo."
- **Mausoléu das Vozes (Cap. 12)** — "A região mais silenciosa. Cada passo produz
  ecos. NPCs parecem conversar com alguém invisível."
- **O Trono Partido (Cap. 13)** — última região. "Nenhum inimigo comum. Apenas
  chefes. Silêncio absoluto. Arquitetura monumental. Cada sala parece um tribunal
  abandonado."

### 2.3 Ordem de progressão

- **Ordem natural com desvios (Vol. VI, Cap. 3):** "O jogo nunca será totalmente
  linear. Existirá uma ordem natural. Mas sempre com desvios." Exemplo dado:
  **Entrada → Vila → Catedral → Biblioteca → Jardins → Retorno → Novas áreas →
  Abismo → Mausoléu → Trono.** "Cada Eco desbloqueia novas possibilidades. Nunca
  novas fases." — **Atenção:** as Minas não aparecem nessa sequência de exemplo,
  embora existam no diagrama do Cap. 2. A definir com o Murilo.
- **Diagrama do mapa (Vol. VI, Cap. 2)** — o Trono Partido no topo (final),
  Catedral e Mausoléu no nível seguinte, Biblioteca e Jardins abaixo, Minas e
  Abismo, depois Vila dos Peregrinos, e a Entrada embaixo. "Mas o jogador nunca vê
  esse desenho. Ele apenas sente."
- **Linha de progressão (Vol. XXI, Apêndice A):** Prólogo → Espada Quebrada →
  Dash → Primeiro Eco → (ramificação: Arauto I / Região Opcional) → Novo Eco /
  Relíquia → Arauto II → Nova Transformação → Nova Região → Arauto III →
  Especialização dos Ecos → Fim do Jogo → NG+.
- **Estrutura interna de cada região (Vol. XVI, Cap. 5):** Entrada → Exploração →
  Desafio → Descoberta → Atalho → Mini-chefe → Novo caminho → Boss → Conexão.
  "Nunca apenas salas aleatórias."
- **Ritmo de uma região (Vol. VI, Cap. 18):** Exploração → Combate → Exploração →
  Descoberta → Mini-chefe → Nova habilidade → Exploração → Boss → Silêncio.
  "Nunca combate contínuo."
- **Primeiro grande atalho (Vol. XVI, Cap. 23):** "Depois de cerca de uma hora de
  jogo, o jogador deve desbloquear um atalho que conecte áreas aparentemente
  distantes. Esse momento muda a percepção do mapa."
- **Região inicial (Vol. XVI, Cap. 24):** "Ela deve ensinar tudo sem falar nada.
  Movimento → Combate → Exploração → Segredos → Checkpoints → Primeiro Elite →
  Primeiro Boss. Nenhum tutorial textual obrigatório." A região inicial **não é
  nomeada**.
- **Fim de cada região (Vol. XVI, Cap. 25):** "Nunca terminar simplesmente com um
  portal. Após derrotar o chefe, a região deve mudar." Exemplos: ponte antiga
  desaba; luz muda; NPCs retornam; novos inimigos aparecem; um Eco altera a
  arquitetura.
- **Região final (Vol. XVI, Cap. 29):** "não deve ser apenas a mais difícil. Ela
  deve reunir elementos de todas as anteriores. Arquitetura. Música. Inimigos.
  Ecos. Tudo converge." A região final **não é nomeada**.

### 2.4 Conexões, mapa e navegação

- Cada região possui: atalhos, elevadores, portões, paredes falsas, passagens
  ocultas, teletransportes antigos. "Nunca apenas corredores." (Vol. VI, Cap. 14)
  — **nenhuma conexão específica entre duas regiões nomeadas é descrita** em
  nenhum volume. A definir com o Murilo.
- Transições precisam fazer sentido narrativo: "A biblioteca leva ao observatório
  porque estudiosos observavam o céu. O observatório conecta o palácio porque os
  governantes consultavam os astrônomos." (Vol. XVI, Cap. 28)
- Loops: "Os melhores mapas retornam ao início. Sem parecer artificial. Quando um
  elevador abre. O jogador pensa. 'Então era aqui!'" (Vol. XVI, Cap. 6)
- Verticalidade (Vol. VI, Cap. 15): todo mapa possui camada inferior, média e
  superior. "O jogador sempre enxerga lugares que só poderá alcançar horas depois."
  (Vol. XVI, Cap. 7: andares, poços, torres, pontes, abismos, tetos, paredes —
  "O mapa cresce em todas as direções.")
- Portas (Vol. XVI, Cap. 16): "Porta enorme → Existe algo importante. Porta
  quebrada → Algo escapou. Porta selada por Ecos → Ainda não é o momento. Nunca
  usar portas genéricas." Elevadores devem reforçar escala e mostrar a região
  durante a subida (Vol. XVI, Cap. 17).
- O mundo muda com o progresso (Vol. VI, Cap. 22): novas rachaduras após um chefe;
  raízes crescem bloqueando caminhos antigos; altares começam a emitir luz;
  estátuas mudam de posição; NPCs ocupam áreas antes vazias. "O mundo responde
  às ações do protagonista." Após a morte de um chefe: NPCs comentam sua queda,
  a música da região muda, a arquitetura pode se transformar, novos inimigos
  ocupam o vazio (Vol. XXII, Apêndice C).
- Mapa do jogador (Vol. VI, Caps. 23–24): o mapa **não nasce completo**; é desenhado
  aos poucos. Corredores são registrados; símbolos aparecem apenas após interação;
  salas secretas permanecem ocultas até serem descobertas. "O mapa é uma recompensa
  pela exploração, não um GPS." Navegação por iluminação, composição, contraste,
  arquitetura, posicionamento de inimigos, sons ao longe e elementos únicos no
  horizonte — sem depender de marcadores. (Vol. XVI, Cap. 21: "Evite setas gigantes
  ou marcadores luminosos.")
- Landmarks (Vol. XVI, Cap. 4): todo mapa precisa de marcos — árvore gigantesca,
  estátua quebrada, farol, sino, montanha, ponte colossal. "O jogador se orienta
  visualmente. Não pelo minimapa."
- Backtracking (Vol. XVI, Cap. 11): o retorno deve trazer novo caminho, novo NPC,
  novo inimigo, novo diálogo, novo Eco ou nova perspectiva. "Nunca voltar apenas
  porque o jogo mandou."
- Salas memoráveis (Vol. VI, Cap. 21): cada região precisa ter ao menos uma sala
  gigantesca; uma sala completamente silenciosa; uma sala sem combate; uma sala
  dedicada apenas à contemplação; uma sala que esconda um segredo importante.
  Pontos panorâmicos (Vol. VI, Cap. 20): toda região possui ao menos um lugar onde
  o jogador para naturalmente — ali a câmera abre, a música muda, o cenário domina.
- **Divergência com o jogo atual — a definir com o Murilo:** as salas atuais
  (Jardins Mortos, Santuário, Arquivo, Câmara, Limiar) não correspondem
  nominalmente a nenhuma lista da Bíblia. "Arquivo" aparece apenas como função do
  organismo (Vol. XVI, Cap. 2). É preciso decidir o mapeamento (ex.: Jardins
  Mortos → Jardim das Raízes Eternas? Santuário → Catedral? Arquivo → Biblioteca
  Afogada? Câmara → ? Limiar → Trono Partido?) ou reconstruir as regiões com os
  nomes da Bíblia.

### 2.5 Regras de level design (Vol. I, §15; Vol. VI, Cap. 4; Vol. XVI, Caps. 3, 5)

- Toda sala deve responder: Por que existe? O que ensina? O que recompensa?
  O que conta? Se a resposta for "Nada" — a sala deve ser removida.
- Cada região responde: O que ela ensina? O que recompensa? O que esconde?
  O que muda no jogador?
- Cinco leis do mapa (Vol. XVI, Cap. 3): Direção, Curiosidade, Retorno,
  Atalhos, Identidade ("Nenhuma região parece outra").
- Puzzles (Vol. VI, Cap. 17): poucos, mas memoráveis — espelhos, luz, som,
  correntes, estátuas, Ecos. "Nunca quebra-cabeças arbitrários."
- Segredos (Vol. VI, Cap. 16): "Segredos nunca existem apenas para esconder um
  baú. Existem para contar histórias." Exemplos: sala inteira dedicada a um deus
  esquecido; NPC escondido; música exclusiva; arma ancestral; Eco raro.
  Todo segredo precisa de uma pista (Vol. XVI, Cap. 10): rachadura, vento estranho,
  vela acesa, som distante, pintura diferente.
- Arquitetura jogável (Vol. XVI, Cap. 13): biblioteca destruída com estantes caídas
  formando plataformas; ponte quebrada que vira puzzle; torre inclinada que altera
  a física do salto. "O cenário participa do gameplay."
- Regra dos 30 segundos (Vol. XVI, Cap. 18): a cada ~30 segundos o jogador deve
  encontrar algo novo — inimigo, vista, objeto estranho, colecionável, mecânica,
  diálogo ou mudança de atmosfera.
- Espaços vazios (Vol. XVI, Cap. 12): nem toda sala possui combate — algumas
  existem apenas para respirar, observar, ouvir, ler, contemplar.

---

## 3. Os Ecos (Ordem, Memória, Liberdade — e os demais)

### 3.1 O que são os Ecos

- "Os Ecos não são magia. Não são almas. Não são espíritos. São: Fragmentos da
  Vontade Divina." (Vol. I, §11)
- Antes dos homens, impérios e templos, existiam apenas três forças — "Não eram
  deuses. Nem entidades. Nem consciências. Eram princípios fundamentais da
  existência": **ORDEM** — a capacidade do universo de permanecer unido;
  **MEMÓRIA** — a capacidade do universo de lembrar quem era; **LIBERDADE** — a
  capacidade do universo de mudar (Vol. III, Cap. 1). "Essas três forças deram
  origem aos deuses. Os deuses nunca criaram essas forças. Eles apenas aprenderam
  a utilizá-las."
- "Um Eco nunca pertence realmente a ninguém. Ele apenas escolhe um portador."
  (Vol. III, Cap. 2). Quando um deus desaparece, sua vontade se fragmenta — esses
  fragmentos são os Ecos, que procuram desesperadamente um novo recipiente: homens,
  animais, monstros, objetos, montanhas, até templos (Vol. III, Cap. 5).
- A verdadeira guerra nunca foi entre deuses (Zeus vs. Hades etc.) — foi entre os
  próprios Ecos; os deuses tornaram-se apenas recipientes dessa disputa (Vol. III,
  Cap. 3). A Queda: "Um dia... Todos desapareceram. Não houve explosão. Não houve
  apocalipse. Apenas... Silêncio." (Vol. III, Cap. 4)
- **Regras dos Ecos (Vol. I, §12):** cada Eco precisa ter personalidade, cor,
  efeitos, sons, partículas e alterações visuais permanentes. **"Nunca apenas
  '+5% de dano'."**
- Ecos não possuem moral (Vol. XI, Cap. 19): "Eles apenas amplificam. Uma pessoa
  cruel com o Eco da Ordem pode criar uma tirania perfeita. Uma pessoa bondosa com
  o mesmo Eco pode construir uma civilização justa. O Eco potencializa. Não
  determina." (Vol. XVIII, Cap. 19: "A Ordem Não é Boa. A Liberdade Não é Boa.
  A Memória Não é Boa. Nenhum Eco representa moralidade. Todos possuem
  consequências.")
- **O Silêncio (Vol. VII, "Observação de Direção Criativa"):** conceito acima dos
  três pilares — "não é um Eco. Não é um deus. Não é uma força. É o estado em que
  o universo entra quando nenhum Eco consegue prevalecer." Abre espaço para um
  antagonista que quer apagar todos os Ecos para que nada mais carregue lembranças,
  vontade ou propósito — evitando o clichê de um "deus maligno". **Sem mecânica,
  forma, chefe associado ou papel de gameplay definidos** — é ideia de direção
  criativa, não sistema. Origem (Vol. XI, Caps. 2–3): o Primeiro Eco surgiu quando
  o Silêncio foi interrompido "não por uma explosão, mas por uma intenção", e se
  dividiu em fragmentos que representam ideias: Tempo, Memória, Vontade, Ordem,
  Caos, Vida, Morte, Luz, Matéria, Movimento.

### 3.2 Lista completa de Ecos (Vol. XVIII, Cap. 10)

"Os Ecos nunca representam elementos. Nunca: Fogo. Gelo. Raio. Representam ideias."
A lista, nesta ordem: **Ordem → Memória → Liberdade → Sacrifício → Ambição →
Esperança → Esquecimento → Vazio → Verdade → Mentira.** "O jogador luta por
conceitos. Não por magia."

- **Atenção:** apenas os 4 primeiros têm qualquer detalhamento em algum volume.
  Ambição, Esperança, Esquecimento, Vazio, Verdade e Mentira aparecem somente
  nessa lista (e Esperança, Vazio e Mentira como leitmotifs musicais no Vol. XX) —
  sem poderes, cores, chefes ou locais de obtenção. A definir com o Murilo se
  entram no jogo e como.
- Os deuses gregos (Zeus, Atena, Ares, Hades) "não eram indivíduos perfeitos. Eram
  sucessivos portadores de um mesmo Eco" (Vol. XI, Cap. 20). Os humanos tentaram
  aprisionar Ecos em altares, relíquias, cristais, máscaras e armas (Vol. XI,
  Cap. 9). A Última Civilização criou os Grandes Arautos, "os primeiros portadores
  artificiais de Ecos" (Vol. XI, Cap. 14).

### 3.3 O que cada Eco dá ao jogador

**A Bíblia nunca atribui uma habilidade nomeada e específica a cada Eco.** O que
existe são estilos de gameplay e efeitos genéricos:

| Eco | Estilo / gameplay | Fonte |
|---|---|---|
| **Ordem** | Golpes pesados. Escudos. Contra-ataques. Visual: linhas douradas, runas, partículas. | Vol. II, Cap. 17 |
| **Ordem** | "Golpes precisos. Pouco alcance. Alto controle." | Vol. XXIII, Cap. 44 |
| **Memória** | Visão de caminhos ocultos. Ecos antigos. Puzzles. Visual: azul, fragmentos, livros. | Vol. II, Cap. 17 |
| **Memória** | "Contra-ataques. Marcação. Ritmo lento." | Vol. XXIII, Cap. 44 |
| **Liberdade** | Dash maior. Ataques rápidos. Mobilidade. Visual: tecidos rasgados, energia violeta. | Vol. II, Cap. 17 |
| **Liberdade** | "Movimento. Mobilidade. Combos." | Vol. XXIII, Cap. 44 |
| **Sacrifício** | "Vida por poder. Golpes devastadores." | Vol. XXIII, Cap. 44 |

- Todo Eco concede: habilidade ativa, passiva, transformação visual e interação
  ambiental — "Nunca apenas aumentar dano." (Vol. X, Cap. 17)
- "Os Ecos não são habilidades. São filosofias. Cada Eco modifica: Combate,
  Movimento, Visual, Diálogos, Reações dos NPCs, Final do jogo. **O jogador nunca
  consegue dominar todos em uma única campanha.**" (Vol. XXI, Cap. 5)
- Um Eco influencia exploração, narrativa, aparência, diálogos e finais
  (Vol. X, Apêndice C). Cada Eco possui um tema musical próprio — leitmotiv:
  "O jogador deve reconhecer um Eco apenas ouvindo poucas notas." (Vol. VIII,
  Cap. 24). Assinaturas sonoras (Vol. XX, Cap. 9): Ordem — som cristalino,
  precisão, pouca reverberação; Liberdade — sons orgânicos, vento, movimento;
  Memória — sons invertidos, ecos, sussurros. Instrumentação (Vol. XX, Cap. 4):
  Ordem — cordas, coro masculino, metais, percussão rígida; Liberdade — flautas,
  cordas dedilhadas, vento, ritmos assimétricos; Memória — piano, violoncelo,
  reverberação longa, coro distante; Sacrifício — tambores, cantos graves,
  bronzes, respirações.
- **Afinidade (Vol. XXI, Cap. 6):** "Quanto mais um Eco é utilizado. Mais ele
  cresce. Não por XP. Por comportamento." Surgem novos efeitos, mudanças visuais,
  e NPCs percebem. **Corrupção (Vol. XXI, Cap. 27):** buscar poder demais em um
  único Eco gera efeitos colaterais (ex.: afinidade extrema com Ordem — golpes
  mais fortes, esquivas ligeiramente mais lentas, NPCs ligados à Liberdade passam
  a desconfiar). "Não é punição. É consequência."
- **Transformação do protagonista (Vol. II, Cap. 16; Vol. III, Cap. 20; Vol. XXI,
  Cap. 7):** quatro camadas ao mesmo tempo — Gameplay (novas habilidades, novos
  ataques, novos movimentos); Visual (nova capa, novos olhos, novas partículas,
  mudança na espada, mudança no corpo — rachaduras luminosas surgem na pele, os
  olhos mudam de cor); Narrativa (NPCs reagem diferente, chefes comentam, finais
  mudam); Mundo (portas, ruínas, segredos, altares, inimigos — "Tudo muda").
  Ordem da transformação: olhos → tecidos → armadura → aura → animações →
  postura. Camada social: alguns NPCs passam a reverenciá-lo, outros a temê-lo,
  alguns se recusam a conversar — conforme os Ecos dominantes. Reações de exemplo
  (Vol. VII, Cap. 20): Ordem dominante — "Você já não caminha... você julga.";
  Liberdade dominante — "Você parece impossível de prender."; Memória dominante —
  "Seus olhos carregam vozes antigas."
- **Árvore de Ecos (Vol. XXI, Cap. 17):** "Cada Eco possui uma constelação própria.
  Não uma árvore tradicional. Constelações possuem nós, conexões, ramificações,
  interseções. Visualmente. Parece um céu antigo."
- O protagonista foi formado quando vários Ecos destruídos tentaram ocupar o mesmo
  vazio; é "a primeira entidade sem um Eco dominante. Por isso, pode absorver
  qualquer um." (Vol. XI, Cap. 17)

### 3.4 Onde se obtém cada Eco — quase tudo a definir

- Regra geral: a recompensa por derrotar um chefe é um Eco (Vol. V, Cap. 21);
  Arautos "protegem Ecos" (Vol. V, Cap. 3, Classe VI); segredos podem esconder
  "um Eco raro" (Vol. VI, Cap. 16); Elites carregam "um Eco menor" (Vol. V,
  Cap. 22).
- **Únicos casos confirmados:**
  - **Eco da Ordem** — recompensa do Último Arauto (Vol. XII, Cap. 7).
  - **Eco do Sacrifício** — obtido após derrotar o Último Arauto (Vol. XXI,
    Cap. 16). **CONTRADIÇÃO com o item anterior — ver §10.**
- Nenhum local, chefe ou condição de obtenção é dado para Memória, Liberdade ou
  qualquer outro Eco. A Linha de Progressão (Vol. XXI, Apêndice A) menciona apenas
  "Primeiro Eco" (após o Dash, no prólogo) e "Novo Eco" (após o Arauto I), sem
  nomeá-los. **A definir com o Murilo.**
- **Absorção (Vol. XIV, Cap. 15):** "Quando um boss morre, o Eco não entra
  imediatamente no protagonista. Ele reage. Resiste. Observa. Só então escolhe
  um novo portador." Absorver um Eco deve ser um dos momentos mais marcantes do
  jogo — mudança visual, mudança sonora, reação do cenário, reação dos NPCs,
  mudança na postura (Vol. XIII, Cap. 8). Assinatura sonora: toda absorção toca
  um intervalo musical específico de **três notas**, que reaparece em trailers,
  menus, tela inicial e créditos (Vol. XX, Apêndice C).
- **Double Jump:** "Somente após Eco específico" (Vol. II, Cap. 4) — **qual Eco
  não é dito**. A definir com o Murilo.

### 3.5 Cores oficiais — CONTRADIÇÃO INTERNA (decidir com o Murilo)

A Bíblia atribui as cores de Memória e Liberdade de forma **invertida** em dois
volumes diferentes. Verificado diretamente no texto:

| Eco | Vol. II, Cap. 17 + Vol. VIII, Cap. 5 (v0.1) | Vol. XIX, Cap. 17 (v1.0) |
|---|---|---|
| **Ordem** | Dourado (linhas douradas, runas) | Branco → Dourado → Geometria |
| **Memória** | **Azul. Turquesa. Prata.** Partículas lentas. | **Roxo → Âmbar → Poeira** |
| **Liberdade** | **Roxo. Magenta. Violeta.** Energia caótica. | **Azul → Turquesa → Movimento** |
| **Sacrifício** | — (não citado) | Vermelho → Cinza → Cinzas |

- Paleta geral do mundo (Vol. I, §7): cinzas, bronze, branco mármore, dourado
  antigo, **roxo dos Ecos**, vermelho profundo, azul frio. O "roxo dos Ecos" não é
  atribuído a um Eco específico.
- **O trabalho visual atual do jogo segue Memória = azul/turquesa e Liberdade =
  roxo** (Vol. II/VIII). Como os Volumes X–XXVII são "Versão 1.0" (revisão mais
  recente) e I–IX são "Versão 0.1", o Vol. XIX pode representar uma revisão
  intencional — ou um erro. **Não escolher sozinho: decidir com o Murilo e
  registrar a decisão aqui.**
- Luz por Eco (Vol. IV, Cap. 20; Vol. VIII, Cap. 6): Eco próximo → luz pulsa;
  Eco proibido → luz violeta. Ver §7.

---

## 4. Chefes: lista, ordem, mecânicas principais

### 4.1 Regras de design de chefes (valem para todos)

- Perguntas obrigatórias (Vol. I, §14): Quem ele era? Quem ele é? Por que continua
  vivo? O que protege? Qual Eco carrega? Por que o jogador precisa derrotá-lo?
  (Variante no Vol. III, Cap. 16: "Qual mentira acredita? Qual Eco o sustenta?")
- Cinco pilares de um grande boss (Vol. XIV, Cap. 2): Identidade, Narrativa,
  Mecânica, Espetáculo, Transformação. "Se faltar um desses pilares, o chefe
  ainda não está pronto."
- Chefe = evento (Vol. I, §19): a luta nunca começa imediatamente — Entrada,
  Silêncio, Câmera, Animação, Nome, Música, Combate, Derrota, Pós-combate, Eco,
  Transformação.
- Framework único (Vol. IV, Cap. 10): Entrada → Introdução → Fase 1 → Transição →
  Fase 2 → Derrota → Cutscene → Entrega do Eco. "Nenhum boss será feito 'na mão'."
- Estrutura dramática (Vol. V, Cap. 14; Vol. XIV, Cap. 3): Introdução → Primeiro
  Contato → Leitura → Domínio → Transformação → Desespero → Vitória → Silêncio.
  "Não importa se dura dois minutos. Ou quinze." "Nunca apenas aumentar HP."
- Fases (Vol. XIV, Cap. 11): idealmente **2 ou 3**; mais do que isso, só com
  justificativa narrativa. Cada fase muda ataques, arena, música, velocidade,
  visual e narrativa — "Nunca apenas dano maior." (Vol. V, Caps. 15–16)
- Transformação (Vol. XIV, Cap. 10; Vol. XXII, Cap. 26): todo chefe principal muda
  ritmo, música, arena, IA, efeitos, movimentos e personalidade — "o jogador
  precisa sentir que começou outra luta". Transformações têm custo: quebra a
  própria arma, arranca um braço, abandona a armadura, aceita um Eco proibido.
  Formas: inicial → corrompida → divina → desesperada (nem todas precisam ser
  usadas — cada uma deve contar uma história).
- Morte do chefe (Vol. V, Cap. 20; Vol. XIV, Cap. 14; Vol. XXII, Cap. 22):
  "Chefes não morrem. Quando derrotados, não desaparecem. Eles se desfazem" —
  viram pedra, cinzas, luz, raízes, cristais, Ecos. "O chefe nunca explode. Ele
  encerra sua história." Pode ajoelhar, virar pedra, desintegrar, virar pó,
  entregar seu Eco, falar ou sorrir. "Ele cai. Respira. Olha para o protagonista.
  Aceita o fim. Cada morte deve carregar emoção."
- Arena (Vol. V, Cap. 19; Vol. XIV, Cap. 12; Vol. XXII, Cap. 14): "Toda arena
  comunica quem era o chefe. Nada aleatório." "A arena também luta. Colunas
  quebram. Piso desmorona. Luz muda. Estátuas caem. O cenário participa."
  O Sistema de Arena controla portões, música, câmera, eventos, cutscene e drops
  (Vol. X, Cap. 22).
- Telegraphs (Vol. V, Caps. 4–5; Vol. XIV, Cap. 8; Vol. XXII, Cap. 6): todo
  ataque importante precisa de preparação — nunca instantâneo, mas nunca óbvio
  demais: ombro gira, casco prende no chão, olhos mudam de cor, a arena vibra,
  a arma brilha. "Quanto mais poderoso, mais clara deve ser a preparação."
- IA de chefe (Vol. XXII, Caps. 17–19): avalia distância, tempo, posição, estado
  da arena, fase e uso repetitivo do jogador — não segue apenas uma sequência.
  Se o jogador repetir sempre a mesma estratégia, o chefe adapta pequenas
  respostas — não para punir, mas para incentivar variedade. Janelas de
  vulnerabilidade: depois de um ataque pesado, após errar uma investida, durante
  uma transformação. Chefes obedecem às mesmas regras do jogador (Vol. XXIII,
  Cap. 43): "Se um ataque parece lento. Ele realmente é lento. [...] Nada de
  exceções invisíveis." Hyper Armor reservado para chefes (Vol. XXIII, Cap. 33).
- Pré-figuração (Vol. XIV, Cap. 5): todo grande chefe deve ser visto muito antes,
  através de pegadas, esculturas, cadáveres, murais, relatos e ruínas. Medo por
  sugestão (Vol. XXII, Caps. 20–21): pegadas gigantes, marcas nas paredes, NPCs
  comentando, música distante, silêncio repentino. "Mostrar o chefe agindo. Uma
  ação vale mais que um discurso." Evitar longas cutscenes.
- Música de chefe (Vol. XIV, Cap. 13): cada fase possui pequenas alterações —
  novos instrumentos, novo coral, nova intensidade; "nunca trocar completamente
  de música. Ela evolui junto com o chefe."
- Recompensa (Vol. V, Cap. 21; Vol. XIV, Cap. 18; Vol. XXII, Cap. 23): sempre
  múltiplas — novo Eco, novo poder, novo trecho de lore, mudança visual, novo
  diálogo, novo caminho. "Sempre múltiplas recompensas." Jamais "+300 Ouro" ou
  "+500 XP". A principal recompensa é sempre: Eco → Nova habilidade → Nova região
  → Lore → Mudança visual.
- Checklist de aprovação (Vol. XIV, Apêndice A): silhueta única? mecânica
  exclusiva? há transformação? o chefe ensina algo? a arena participa? a música
  evolui? a derrota tem impacto emocional? o Eco modifica o protagonista depois?
- Regra FromSoftware (Vol. XIV, Apêndice B): a métrica principal é que, após
  derrotá-lo, o jogador pense "Quero enfrentar esse chefe novamente."
- Teste dos 30 Segundos (Vol. V, Apêndice): num vídeo sem interface, sem barra de
  vida e sem texto, em 30 segundos um jogador deve responder: quem está dominando
  a luta? qual é o padrão do inimigo? onde estão as janelas de ataque? o inimigo
  parece único? a animação comunica claramente cada ação?
- Dados via Resources (Vol. IV, Cap. 7): `BossData` — Nome, HP, Ataques, Cooldown,
  Arena, Lore, Sprites, Partículas, Drops, Eco, Música. "O código nunca sabe qual
  boss existe. Ele apenas lê BossData."

### 4.2 Chefes nomeados

**Não existe uma lista completa e ordenada de chefes na Bíblia.** Apenas três nomes
aparecem, e o status de dois deles é ambíguo (ver §10).

#### O Último Arauto (o Minotauro) — o único chefe detalhado

- **Identidade:** "Primeiro grande chefe. Representa. Persistência. Dever.
  Sacrifício. Nunca abandonou seu posto. Mesmo depois da morte dos deuses.
  O jogador percebe. Ele não luta por ódio. Luta porque... não sabe fazer outra
  coisa." (Vol. III, Cap. 15). "O Minotauro. Não é apenas um guerreiro. É o último
  recipiente estável. Ele luta. Porque não consegue morrer. Seu Eco impede."
  (Vol. XI, Cap. 16). Os Arautos: "Antes eram campeões. Hoje... São prisões vivas.
  Cada Arauto carrega um Eco. Quanto mais tempo passa... Menos criatura. Mais
  monumento." (Vol. III, Cap. 14)
- **Posição:** chefe da **Catedral da Ordem** (Vol. VI, Cap. 7). Objetivo:
  "Ensinar. Não destruir o jogador." (Vol. V, Cap. 13). Apresenta golpes
  horizontais, golpes verticais, carga, rugido e Fase 2 — "Tudo claramente legível."
- **Verbo dominante:** Resistir (Vol. XXII, Cap. 16).
- **Formas (Vol. V, Cap. 18):** primeira forma ainda humana; segunda forma, o Eco
  assume; terceira forma, praticamente uma estátua viva; **últimos 10%:** seu corpo
  quebra — "O Eco luta sozinho. Essa última fase dura pouco, mas muda
  completamente a leitura do combate."
- **Revisão completa (Vol. XIV, Cap. 17):**
  - *Antes da luta:* machados gigantes presos em colunas, marcas profundas nas
    paredes, chifres esculpidos, cadáveres petrificados, pegadas enormes,
    respiração distante. "Nunca vê o chefe. Só suas consequências."
  - *Entrada:* ajoelhado, imóvel, como uma estátua; ao perceber o protagonista,
    não ruge — levanta lentamente e "a arena inteira vibra".
  - *Primeira fase:* movimentos lentos, precisos, pesados; "parece um guardião,
    não um monstro".
  - *Transformação:* o Eco rompe seu corpo; rachaduras douradas; os músculos se
    desfazem; partes da armadura flutuam; os chifres crescem; os olhos deixam de
    ser orgânicos. "Agora ele é um Avatar da Ordem."
  - *Segunda fase:* muito mais rápido; ataques geométricos; linhas perfeitas;
    explosões de luz; investidas impossíveis; a arena começa a se reorganizar —
    pilares sobem, pontes quebram, colunas se movem. "É como se a própria
    arquitetura obedecesse ao Eco."
  - *Derrota:* não cai; simplesmente para, olha para o protagonista, coloca a
    arma no chão, ajoelha, e o Eco abandona seu corpo "como se finalmente tivesse
    sido libertado".
- **Arena (Vol. V, Cap. 19):** templo militar; escudos, estátuas, armas, marcas de
  batalhas, correntes gigantes. **Vulnerabilidades (Vol. V, Cap. 9):** pernas,
  cabeça, costas.
- **Música (Vol. XX, Cap. 13):** primeira fase — percussão pesada, cordas lentas,
  respirações, "nada heroico"; segunda fase — entra um coral, metais, o ritmo
  acelera, "a música parece 'despertar' junto com ele".
- **Telegraph de exemplo (Vol. XXII, Cap. 6):** "Primeiro. Respira. → Bate o
  casco. → Abaixa a cabeça. → Só então investe."
- **Segunda fase — exemplo (Vol. XXII, Cap. 15):** "O Último Arauto quebra o
  próprio machado. Agora luta usando apenas os chifres. Ou abandona completamente
  a força física e passa a usar o Eco que protegia. O jogador precisa reaprender."
- **Recompensa:** Eco da Ordem (Vol. XII, Cap. 7: representa Persistência; Eco:
  Ordem; Transformação: Estátua Viva → Avatar do Eco → Colapso; Recompensa: Eco
  da Ordem). **Porém**, o Vol. XXI, Cap. 16, afirma que após derrotá-lo o
  protagonista obtém o **Eco do Sacrifício** — e os Vols. XX (Cap. 13), XXI
  (Cap. 16) e XXII (Caps. 15, 16, 21, 27) o tratam como **chefe final**:
  "Ele não luta porque odeia o protagonista. Ele luta porque acredita que, se
  falhar, o mundo acabará. Quando o jogador entende isso. A batalha deixa de ser
  contra um vilão. Passa a ser uma tragédia." **CONTRADIÇÃO — ver §10.**
  (Vol. XXI, Cap. 16: "Após derrotá-lo. O protagonista obtém. Eco do Sacrifício.
  Não um machado. Não uma espada. O verdadeiro prêmio é uma nova forma de jogar.")

#### A Testemunha Cega

- Verbo dominante: **Observar** (Vol. XXII, Cap. 16). Apresentada como exemplo de
  estilo de nome — "Não: 'Ciclope.' Mas: A Testemunha Cega" (Vol. XVIII,
  Cap. 26). Nenhuma outra informação: sem arena, ataques, fases, recompensa ou
  região. **Status ambíguo — ver §10.**

#### A Fome do Rio Negro

- Verbo dominante: **Consumir** (Vol. XXII, Cap. 16). Apresentada como exemplo de
  estilo de nome — "Não: 'Hidra.' Mas: A Fome do Rio Negro" (Vol. XVIII,
  Cap. 26). Nenhuma outra informação. **Status ambíguo — ver §10.**

### 4.3 Ordem dos chefes — a definir com o Murilo

- A única sequência explícita é genérica (Vol. XXI, Apêndice A): **Arauto I →
  Arauto II → Arauto III → Fim do Jogo** (com o Último Arauto como confronto
  final, segundo os volumes finais). "Após derrotar três Arautos. Um sacerdote
  perde sua fé." (Vol. XVII, Cap. 15) — sem identificar quem são os Arautos nem
  onde são enfrentados.
- Não é dito qual Arauto é a Testemunha Cega ou a Fome do Rio Negro, nem em que
  região cada um está. Não há lista de chefes por região (exceto o Último Arauto
  na Catedral).
- **Chefes secretos (Vol. XIV, Cap. 19):** "Os melhores chefes. Nem todo jogador
  encontra. Eles representam conceitos esquecidos. Ecos proibidos. Deuses apagados.
  Ideias abandonadas." Nenhum é nomeado.
- **Chefe final (Vol. XIV, Cap. 20):** "Jamais será 'o mais forte'. Será o mais
  significativo. O jogador deve terminar a luta debatendo seu significado. Não
  apenas comemorando a vitória." Nome, identidade e Eco não são dados.
- **Mini-chefes:** um por região, antes do boss (Vol. XVI, Cap. 5) — nenhum é
  nomeado ou descrito. **Elites:** "Todo mapa possui um Elite. Muito mais
  perigoso. Sem barra de chefe. Ele prepara o jogador." (Vol. XXII, Cap. 11)
- **Classes de chefes (Vol. V, Cap. 3):** Classe VI — Arautos: chefes secundários,
  protegem Ecos, sempre únicos. Classe VII — Divindades: grandes chefes, mudam
  as regras da luta.
- **Última Conversa (Vol. VII, Cap. 25):** antes do chefe final, um NPC pergunta:
  "Depois de tudo... você ainda acredita que os deuses morreram?" O jogo nunca
  responde.

---

## 5. Inimigos comuns por área

### 5.1 Filosofia e regras

- "Todo inimigo ensina alguma coisa. Se ele não ensina... Ele deve ser removido."
  (Vol. V, Cap. 1). "Inimigos comuns não são obstáculos. São linguagem. Cada novo
  inimigo deve ensinar algo novo ao jogador. Se dois inimigos ensinam exatamente
  a mesma coisa. Um deles provavelmente é desnecessário." (Vol. XV, Cap. 1)
- **Regra dos Três Encontros (Vol. XV, Cap. 3):** primeiro encontro — "Que criatura
  é essa?"; segundo — "Agora entendi o ataque."; terceiro — "Consigo derrotá-la
  sem tomar dano." Depois disso, misturá-la com outras.
- Progressão nunca apenas aumentando HP — através de novos padrões, novas
  combinações, novos ambientes, novas sinergias (Vol. XV, Cap. 4).
- "Em vez de criar cinquenta inimigos diferentes. Criar vinte excelentes. Depois.
  Misturá-los. A variedade nasce das combinações. Não apenas da quantidade."
  (Vol. XV, Cap. 29)
- "Nunca colocar cinco inimigos iguais. Misturar funções. Um pressiona. Outro
  protege. Outro ataca à distância. Outro controla espaço." (Vol. XXIII, Cap. 37)
- Posicionamento (Vol. XV, Cap. 27): "Nunca colocar inimigos aleatoriamente. Cada
  posicionamento responde. Por que ele está aqui? O que protege? O que espera?
  O que procura?"
- Drops (Vol. XV, Cap. 28): "Todo drop conta uma história. Um guardião. Talvez
  deixe cair uma chave antiga. Um cultista. Um pergaminho queimado. Uma besta.
  Um osso marcado por runas. Nada deve parecer um item genérico de RPG."
- Morte (Vol. VIII, Cap. 18): "Cada inimigo morre diferente." Alguns viram pedra,
  cinzas, cristais, luz, flores, raízes, poeira dourada. "Nunca apenas desaparecem."
- **Elites (Vol. V, Cap. 22; Vol. XV, Cap. 13):** um Elite nasce de um inimigo
  comum, mas recebe novo padrão de IA, novo conjunto de ataques, maior
  agressividade, efeitos visuais próprios e "um Eco menor que altera sua
  aparência". "Não são apenas versões maiores. Recebem: novo moveset, novo
  comportamento, novo visual, nova recompensa. Encontrar um Elite deve gerar
  tensão imediata."
- Ficha de Inimigo obrigatória (Vol. XII, Cap. 4): Nome, Codinome, Classe, Lore,
  Altura, Peso, Silhueta, Eco, Região, Vida, Velocidade, Ataques, IA, Animações,
  Sons, Drops, Fraquezas, Resistências, Partículas, Música, Variações, Versão
  Elite. **Apenas o exemplo da Sentinela de Mármore está preenchido (abaixo).**

### 5.2 Classes e famílias

**Classes (Vol. V, Cap. 3):** I — Servos (ensinar controles: soldados petrificados,
cultistas, guardas); II — Predadores (forçam movimentação; saltam, correm,
perseguem); III — Sentinelas (protegem áreas; pouco móveis; muito resistentes);
IV — Conjuradores (atacam à distância; criam armadilhas; invocam criaturas);
V — Elite (misturam várias mecânicas; possuem barras próprias; quase mini-chefes);
VI — Arautos (chefes secundários; protegem Ecos; sempre únicos); VII — Divindades
(grandes chefes; mudam regras da luta).

**Funções (Vol. XV, Cap. 2):** Duelista (ensina timing); Executor (pune erros);
Suporte (modifica outros inimigos); Controlador (controla espaço); Elite (mistura
várias funções). "Jamais criar um inimigo sem saber qual dessas funções ele exerce."

**Famílias (Vol. XV, Cap. 5):** Guardiões, Corrompidos, Bestas, Arautos, Cultistas,
Fragmentos, Construtos, Ecos. (Variante no Vol. XXII, Cap. 2: Fauna — lobos,
corvos, serpentes, insetos; Peregrinos — humanos, soldados, cultistas,
sobreviventes; Fragmentos — criaturas nascidas dos Ecos, sem anatomia convencional;
Guardiões — construtos antigos, estátuas, armaduras, autômatos; Arautos — chefes.)

- Guardiões: "Criados para proteger templos. Movimentos lentos. Precisos. Ataques
  pesados. Poucas animações. Muito impacto." (Vol. XV, Cap. 6)
- Corrompidos: "Antigos humanos. O Eco deformou seus corpos. Atacam de maneira
  imprevisível. Silhuetas quebradas. Animações desconfortáveis." (Vol. XV, Cap. 7)
- Bestas: "Não lutam. Caçam. Nunca ficam paradas esperando. Cercam. Saltam.
  Recuam. Observam." (Vol. XV, Cap. 8)
- Cultistas: "Inteligentes. Usam ferramentas. Acendem tochas. Fecham portas.
  Chamam reforços. Recuam. Cooperam." (Vol. XV, Cap. 9)
- Fragmentos: "São pequenos Ecos conscientes. Não possuem carne. Não possuem olhos.
  Não possuem rosto. Representam conceitos. Mais próximos de fenômenos do que de
  animais." (Vol. XV, Cap. 10)
- Construtos: "Estátuas. Máquinas. Armaduras. Objetos. Animados por Ecos. Não
  respiram. Não sangram. Mas parecem vivos." (Vol. XV, Cap. 11)
- Relação com o Eco da região (Vol. XV, Cap. 23): área dominada pela Ordem tem
  inimigos disciplinados, formações, posturas rígidas, ataques sincronizados;
  área dominada pela Liberdade tem criaturas caóticas, ataques irregulares, pouca
  previsibilidade. "Inimigos de uma mesma região compartilham linguagem visual.
  Mesmo sem repetir modelos. O jogador entende. 'Esses pertencem ao Eco da
  Memória.'" (Vol. XXII, Cap. 10)
- Ecossistema (Vol. V, Cap. 24; Vol. XV, Cap. 21): sentinelas defendem altares;
  corvos alimentam-se dos Ecos dispersos; sacerdotes invocam construtos;
  construtos protegem bibliotecas; parasitas cristalinos corrompem gigantes
  adormecidos. "Bestas caçam cultistas. Guardiões ignoram animais. Fragmentos
  evitam luz. Construtos nunca descansam."
- Comportamento fora de combate (Vol. XV, Cap. 20): alguns rezam, dormem, observam,
  afiam armas, conversam, escrevem, comem. "O mundo parece vivo." Nem todos atacam
  imediatamente — alguns observam, fogem, testam distância, imitam movimentos,
  chamam aliados (Vol. XV, Cap. 22). Cooperação (Vol. XV, Cap. 15): um escudeiro
  protege enquanto um arqueiro dispara; um sacerdote fortalece enquanto guerreiros
  avançam.
- **IA (Vol. I, §18; Vol. IV, Cap. 9; Vol. V, Caps. 10–12; Vol. X, Caps. 19–20;
  Vol. XV, Cap. 14):** estados Idle, Patrulha, Investigação, Combate, Retorno,
  Atordoamento, Morte. Fluxo: Percepção → Análise → Escolha → Execução →
  Reavaliação — "Nunca agir aleatoriamente." / "nunca executar ataques aleatórios".
  Todo inimigo responde três perguntas: "O jogador está perto? → Posso atacar? →
  Vale a pena atacar agora?" Percepção inclui campo de visão, audição, memória,
  distância e prioridade. Arquétipos de IA nomeados (sem descrição): Guardião,
  Caçador, Berserker, Estrategista, Covarde, Sacerdote, Executor.
- Matriz de encontros (Vol. XV, Apêndice B): 3 Duelistas (ensinar esquiva e
  leitura); 1 Guardião + 2 Arqueiros (pressionar posicionamento); 1 Cultista +
  3 Corrompidos (priorizar alvos); 2 Bestas + 1 Elite (mobilidade e controle);
  Fragmentos + Construtos (alternar ameaça física e conceitual).
- Escalada de encontros por região (Vol. XXII, Apêndice B): inimigo comum → dois
  inimigos combinados → nova família de inimigos → Elite → mistura de famílias →
  mini-chefe → chefe principal.
- Sons por família (Vol. XX, Cap. 16): Construtos — pedra, metal, gravidade;
  Bestas — respiração, patas, rosnados; Fragmentos — vidro, luz, cristal;
  Cultistas — correntes, tecidos, sussurros. Partículas próprias por inimigo
  (Vol. XXIII, Cap. 28): pedra, poeira, cinzas, luz, cristal — "Nem tudo sangra."

### 5.3 Catálogo nominal — apenas 3 áreas têm lista (Vol. V, Cap. 25)

O capítulo afirma que cada inimigo "deve possuir ficha técnica completa (vida, IA,
ataques, animações, lore e drops) em documentos próprios" — **mas essas fichas não
estão na Bíblia**. Apenas 15 inimigos são nomeados:

**Catedral da Ordem:** Hoplita Petrificado · Arqueiro de Bronze · Estátua
Vigilante · Servo Acorrentado · Centurião Sem Face.

**Biblioteca Afogada:** Escriba Cego · Pergaminho Vivo · Lampreia Etérea ·
Bibliotecário Corrompido · Gárgula de Tinta.

**Jardim das Raízes Eternas:** Ninfa Fossilizada · Cervo Marmóreo · Videira
Predatória · Sátiro Degenerado · Colosso Floral.

**Sem lista:** Entrada, Vila dos Peregrinos, Minas dos Ecos, O Abismo,
Mausoléu das Vozes. Trono Partido: "Nenhum inimigo comum. Apenas chefes."
(Vol. VI, Cap. 13). **A definir com o Murilo.**

### 5.4 Inimigos detalhados (exemplos)

- **Sentinela de Mármore (Vol. XII, Cap. 5 — único exemplo de Ficha de Inimigo
  preenchida):** Classe Guardião; Eco: Ordem; Função: "Ensinar defesa e leitura
  de ataques"; Ataques: Golpe Horizontal, Escudo, Investida, Pisão; Fraqueza:
  Costas. Região **não informada**.
- **Guardião da Coluna (Vol. XV, Cap. 24):** Família Construto; Eco: Ordem; Função:
  Controlador. "Permanece imóvel. Só desperta quando o jogador cruza determinada
  linha." Ataques: Golpe vertical → Empurrão → Escudo → Investida curta.
  Fraqueza: costas expostas durante recuperação.
- **Peregrino Corrompido (Vol. XV, Cap. 25):** Família Corrompido; Eco: Memória;
  Função: Duelista. "Anda lentamente. Mas acelera após sofrer dano. Às vezes
  interrompe o combate para observar uma estátua. Como se lembrasse de algo."
- **Fragmento da Dúvida (Vol. XV, Cap. 26):** Família Fragmento; forma: poliedro
  flutuante; olhos: nenhum. Ataques: Duplicação → Laser → Distorção → Silêncio.
  Ao morrer: "Não explode. Desfaz-se em pequenos símbolos luminosos."
- **Evolução regional de arquétipos (Vol. XV, Apêndice C):** os mesmos arquétipos
  evoluem conforme o jogador avança — Guardião de Pedra (Templo Inicial) →
  Guardião de Bronze (Cidade Sagrada) → Guardião Dourado (Palácio da Ordem) →
  Guardião Quebrado (Ruínas Finais). (Os nomes de lugar aqui — Templo Inicial,
  Cidade Sagrada, Palácio da Ordem, Ruínas Finais — são palcos do exemplo, não
  regiões confirmadas.)

---

## 6. Sistemas

### 6.1 Combate

**Filosofia (Vol. V, Caps. 1–7; Vol. XXIII):**
- "O combate não é sobre matar. É sobre dominar." O jogador vence porque
  "observou, aprendeu, adaptou, executou" — "Nunca porque tinha level maior."
- Tríade do combate (Vol. V, Cap. 2): **Leitura** (identifica o ataque) →
  **Decisão** ("Esquivar? Dash? Atacar? Esperar?") → **Execução** (timing,
  precisão, impacto). "Todo inimigo segue essa lógica."
- Triângulo (Vol. XXIII, Cap. 2): Ataque → Esquiva → Posicionamento. "Todo golpe
  responde quatro perguntas. Posso acertar? Vale a pena? Qual o risco? Qual a
  recompensa?" (Vol. XXIII, Cap. 1)
- "Difícil. Nunca injusto." O jogador deve pensar "Eu errei." Nunca "O jogo
  roubou." (Vol. V, Cap. 7)
- Ritmo (Vol. V, Cap. 6): "Pressão → Alívio → Pressão → Explosão → Silêncio."
  "Chefes nunca atacam sem pausa. A pausa é parte da luta."
- 12 Mandamentos do Combate (Vol. XXIII, Apêndice A): todo golpe possui
  compromisso; todo impacto possui peso; toda morte parece justa; toda esquiva
  tem propósito; todo chefe ensina algo; nenhuma animação existe sem função;
  o jogador aprende observando; o áudio reforça a leitura; o cenário participa
  do combate; a progressão amplia possibilidades, não remove desafios; precisão
  é mais importante que espetáculo; o combate deve ser divertido mesmo contra
  um único inimigo.

**Fluxo e estrutura de ataques (Vol. X, Caps. 8–16; Vol. II, Caps. 6–12):**
- Fluxo: Input → Animation → Hitbox → Collision → Damage → Reaction → Recovery;
  cada etapa independente. Todo ataque possui Startup → Active Frames → Recovery
  → Cooldown. Cada golpe tem 5 etapas com animação própria: Preparação →
  Execução → Impacto → Recuperação → Retorno (Vol. VIII, Cap. 16).
- Ataque básico (Vol. II, Cap. 6): "A espada define o jogo. Ela precisa parecer
  pesada." Startup — pequena preparação, nunca instantâneo; Swing — movimento
  rápido, arco limpo; Impacto — Hit Stop, Flash, Som, Partículas, Shake;
  Recovery — pequena vulnerabilidade.
- Combo (Vol. II, Cap. 7; Vol. X, Cap. 16): no início, 3 golpes; depois, novos
  Ecos desbloqueiam quarto golpe, finalizador, ataque giratório, ataque aéreo.
  "O protagonista não possui combos gigantes. Ataques são poucos, mas extremamente
  refinados." Lista: Ataque 1 → Ataque 2 → Ataque carregado → Ataque aéreo →
  Ataque descendente → Contra-ataque.
- Golpes (Vol. XXIII, Caps. 15–21): ataque leve (rápido, baixo compromisso, menor
  dano); ataque forte (lento, alto compromisso, grande alcance, maior stagger);
  ataque aéreo com identidade própria; **ataque descendente — "Extremamente
  importante. Permite: Mobilidade, Puzzle, Combate, Exploração"**; dash attack;
  dash cancel após acertar. "Poucos [combos]. Bem distintos. Não queremos cinquenta
  golpes. Queremos cinco excelentes."
- **Parry (Vol. XXIII, Cap. 13):** "Extremamente difícil. Extremamente
  recompensador. Não obrigatório. Mas poderoso." — **Atenção:** parry/bloqueio/
  contra-ataque **não são mencionados** nos Volumes V–VIII nem no Vol. II
  (apenas "Contra-ataques" como estilo do Eco da Ordem, Vol. II, Cap. 17, e
  "Contra-ataque" na lista de golpes do Vol. X, Cap. 16). O ataque descendente
  quebra pisos, o dash atravessa barreiras frágeis, o parry ativa mecanismos
  antigos — "O combate alimenta a exploração." (Vol. XXIII, Cap. 42)
- Cancelamentos permitidos (Vol. XXIII, Cap. 7): "Ataque → Dash; Ataque → Parry;
  Ataque → Pulo. Jamais permitir cancelar tudo."
- **Sem estamina tradicional (Vol. II, Cap. 15; Vol. X, Cap. 18):** "O jogo não
  utilizará estamina tradicional. O ritmo deve incentivar agressividade
  inteligente, não gerenciamento constante de barra." A limitação é dada por tempo
  de recuperação, posicionamento e risco.
- Hitboxes (Vol. V, Caps. 8–9; Vol. X, Caps. 14–15; Vol. XXIII, Caps. 8–10):
  "A hitbox nunca pode parecer maior que a animação. O jogador precisa confiar
  no jogo." Hitboxes representam a arma, não o personagem inteiro. Inimigos
  possuem vulnerabilidades claras (ex.: escudo → cabeça vulnerável; braço →
  peito aberto; Minotauro → pernas, cabeça, costas). Hurtboxes parciais; alcance
  nunca invisível.
- **Números de game feel (os únicos valores numéricos de combate na Bíblia):**
  - Hit Stop (Vol. II, Cap. 8): inimigo pequeno 2 frames; médio 3–4 frames;
    boss 5–8 frames; crítico 10 frames. (Vol. XXIII, Cap. 4: "entre 3 e 8 frames,
    dependendo da força do golpe".) "Obrigatório. Jogos sem Hit Stop parecem
    'sem peso'."
  - Screenshake (Vol. II, Cap. 9): golpe comum 0.5; golpe pesado 1.0; boss 2.0;
    terremoto 3+. "Jamais exagerar. Pequeno. Controlado."
  - Knockback (Vol. II, Cap. 12): player pequeno; boss muito pequeno; inimigos
    comuns moderado; inimigos leves grande. (Vol. XXIII, Cap. 25: "Muito pouco".)
  - Buffer de input: aproximadamente **120 ms** (Vol. XXIII, Cap. 34).
    Coyote time: cerca de **80 ms** depois de sair da plataforma (Vol. XXIII,
    Cap. 35). Jump buffer obrigatório (Vol. II, Cap. 4; Vol. X, Cap. 7).
  - Feedback de impacto, cinco camadas (Vol. XXIII, Cap. 26): Hit stop → Som →
    Shake → Partículas → Animação. "O jogador deve 'sentir' o dano antes de
    vê-lo." (Vol. V, Cap. 23)
- **Movimento (Vol. II, Caps. 3–5; Vol. X, Caps. 3–7):** prioridade absoluta,
  acima de combate e gráficos. Aceleração "instantânea nos primeiros pixels,
  depois suavizada"; desaceleração muito curta — "O personagem nunca deve
  deslizar." Velocidades: andar 60%, corrida 100%, sprint (caso exista) 130%.
  Pulo: subida rápida, apogeu curto, queda mais rápida que a subida; Variable
  Jump Height; Air Control moderado. **Double Jump somente após Eco específico**
  (Eco não nomeado — ver §3.4). Dash: distância fixa, invulnerabilidade parcial,
  cancelável, interrompe animações, cooldown visual, partículas obrigatórias,
  afterimage, som específico; "O Dash não é apenas mobilidade. É uma ferramenta
  ofensiva." I-frames limitados — "nunca transformar dash em teletransporte"
  (Vol. X, Cap. 13). Dash Cancel permitido em Idle, Walk, Run e Attack Recovery;
  proibido em Hit Stun e Death. Combate aéreo: atacar, dash, cancelar, pousar
  rapidamente — "Nunca ficar preso no ar."
- **Vida e cura (Vol. II, Caps. 13–14):** "Não usar números gigantes. Preferir
  poucos pontos. Mais legível." (Sem valores.) A cura "precisa exigir decisão.
  Nunca instantânea": animação → som → partículas → recuperação. Item, quantidade
  e limite **não definidos**.
- **Stagger (Vol. XXIII, Cap. 14):** ataques pesados acumulam postura; quando
  quebra, o inimigo fica vulnerável. "Não é stun infinito. É oportunidade."
  Super Armor (Cap. 32) e Hyper Armor (Cap. 33, reservado para chefes).
  Prioridade de golpes: leve, médio, pesado, especial (Cap. 31).
- **Ordem de aprendizado (Vol. XXIII, Cap. 41):** Ataque → Dash → Ataque aéreo →
  Dash Attack → Ataque descendente → Parry → Combinações entre Ecos.
- **Estados do jogador (Vol. II, Cap. 20):** Idle, Walk, Run, Jump, Fall, Land,
  Dash, Attack_1, Attack_2, Attack_3, Air_Attack, Hurt, Heal, Interact, Death.
  Cada estado define animação, velocidade permitida, entradas aceitas, transições
  válidas, efeitos visuais, sons e hitboxes/hurtboxes.
- **Loop principal (Vol. II, Cap. 2):** Explorar → Descobrir um novo caminho →
  Enfrentar inimigos → Aprender padrões → Derrotar mini-chefe → Receber novo Eco
  → Alteração visual → Nova habilidade → Explorar área anteriormente inacessível
  → Encontrar novo chefe → Absorver novo Eco → Transformação → Repetir. "Nenhuma
  mecânica deve existir fora desse ciclo."
- **Câmera (Vol. IV, Cap. 19; Vol. X, Cap. 27):** não pertence ao Player — é um
  sistema independente que segue, treme, dá zoom, trava, move, foca boss e foca
  cutscene. Estados: Exploração, Boss, Puzzle, Cutscene, Queda, Panorâmica.
  "Ela nunca apenas segue o jogador."

### 6.2 Armas, armaduras e relíquias

- **Armas (Vol. XXI, Caps. 8–9):** "Poucas. Muito poucas." Não existirão
  "Espada +1 / Espada +2 / Espada +3". Existem: **Espada do Primeiro Juramento ·
  Lâmina das Cinzas · Lança da Aurora · Martelo do Colosso.** "Cada uma muda o
  gameplay." Uma arma nunca melhora apenas dano — pode ganhar novo combo, novo
  alcance, novo golpe carregado, novo efeito ou nova interação com Ecos.
  **Atenção:** nos Volumes V–VIII não há lista de armas — só a espada do
  protagonista é mencionada. Nenhum moveset, dano ou escalonamento é detalhado
  em nenhum volume. A definir com o Murilo quais armas entram e quando.
- **Armaduras (Vol. XXI, Caps. 10–11):** influenciam velocidade, peso, animações,
  afinidade e resistências. Peso inspirado em Souls, simplificado: **Leve →
  Médio → Pesado.** Nenhuma armadura é nomeada.
- **Relíquias (Vol. X, Cap. 25; Vol. XXI, Caps. 12–13):** equipamentos passivos.
  Exemplos: **Máscara rachada · Pena dourada · Fragmento de estátua · Olho
  petrificado.** "Cada relíquia altera profundamente algum sistema." Slots:
  "Poucos. No máximo seis. Cada escolha importa." Exemplos de efeito: dash maior,
  mais vida, Eco mais forte, novos movimentos. "Jamais apenas +5% dano." Toda
  relíquia possui origem, portador, Eco, história e função.
- **Craft (Vol. XXI, Cap. 19):** melhorar equipamentos exige "Materiais, História,
  NPC correto, Local correto. Não apenas recursos." (Vol. XIX, Cap. 22: criar
  equipamentos deve parecer um ritual — martelos, faíscas, runas, símbolos,
  animações.)

### 6.3 Progressão e economia

- **Cinco camadas simultâneas (Vol. XXI, Cap. 2):** Física (vida, resistência,
  ataque, mobilidade); Espiritual (Ecos, afinidade, transformações, novas
  habilidades); Conhecimento (novas regiões, lore, segredos, atalhos); Social
  (NPCs, comerciantes, facções, histórias); Mundo (chefes mortos, eventos,
  mudanças ambientais, novos inimigos).
- **Não há XP, níveis nem ouro como recompensa** (Vol. V, Cap. 21; Vol. II,
  Cap. 18): "Nunca usar: +2 dano, +5 defesa como recompensa principal. As
  melhores recompensas devem mudar a forma de jogar." Exemplos: dash aéreo,
  ataque descendente, agarrar em correntes, refletir projéteis, atravessar
  névoas, enxergar ecos invisíveis.
- **Fragmentos (Vol. XXI, Cap. 3; Vol. XIX, Cap. 6):** moeda principal —
  "Representam pedaços da realidade. Não ouro. Não almas. São ecos cristalizados
  do mundo." Usados para: evoluir armas; desbloquear rituais; melhorar
  equipamentos; comprar mapas antigos; fortalecer santuários. No HUD, a moeda
  aparece como "Fragmentos → Vestígios → Cinzas → Resquícios. O nome reforça o
  universo." (Vol. XIX, Cap. 6 — "Jamais usar: 99999.")
- **Morte e perda (Vol. XXI, Cap. 4):** o protagonista perde seus Fragmentos, que
  permanecem no local da morte, mas "começam lentamente a se dissipar. Quanto
  mais tempo demorar para recuperá-los. Menos restará."
- **Escala de poder (Vol. XXI, Cap. 24):** "O protagonista termina aproximadamente
  três vezes mais forte que no início. Não vinte vezes. Inimigos continuam
  perigosos."
- **Ritmo de recompensa (Vol. XXI, Cap. 14; Apêndice B):** a cada ~15 minutos o
  jogador deve conquistar algo (nova arma, habilidade, NPC, região, atalho, Eco
  ou relíquia — "Nunca apenas Fragmentos"). Cadência: curto prazo (5–10 min):
  Fragmentos, consumíveis, pequenas descobertas; médio prazo (15–30 min):
  relíquias, atalhos, NPCs, habilidades; longo prazo (45–90 min): novos Ecos,
  chefes, transformações, regiões.
- **Teste de progressão (Vol. XXI, Cap. 29):** "Remova todos os números da tela.
  O jogador ainda percebe que ficou mais forte? Se a resposta for sim. O sistema
  funciona. Porque a evolução é sentida nas animações, nas habilidades e na
  forma de enfrentar desafios."
- **Comerciantes (Vol. XXI, Cap. 20):** Ferreiro, Cartógrafo, Erudita,
  Colecionador, Mercador errante. "Eles nunca vendem tudo." Cada um especializa-se
  em algo. (Vol. XIX, Cap. 21: lojas parecem negociações reais — baús, caixas,
  relíquias, pergaminhos — "Não uma tabela.")
- **Mercado Negro (Vol. XXI, Cap. 26):** "Existe um comerciante misterioso. Ele
  vende poder. Mas cobra memórias. Cada compra remove permanentemente uma
  lembrança do protagonista. Afetando diálogos e finais."
- **Economia regional (Vol. XXI, Cap. 28):** Jardim das Cinzas — ervas rituais;
  Biblioteca — manuscritos; Arsenal — ligas metálicas. "Isso incentiva revisitas
  e faz cada lugar ter uma identidade econômica."
- **Escassez (Vol. XXI, Cap. 22):** "Itens extremamente poderosos. Nunca vendidos.
  São encontrados. Conquistados. Ou herdados."
- **Afinidade Invisível (Vol. VII, Cap. 21):** o jogo registra silenciosamente como
  o protagonista age — quantos NPCs ajudou; quantos ignorou; quais Ecos absorveu;
  quais altares purificou; quantos chefes opcionais derrotou; decisões em diálogos.
  "Nenhuma barra de reputação é exibida." Esses dados alteram: diálogos, missões,
  encontros, finais, comportamento de alguns chefes.
- **New Game+ (Vol. XXI, Cap. 25):** novos diálogos, novos chefes, novas rotas,
  novos Ecos, novos finais — "Não apenas inimigos com mais vida."
- **Recursos (Vol. XXI, Cap. 18):** poucos tipos — "Fragmentos, Essências,
  Relíquias, Artefatos. Nada de cinquenta minérios diferentes." (Uma "Essência de
  Juramento" é descrita como "Fragmento cristalizado de uma promessa que
  atravessou séculos" — Vol. XXI, Apêndice C.)
- **O Ferreiro (Vol. VII, Cap. 10):** "Não melhora armas. Reforja Ecos. Sua
  oficina é construída com fragmentos divinos. Ele acredita que metal também
  possui memória." Custo, material e efeito do reforjo **não são definidos**.

### 6.4 Saves e checkpoints (altares)

- **Altares (Vol. II, Cap. 21):** "Os altares não são apenas pontos de salvamento.
  Eles representam Ecos estabilizados. Ao descansar: salva progresso; recupera
  vida; reaparecem inimigos comuns; o protagonista realiza uma breve animação
  ritual; o ambiente responde (luz, partículas, som)."
- **Sistema de Save (Vol. X, Cap. 23):** Auto Save, Checkpoint e Manual — "todos
  coexistem. Nunca salvar Nodes. Salvar Estado."
- **Save (Vol. IV, Cap. 15; Vol. XXIV, Cap. 20):** "O Save nunca salva Nodes. Ele
  salva dados." Player: HP, Ecos, Skills, Flags. Bosses. NPC. Mapa. Itens.
  Eventos. Portas. Checkpoints. Tudo serializado. (Vol. XXIV: salvar "ID, posição,
  estado, inventário, NPCs, Eventos, Ecos".)
- **Flags (Vol. IV, Cap. 16):** "Toda decisão gera Flags." Exemplos dados no texto:
  `Killed_Last_Herald`, `Library_Open`, `Echo_Order_Level2`, `NPC_Scribe_Dead`,
  `Ending_Path_Order`. "Nunca depender apenas de variáveis temporárias."
- **Checkpoints como santuários (Vol. XVI, Cap. 15):** "Devem parecer santuários.
  Não postes de save. Cada checkpoint representa um pequeno descanso espiritual.
  O jogador deve sentir alívio ao encontrá-lo."
- **Cena de descanso (Vol. XIX, Cap. 20):** "Ao descansar. Não abrir apenas um
  menu. O protagonista ajoelha. O Eco estabiliza. A câmera aproxima. A música
  muda. Só então aparecem as opções." **As opções em si não são listadas.**
- **Morte (Vol. II, Cap. 22):** "A morte nunca deve parecer uma tela de 'Game
  Over' genérica." Sequência: o protagonista cai de joelhos; as rachaduras dos
  Ecos brilham intensamente; os fragmentos divinos escapam do corpo; a tela perde
  saturação; surge a mensagem **"O Eco se dispersa..."**; fade para o último altar.
  "Sem menus invasivos ou punições exageradas." (Vol. XIX, Cap. 25: "Nunca apenas
  VOCÊ MORREU. O Eco abandona temporariamente o corpo. O cenário continua. Os
  inimigos continuam. O mundo não para.")
- **Atenção — divergência terminológica:** a palavra "altar" **não aparece** nos
  Volumes XV–XX nem XXI–XXVII. Nesses volumes, o termo relacionado é "santuário"
  (Vol. XXI, Cap. 3: Fragmentos usados para "fortalecer santuários") — **sem
  explicar o que santuários fazem**. "Checkpoint" aparece como tag técnica
  (Vol. XXIV, Cap. 22) e tem identidade sonora própria (Vol. XX, Cap. 29).
  Não há, em nenhum volume: frequência de autosave, custo, animação completa ou
  localização de checkpoints/santuários. **A definir com o Murilo** (o jogo atual
  já usa altares como checkpoints — manter ou alinhar com "santuário"?).

### 6.5 Colecionáveis

- **Relíquias, pergaminhos, esculturas, máscaras, ferramentas (Vol. III, Cap. 18
  — "Objetos de Lore"):** "Cada objeto possui descrição. Mas nunca explica tudo.
  Sempre deixa espaço para interpretação."
- **O Livro das Memórias (Vol. VII, Cap. 24):** "Um sistema opcional registra tudo
  que o jogador descobre. Não é uma enciclopédia completa. Cada entrada cresce
  conforme: novos diálogos; novos objetos; novos chefes; novas áreas. O
  conhecimento é conquistado."
- **Coleções (Vol. XXI, Cap. 23):** "Não apenas para completar. Cada coleção
  revela: Lore, Arte, Nova música, Nova conversa, Novo final."
- **Documentos encontráveis (Vol. XVIII, Cap. 15; Apêndice A):** nunca escritos
  como livros modernos — preferir orações, cartas, relatórios, profecias,
  confissões, diários. Cada texto possui um autor, e esse autor possui opinião.
  Estrutura obrigatória: Gancho (uma frase que desperta curiosidade) → Revelação
  parcial (um fato novo) → Contradição (algo que coloca em dúvida o que já era
  conhecido) → Fecho memorável (uma linha que ecoa na mente). Exemplo:
  *"Escrevo estas palavras para quem vier depois de mim. Dizem que Zeus morreu
  naquele dia. Eu estava lá. Posso jurar que ouvi sua voz três noites depois."*
- **Itens narrativos (Vol. VII, Cap. 3):** relíquias, máscaras, armas, livros,
  objetos comuns. Objetos narrativos (Vol. XVII, Cap. 10): "Uma flor → Uma espada
  quebrada → Um diário → Uma máscara → Um brinquedo. Cada objeto pertence a alguém."
- **Inventário não tradicional (Vol. X, Cap. 24; Vol. XIX, Cap. 10):** poucos itens,
  muito significado. Categorias: Relíquias, Fragmentos, Objetos Narrativos,
  Materiais, Cosméticos. "O inventário parece uma mesa de estudo. Cada um possui:
  Ilustração → Descrição → Origem → Quem utilizava → Relação com um Eco."
  (Vol. XIX, Cap. 11: "Jamais apenas: Espada. +12 Ataque. Preferir: 'Empunhada
  pelo último soldado que recusou abandonar seu juramento.' Depois. Os números.")
- **Nenhum colecionável é nomeado, quantificado ou listado** em nenhum volume;
  não há recompensa mecânica por coleção completa. A definir com o Murilo.

### 6.6 Narrativa, NPCs, quests e diálogo

**Narrativa ambiental:**
- "Nunca depender apenas de diálogos. O cenário conta história. Uma espada
  cravada. Uma estátua quebrada. Pegadas. Sangue seco. Altares. Esculturas. Tudo
  comunica informação." (Vol. III, Cap. 17)
- "Mais de metade da história deve ser contada pelo cenário." (Vol. XVIII, Cap. 8)
- "A história nunca será entregue. Ela será descoberta. O jogador monta o
  quebra-cabeça. Nunca mostramos todas as peças." (Vol. XVIII, Cap. 1)
- **Regra dos 30% (Vol. XVIII, Cap. 3):** "Toda informação importante deve ser
  apresentada apenas parcialmente." Exemplo: um mural mostra Zeus derrotando uma
  criatura; outro mostra a criatura vencendo Zeus. "Quem está certo? Nunca
  respondemos diretamente."
- "Nem toda inscrição é verdadeira. Nem toda lenda aconteceu. Nem toda memória é
  confiável. A própria História foi corrompida pelos Ecos." (Vol. XVIII, Cap. 4)
- "O jogador nunca deve compreender totalmente o mundo. Boas perguntas valem mais
  que respostas completas. Alguns eventos permanecerão sem explicação."
  (Vol. III, Cap. 19)
- "Grande parte da história oficial está errada. Os livros foram alterados.
  Sacerdotes esconderam fatos. Reis apagaram derrotas. Até mesmo alguns deuses
  reescreveram acontecimentos para fortalecer seus próprios Ecos. O jogador nunca
  encontra uma fonte absolutamente confiável." (Vol. XI, Cap. 24)
- **A Grande Revelação (Vol. XI, Apêndice C):** o jogador acredita estar
  reconstruindo o mundo, "mas talvez o mundo nunca tenha sido destruído. Talvez
  ele apenas esteja sendo lembrado. Os Ecos não restaurariam o passado. Eles
  reconstruiriam a realidade com base naquilo que ainda é lembrado dela. Isso
  significa que memória imperfeita gera mundos imperfeitos."
- Eras (Vol. XVIII, Cap. 9), nesta ordem: **A Queda → O Silêncio → A Fragmentação
  → O Primeiro Eco → A Nova Peregrinação.** "Não existem datas. Existem eras."
- A pergunta central nunca é confirmada (Vol. XVIII, Cap. 17): "Quem realmente
  destruiu os deuses? Foram os homens? Os próprios deuses? Os Ecos?"
- "Os deuses podem estar mortos. Mas suas ideias continuam influenciando o mundo.
  Ares morreu. A guerra continua. Atena morreu. O conhecimento continua. Poseidon
  morreu. O mar continua. As divindades eram manifestações. Não proprietárias."
  (Vol. XVIII, Cap. 18)
- Símbolos recorrentes (Vol. XVIII, Cap. 13): corvos, fios dourados, máscaras,
  olhos fechados, árvores secas, rachaduras — sempre retornando, sempre com novos
  significados. As máscaras (Cap. 14): "Ninguém usa máscara por estética. Cada
  máscara representa quem a pessoa deseja ser. Não quem ela é."
- O medo nasce da dúvida, não de monstros (Vol. XVIII, Cap. 23): uma cidade
  inteira vazia, nenhum corpo, nenhuma luta, apenas portas abertas.
- **O Verdadeiro Tema (Vol. XVIII, Cap. 25):** "Echoes of Divinity não fala sobre
  deuses. Fala sobre herança. O que acontece quando recebemos um mundo quebrado?
  Repetimos os erros? Ou criamos algo novo?"
- **O Final (Vol. XVIII, Cap. 24):** "Não explicar tudo. Responder apenas as
  perguntas necessárias. Deixar espaço para interpretação." Última frase possível
  (Vol. XVIII, Cap. 29): *"Os deuses não desapareceram. Apenas mudaram de nome."*

**Finais (Vol. VII, Cap. 22):** "Não existem finais 'bons' e 'ruins'. Existem
consequências." Cinco caminhos **exemplificados** (sem condições de desbloqueio):
- **O Guardião:** preserva os Ecos e reconstrói uma nova ordem.
- **O Libertador:** dissolve os Ecos e permite que o mundo siga sem deuses.
- **O Arquivista:** reúne todos os Ecos, mas escolhe nunca utilizá-los.
- **O Herdeiro:** torna-se a primeira divindade da nova era.
- **O Eco Vazio:** rejeita todos os grandes Ecos e permanece apenas como um
  viajante, testemunhando o renascimento do mundo sem ocupar um trono.
- Como a afinidade invisível determina cada final **não é especificado**. A definir
  com o Murilo (inclusive quantos finais entram na v1.0).

**NPCs (nenhum NPC tem nome próprio na Bíblia):**
- Regra (Vol. III, Cap. 12): "Nenhum NPC existe apenas para vender itens. Cada um
  possui: Objetivo. Medo. Passado. Eco. Transformação. Final próprio. O jogador
  pode alterar seus destinos." (Vol. XVII, Cap. 19: mesmo NPCs menores precisam de
  Objetivo → Medo → Desejo → Passado → Conflito. "Cinco linhas bastam.")
- **NPCs principais (Vol. VII, Caps. 7–11):**
  - **O Peregrino** (primeiro NPC): não ensina controles; faz perguntas — "Você
    também escuta as pedras?", "Já sonhou com um deus morto?", "Seu corpo
    parece... vazio."
  - **O Escriba:** registra acontecimentos, mas cada vez que o jogador volta, os
    livros mudaram — "porque a própria realidade mudou. Ou porque o Escriba
    enlouqueceu. Nunca confirmar."
  - **A Curandeira:** ela cura, mas paga um preço — sempre que ajuda o
    protagonista, parte dela petrifica. O jogador decide usar seus serviços ou
    preservá-la. (Valores e limites não quantificados.)
  - **O Ferreiro:** reforja Ecos (ver §6.3).
  - **O Colecionador:** coleciona partes dos deuses — olhos, máscaras, armaduras,
    asa, coroas. "O jogador nunca sabe se ele é vilão ou apenas historiador."
- **Arquétipos (Vol. XVII, Apêndice A):** O Peregrino (busca algo que talvez nem
  exista); A Guardiã (protege um segredo maior que ela); O Cronista (registra a
  história, mas pode alterá-la); O Ferreiro (reconstrói armas e pessoas);
  A Herege (questiona os Ecos); O Último Fiel (continua servindo um deus morto);
  A Criança (representa o futuro do mundo); O Arauto Caído (antigo inimigo que
  sobreviveu).
- Estados dos NPCs (Vol. XVII, Cap. 3): Desconhecido → Encontrado → Confiança →
  Conflito → Mudança → Conclusão. Cada estado altera diálogo, posição, animações,
  itens, expressões e reação ao jogador. Relações invisíveis (Vol. XVII,
  Apêndice B): Confiança, Respeito, Medo, Admiração, Ressentimento, Esperança,
  Corrupção pelo Eco — sem números, faixas ou fórmulas.
- NPCs mudam visualmente com o tempo (Vol. XVII, Cap. 11); podem mentir, esquecer,
  inventar, manipular (Cap. 17); alguns param de responder — "Não por bug. Porque
  perderam a esperança." (Cap. 14); NPCs podem morrer — "não como punição, mas
  como conclusão" (Vol. VII, Cap. 19); retornam à Vila após certas missões
  (Vol. VI, Cap. 6); aparecem em quase todas as regiões, sempre mudando
  (Vol. XVII, Cap. 25). "O Primeiro Grande NPC" (Vol. XVII, Cap. 26): um
  personagem marcante acompanha boa parte da jornada — não como guia, mas como
  espelho; muda conforme o protagonista muda. Não é nomeado nem descrito.
- O protagonista "nunca recebe um nome oficial. Todos os NPCs o chamam de formas
  diferentes: Peregrino, Vazio, Herdeiro, Eco Perdido, Andarilho" (Vol. XI,
  Cap. 18). **"O Vaso" não aparece na Bíblia (verificado: 0 ocorrências)** — é
  nome criado por Murilo fora da Bíblia. A definir com o Murilo se o nome
  permanece como identidade do jogo.
- **O Tempo (Vol. VII, Cap. 15):** "Não existe relógio. Mas existe progresso.
  Chefes mortos. Ecos absorvidos. Áreas abertas. Tudo altera NPCs."

**Quests — "missões invisíveis" (Vol. VII, Caps. 12–14; Vol. XVII):**
- "Não existe lista de quests. Jamais." O jogador descobre conversando, explorando,
  observando. "A maioria das quests nunca deve aparecer como: Nova missão! Nem
  possuir: ✓ Mate 5 inimigos. O jogador apenas percebe que algo aconteceu."
  (Vol. XVII, Cap. 2)
- "Toda missão altera alguma coisa. Nunca entregar: 100 moedas. Sempre: novo
  diálogo, novo NPC, novo Eco, novo final, nova região, nova música."
- "Missões podem falhar sem aviso. Se um NPC espera e o jogador demora, ele segue
  sua vida. Pode morrer. Pode desaparecer. Pode enlouquecer. O mundo não gira ao
  redor do protagonista."
- "Salvar um. Pode condenar outro. Ajudar um culto. Fecha acesso a uma ordem
  rival. Nenhuma escolha é isolada." (Vol. XVII, Cap. 12)
- "Se eu remover a recompensa. O jogador ainda faria? Se sim. Ela funciona."
  (Vol. XVII, Cap. 29) — "O jogador nunca deve sentir que completou uma missão.
  Deve sentir que conheceu alguém." (Vol. XVII, Cap. 30)
- Cadeias longas: "Uma quest pode durar o jogo inteiro. O jogador encontra um
  personagem no início. Depois de vinte horas. Finalmente entende quem ele
  realmente era." (Vol. XVII, Cap. 16). Eventos perdíveis existem e incentivam
  novas partidas (Vol. XVII, Cap. 21). Exemplos de cadeia (Vol. XVII, Cap. 7):
  encontrar um escultor → receber uma estátua → levar ao templo → despertar um
  Eco → liberar novo NPC → abrir região secreta.
- **Nenhuma quest concreta é nomeada** em nenhum volume. A definir com o Murilo.

**Diálogo (Vol. VII, Caps. 16–18; Vol. XVIII, Caps. 5–6, 20–22; Vol. XIX, Cap. 23):**
- Diálogos curtos; "nunca explicar demais". Bom exemplo: "Ele ainda canta." Ruim:
  "O deus morreu há 800 anos..." Uma conversa longa: no máximo vinte linhas.
  "O silêncio entre frases também comunica."
- O jogador raramente responde; quando responde, a decisão importa. Exemplo:
  "Você deseja lembrar... ou esquecer?"
- Linguagem por facção (Vol. XVIII, Cap. 5): Guardiões — frases curtas, objetivas,
  pouca emoção; Peregrinos — questionamentos, dúvidas, esperança; Cultistas —
  metáforas, paradoxos, símbolos; Ecos — "Jamais falam diretamente. Eles sugerem."
- Escrita: "Toda fala deve parecer antiga. Mas compreensível." Evitar "Olá
  aventureiro!"; preferir "O templo não recebia passos vivos há muito tempo." ou
  "Há ecos demais em seus ombros." Frase recorrente: *"Toda ruína já foi esperança."*
- Escolhas na UI (Vol. XIX, Cap. 23): "Jamais utilizar SIM / NÃO. Preferir frases
  completas. Aceitar o juramento. / Permanecer em silêncio."
- **Diário do jogador (Vol. XVII, Cap. 20):** "Não registra objetivos. Registra
  encontros." Exemplo: *"Hoje encontrei um homem que falava com estátuas. Ele
  pediu silêncio. Não entendi o motivo."*

### 6.7 UI / UX (Vol. XIX)

- "A melhor interface é aquela que desaparece." HUD mínimo (Vol. XIX, Cap. 3):
  elementos permanentes — Vida, Energia, Eco equipado, quantidade de Fragmentos.
  "O jogador olha para o mundo. Não para o HUD." (Vol. VIII, Cap. 20)
- **Vida:** pode ser representada por um **Círculo de Eco** — conforme o personagem
  sofre dano, o círculo racha; quando quase morre, as rachaduras brilham
  (Vol. XIX, Cap. 4). Feedback de cura (Cap. 14): "A luz percorre lentamente as
  rachaduras do personagem. Elas voltam a se fechar. A sensação é de reconstrução."
- **Energia (Vol. XIX, Cap. 5):** "A energia não deve parecer mana. Representa
  estabilidade espiritual. Quanto menor. Mais instável o protagonista parece."
  (Distinta de "estamina", que o jogo não usa — ver §6.1.)
- Menus parecem páginas de um códice antigo — não listas modernas; cada categoria
  possui ilustrações, runas, marcas, texturas (Vol. XIX, Cap. 9). O cursor
  representa um fragmento luminoso; ao passar sobre opções, elas "parecem
  despertar" (Cap. 8). Tipografia: duas famílias — títulos elegantes, inspirados
  em inscrições gregas; corpo extremamente legível; "Nunca sacrificar leitura"
  (Cap. 16). Ícones desenhados no mesmo idioma visual: pedra, metal, runas,
  esculpidos — "Jamais ícones genéricos" (Vol. VIII, Cap. 21).
- Toda interface muda discretamente conforme o Eco dominante (Vol. XIX, Cap. 17;
  Apêndice C): novas molduras, símbolos com mais detalhes, mapa mais elaborado,
  inventário com novas categorias, até a tipografia pode receber adornos.
  "Absorver um Eco altera: HUD → Menus → Ícones → Paleta → Pequenas animações.
  O próprio jogo evolui junto." (Vol. XIX, Cap. 15)
- Notificação de Eco (Vol. XIX, Cap. 7): em vez de caixa "Novo Eco Obtido" — "O
  Eco gira lentamente. Seu símbolo aparece. Uma única frase. A música muda. Pronto."
- Feedback de dano (Vol. XIX, Cap. 13): hit stop → shake → som metálico →
  partículas → reação corporal. "Cada golpe precisa ter peso."
- Pause (Vol. XIX, Cap. 24): "O mundo desacelera. As partículas continuam
  flutuando. A música ecoa distante." Carregamento (Cap. 26): arte conceitual,
  trechos de manuscritos, desenhos antigos, frases enigmáticas.
- Conquistas (Vol. XIX, Cap. 27): cada uma possui Nome → Símbolo → Texto →
  Pequena lore. Exemplo: **A Última Centelha** — *"Mesmo os deuses precisaram de
  um primeiro passo."* (A Bíblia é a referência para "nomes de conquistas da
  Steam" — Vol. XVIII, Apêndice C.)
- Abertura de menus: ~250 ms (Vol. XIX, Apêndice B).
- Input (Vol. X, Cap. 2): todos os inputs passam por um Input Manager; permite
  futuramente gamepad, Steam Deck, remapeamento e macros de acessibilidade.

### 6.8 Áudio (Vol. XX; Vol. VIII, Caps. 22–24)

- "A trilha nunca lidera. Ela acompanha." Inspirações: corais, cordas, órgão,
  instrumentos antigos, percussão ritualística, silêncio. **"Muito silêncio."**
  (Vol. VIII, Cap. 23)
- Quatro camadas de áudio por região (Vol. XX, Apêndice B): Ambiência Base (vento,
  água, arquitetura); Elementos Dinâmicos (inimigos, mecanismos, fauna); Música
  Adaptativa (exploração, tensão, combate); Eventos Narrativos (Ecos, chefes,
  descobertas). "Isso permite que uma mesma área pareça completamente diferente
  após um evento importante, sem precisar trocar todos os arquivos de áudio."
- Música dinâmica (Vol. XX, Cap. 5): Exploração → Combate → Elite → Boss →
  Vitória, "Tudo utilizando a mesma composição."
- Leitmotiv: cada Eco possui um tema, cada grande NPC um motivo musical, cada
  chefe uma assinatura sonora (Vol. VIII, Cap. 24).
- Vitória (Vol. XX, Cap. 25): "Após derrotar um chefe. Silêncio. Depois. Poucas
  notas. Lentas. Quase um lamento. Vitória também possui melancolia."
- Descobertas (Vol. XX, Cap. 24): "Ao encontrar um segredo. A música não aumenta.
  Ela diminui. Um pequeno motivo aparece. Quase um sussurro."
- Efeitos sonoros (Vol. VIII, Cap. 22): "Todo som deve parecer físico." Espada,
  metal, pedra, madeira, carne, cristal — cada material soa diferente.
- Passos por superfície (Vol. XX, Cap. 7): pedra, areia, madeira, mármore, lama,
  cinzas, folhas — "Cada superfície possui identidade."
- Verticalidade sonora (Vol. XX, Cap. 18): subir — mais vento, menos reverberação,
  mais pássaros, mais céu; descer — mais ecos, mais pedra, mais água.
- Ambiência por região (Vol. XX, Cap. 6): Biblioteca — páginas, madeira, eco
  distante; Cripta — goteiras, pedras, insetos, respiração; Templo — vento, sinos,
  colunas vibrando. "Cada região possui identidade própria. Mas compartilha
  pequenas células melódicas. O jogador sente unidade." (Vol. XX, Cap. 22)
- "O mundo respira" (Vol. XX, Cap. 19): "Mesmo sem inimigos. O mundo produz sons.
  Madeira estala. Estátuas rangem. Correntes balançam. Velas queimam. Água escorre.
  O cenário nunca parece morto."
- Vozes (Vol. XX, Cap. 20): "Poucas. Muito poucas. Quando alguém fala. O jogador
  presta atenção. Evitar diálogos constantes." Linguagem dos Ecos (Vol. XX,
  Cap. 21): "Os Ecos nunca usam linguagem comum. Suas vozes parecem compostas por
  coros, sussurros, notas, respirações, fragmentos de palavras. Como se ideias
  estivessem tentando aprender a falar."
- Nenhum nome de faixa, duração, compositor ou arquivo é dado. A definir com o
  Murilo (o jogo atual usa música? — verificar no projeto).

### 6.9 Arquitetura técnica (Vol. IV; Vol. XXIV)

- Filosofia (Vol. IV, Cap. 1): "O projeto deve ser desenvolvido como se uma equipe
  de vinte pessoas fosse trabalhar nele. Mesmo que apenas uma IA e um humano
  escrevam o código." Modular, escalável, reutilizável, desacoplado, legível,
  fácil de expandir. Regra Suprema (Vol. IV, Apêndice): "Não estamos programando
  um jogo. Estamos construindo um mundo capaz de receber conteúdo por muitos anos."
- Estrutura (Vol. IV, Cap. 2; Vol. XXIV, Cap. 2): `EchoesOfDivinity/` com
  `assets/` (audio, fonts, materials, shaders, animations, sprites, vfx,
  environment, characters, ui), `scenes/` (player, enemies, bosses, levels, menus,
  systems, prefabs), `scripts/` (core, components, player, enemy, boss, ui, audio,
  save, events, combat, movement, echoes, world), `resources/` (configs,
  enemy_data, boss_data, echo_data, items, localization), `docs/`, `tests/`.
  "Nenhum script perdido. Nenhuma pasta chamada 'New Folder'. Jamais."
- Scripts (Vol. IV, Cap. 3): um script, uma responsabilidade — nunca `Player.gd`
  com 2500 linhas. Correto: PlayerController, PlayerAnimation, PlayerMovement,
  PlayerCombat, PlayerHealth, PlayerEchoes, PlayerInventory, PlayerInteraction.
- Componentes (Vol. IV, Cap. 4): HealthComponent, HitboxComponent,
  AnimationComponent, AudioComponent, VFXComponent, DamageComponent, AIComponent —
  usados por inimigos, bosses e NPCs.
- State Machines (Vol. IV, Cap. 5): "Nenhum personagem funciona por ifs gigantes.
  Todos usam State Machine. Player. Boss. NPC. Inimigos." Cada estado, uma classe.
- Eventos (Vol. IV, Cap. 6): nunca `player.health -= 10` direto — usar eventos:
  PlayerHit, EnemyKilled, EchoAbsorbed, CheckpointActivated, BossStarted,
  BossDefeated, ItemCollected, DialogueStarted.
- Dados via Resources (Vol. IV, Cap. 7): nenhum boss com números fixos — tudo vem
  de Resources (`BossData`, `EchoData`, `AttackData`). "O código nunca sabe qual
  boss existe. Ele apenas lê BossData." (Ver §4.1 e §3.)
- Player como container (Vol. IV, Cap. 8): coordena Movement, Combat, Animation,
  Audio, VFX, Echo, Health, Interaction.
- Save/Flags: ver §6.4. UI (Vol. IV, Cap. 17): "Nunca colocar lógica dentro do HUD.
  HUD apenas mostra. Toda lógica fica em Managers." Áudio (Vol. IV, Cap. 18):
  AudioManager controla música, SFX, ambiente, boss, cutscene, Eco. Câmera: ver
  §6.1.
- Partículas (Vol. IV, Caps. 13–14): "Nada cria partículas diretamente. Sempre:
  VFXManager → Spawn → Pool → Destroy. Nunca instantiate() o tempo todo."
  Pooling obrigatório para partículas, projéteis, sangue, faíscas, moedas,
  fragmentos, dano flutuante.
- Shaders (Vol. IV, Cap. 21): separados e pequenos — EchoGlow, StoneCracks,
  DivineLight, Heat, Fog, Water, Ghost, Corruption, Blood. "Nunca shaders gigantes."
- Convenções (Vol. IV, Cap. 22): classes `PlayerController`, `EchoManager`,
  `BossController`; métodos `take_damage()`, `apply_echo()`, `start_phase()`,
  `play_cutscene()`; variáveis `current_hp`, `max_hp`, `echo_level`,
  `current_state`. "Nunca misturar idiomas ou abreviações confusas."
- Performance (Vol. IV, Cap. 23; Vol. XXIV, Cap. 29; Vol. XXV, Cap. 23): 60 FPS
  estáveis em hardware intermediário — "60 FPS constantes. Mesmo com dezenas de
  inimigos." Carregamentos rápidos entre áreas; uso moderado de memória; IA
  limitada por distância quando possível; Steam Deck como objetivo futuro.
- Versionamento (Vol. XXIV, Cap. 36): Git obrigatório; branches
  main/develop/feature/player/feature/minotaur/feature/audio/hotfix.
- Pipeline de arte com IA (Vol. IV, Cap. 24; Vol. VIII, Caps. 25–26; Vol. IX,
  Cap. 12): Conceito escrito → Moodboard → Prompt para IA → Retro Diffusion
  (sprites base, animações, concepts, props, retratos, variações de chefes) →
  Seleção → PixelLab (refino, pixel art, consistência, tiles e efeitos) →
  Integração na Godot → Teste em jogo → Revisão de legibilidade → Polimento
  manual → Versão final. "Nenhum asset entra diretamente da IA para o jogo sem
  revisão." / "A IA nunca substitui direção artística. Ela acelera produção."
  itch.io como biblioteca de referência (estudar timing e composição; acelerar
  protótipos). Todo prompt de IA deve responder: identidade (que Eco domina? que
  emoção transmite?), visual (silhueta? materiais? sinais de decadência?) e
  técnica (tamanho, direção da luz, paleta, quadros, perspectiva).
- Diretrizes para implementação (Vol. IV, Cap. 25): ler os volumes relacionados;
  verificar componente reutilizável existente; implementar de forma modular;
  documentar; criar pontos de extensão; auto-revisão; atualizar a documentação.
  "Nenhuma implementação é considerada concluída apenas porque funciona."
- **Atenção — divergência com o jogo atual:** a estrutura de pastas e a
  arquitetura de componentes da Bíblia (PlayerController separado, BossData,
  EchoData, Eventos) **não correspondem** à estrutura atual do projeto
  (verificar no repositório antes da reescrita — a reescrita autorizada pelo
  Murilo é justamente para alinhar o código a esta arquitetura).

---

## 7. Requisitos de atmosfera/arte por área

### 7.1 Regras gerais (valem para todas as áreas)

- **Paleta geral (Vol. I, §7):** cinzas, bronze, branco mármore, dourado antigo,
  roxo dos Ecos, vermelho profundo, azul frio. "Evitar: cores extremamente
  saturadas. Nada deve parecer cartunesco." (Vol. VIII, Cap. 4: cinza, bronze,
  marfim, pedra, ouro antigo, verde musgo, azul profundo, vermelho escuro.
  "O mundo possui poucas cores vivas." "Os Ecos quebram essa regra.")
- **Filosofia visual (Vol. VIII, Caps. 1–2):** "Echoes of Divinity não deve parecer
  bonito. Deve parecer antigo." Transmitir: monumentalidade, decadência,
  divindade, silêncio, melancolia, esperança distante. Cinco princípios:
  Monumentalidade (tudo maior que o jogador — portas, estátuas, pilares, chefes,
  árvores); Decadência (nada intacto; o mundo continua funcionando, mas está
  cansado); Ecos (nunca invisíveis — deixam marcas no metal, na pedra, na pele,
  na água, na luz); Contraste (toda tela precisa de um ponto focal; jamais
  cenários onde tudo compete pela atenção); Mistério (o jogador deve perguntar
  "O que aconteceu aqui?" antes de "Onde fica o próximo checkpoint?").
  Pergunta-guia de toda arte: "Isso parece pertencer a um mundo onde os deuses
  desapareceram há séculos? Se não, ela não entra no jogo."
- **Pixel art (Vol. VIII, Cap. 3):** "O pixel art nunca deve parecer 'fofo'. Nem
  caricatural." Inspirações: Blasphemous, The Last Faith, Children of Morta,
  Death's Gambit — "mas desenvolver identidade própria." Regras: poucos pixels,
  muito detalhe, silhueta forte, contraste elevado, pouco ruído.
- **Atmosfera obrigatória por área (Vol. I, §17):** "Toda área precisa conter:
  Partículas. Som ambiente. Parallax. Elementos vivos. Movimento. Profundidade.
  Luz. Sombra. **Mesmo quando o jogador está parado.**"
  - **Atenção:** a palavra "parallax" aparece **apenas** no Vol. I, §17 — não
    ocorre nos Volumes V–XX. Não há número de camadas, velocidades ou valores
    em nenhum volume. A definir com o Murilo (o trabalho atual usa 2 camadas
    por sala: distante 0.25, média 0.55 — decisão de implementação, não da Bíblia).
- **Luz com significado (Vol. IV, Cap. 20; Vol. VIII, Cap. 6; Vol. XVI, Cap. 9):**
  "Nunca usar luz apenas porque é bonita. Toda luz comunica algo."
  - Eco próximo → luz pulsa. Boss → luz reduz / contraste extremo.
    Checkpoint → luz dourada / luz quente. Eco proibido → luz violeta.
    Segredo → luz indireta.
  - Luz quente → segurança. Luz fria → mistério. Escuridão → perigo.
  - "Luz antes de cor. Legibilidade antes de espetáculo." (Vol. XXVI, Cap. 7)
- **Composição (Vol. VIII, Cap. 7):** toda tela deve possuir
  **Foreground → Gameplay → Background → Skybox**. "Nunca cenário plano. Mesmo
  uma sala pequena deve parecer profunda."
- **Silhueta (Vol. I, §10; Vol. VIII, Cap. 10):** "O jogador deve reconhecer
  imediatamente. Mesmo totalmente preto. Silhueta antes de detalhes." Vale para
  player, bosses, NPCs, inimigos e objetos. Teste: pintar completamente de preto
  — ainda é reconhecível? Se não, redesenhar.
- **Vegetação (Vol. VIII, Cap. 9):** "As plantas são personagens. Raízes atravessam
  paredes. Flores brilham. Musgo cobre armaduras. Árvores crescem dentro de
  igrejas. Nada ornamental. Tudo conta história."
- **Partículas (Vol. VIII, Cap. 19):** "Partículas nunca existem para decorar. Cada
  partícula possui função." Comunicam: dano, cura, Eco, veneno, sangue, vento,
  água, corrupção, calor, frio, divindade.
- **Animação (Vol. VIII, Caps. 13–15, 17–18):** comunicar, transmitir peso, dar
  personalidade — "Nunca apenas mover sprites." As 12 regras: antecipação, follow
  through, overlapping action, arcos naturais, compressão e expansão, exagero
  controlado, timing consistente, silhueta legível, linha de ação clara, impacto,
  recuperação, idle vivo. Idle "jamais imóvel" — respira, tecido movimenta,
  espada pesa, olhos piscam, partículas flutuam. Dash "precisa parecer
  impossível" — afterimage, rastro, distorção, partículas, som, poeira, leve
  compressão da câmera. Cada inimigo morre diferente (ver §5.1).
- **Silêncio como atmosfera (Vol. XIII, Cap. 6; Vol. XXVII, Cap. 6):** após uma
  batalha intensa, criar espaços vazios — "sem música, sem inimigos, apenas
  vento". "Quando um ambiente funciona. Ele continua interessante. Mesmo sem
  música. Mesmo sem inimigos. Mesmo sem diálogo."
- **Teste da Steam (Vol. VIII, Apêndice B):** "Antes de publicar qualquer
  screenshot ou trailer, faça esta pergunta: Se eu escondesse o título do jogo,
  alguém reconheceria esta imagem como Echoes of Divinity? Se a resposta for
  'talvez', ainda falta identidade. Se a resposta for 'sim', o projeto começou a
  construir uma linguagem visual própria."
- **Checklist de aprovação de assets (Vol. VIII, Apêndice A):** Visual (silhueta
  única? combina com a paleta? contraste suficiente?); Gameplay (a animação
  comunica a função? o jogador identifica ataques e estados? o asset prejudica
  a leitura da tela?); Performance (quantos frames? pode ser reutilizado? existe
  versão otimizada?); Identidade ("Poderia pertencer a outro jogo? Se sim, ele
  precisa de redesign.")

### 7.2 Por área — o que a Bíblia realmente define

**Não existe, em nenhum volume, uma tabela de atmosfera por área com paleta
(hex), esquema de luz, lista de partículas ou parallax.** A Ficha de Região
(Vol. XII, Cap. 10) prevê os campos Paleta, Shaders, Clima, Música, Tema,
Arquitetura, História, Chefes, Mini-chefes, NPCs, Segredos, Colecionáveis,
Relíquias, Inimigos e Eventos — **mas nenhuma ficha de região é preenchida**.
O que existe são as descrições temáticas abaixo (tudo o que a Bíblia dá por área):

| Área | Paleta / visual | Luz / som / atmosfera | Fonte |
|---|---|---|---|
| Catedral da Ordem | Mármore branco, correntes douradas, relógios quebrados | Órgão, coral distante; tema: Controle | Vol. VI, Cap. 7 |
| Biblioteca Afogada | Água, livros, escadas, pontes | Gotas, papel, sussurros; páginas, madeira, eco distante; água altera movimentação | Vol. VI, Cap. 8; Vol. XX, Cap. 6 |
| Jardim das Raízes Eternas | Natureza venceu; templos sob árvores; gigantes viraram florestas | — | Vol. VI, Cap. 9 |
| Minas dos Ecos | Tudo brilha: cristais, raízes, pedra, metal | — | Vol. VI, Cap. 10 |
| O Abismo | Escuridão; estruturas suspensas, correntes, pontes, estátuas | Câmera reforça altura; medo de cair | Vol. VI, Cap. 11 |
| Mausoléu das Vozes | Região mais silenciosa | Cada passo produz ecos | Vol. VI, Cap. 12 |
| Trono Partido | Arquitetura monumental; salas como tribunais abandonados | Silêncio absoluto; sem música; sem inimigos comuns | Vol. VI, Cap. 13 |
| Vila dos Peregrinos | Refúgio; poucos humanos, silenciosos, cansados | — | Vol. VI, Cap. 6 |
| Cripta | — | Goteiras, pedras, insetos, respiração | Vol. XX, Cap. 6 |
| Templo | — | Vento, sinos, colunas vibrando | Vol. XX, Cap. 6 |

- **Identidade por bioma (Vol. XVI, Cap. 20):** "Cada bioma possui uma identidade.
  Não apenas visual. Também: Música → Arquitetura → Inimigos → Cheiro imaginado
  → Clima → Paleta → Eco dominante. O jogador lembra. 'Foi naquela floresta
  azul.' Não. 'Foi na fase quatro.'" **Nenhum bioma é detalhado com sua paleta.**
- **Checklist de região (Vol. XVI, Apêndice A):** existe um landmark claro? há ao
  menos um atalho memorável? a arquitetura faz sentido? o Eco dominante influencia
  o ambiente? existem áreas de contemplação? os segredos possuem pistas? o ritmo
  alterna exploração, combate e descanso? a região continua interessante sem
  inimigos?
- **A definir com o Murilo:** paleta, luz, partículas e parallax **por área**
  (valores concretos), pois a Bíblia só dá temas e requisitos genéricos. O trabalho
  visual já feito nas 5 salas atuais (luz por sala, parallax, névoa, motes por Eco)
  é compatível com as regras gerais acima, mas precisa ser remapeado se as salas
  mudarem de nome/identidade (ver §2.4).

---

## 8. O que a Bíblia define como "vertical slice" / conteúdo mínimo

### 8.1 Três escopos (Vol. IX, Cap. 2)

| Escopo | Definição literal |
|---|---|
| **MVP** | "Demonstra a ideia. 15~30 minutos. Uma região. Um boss. Poucos inimigos." |
| **Vertical Slice** | "Representa o jogo inteiro. 2 horas. 3 regiões. Sistema completo. Progressão. Transformações. NPCs." |
| **Jogo Completo** | "Todas as regiões. Todos os chefes. Todos os Ecos. Todos os finais." |

"Nunca desenvolver pensando diretamente no jogo completo."

### 8.2 Cinco fases de produção (Vol. IX, Cap. 3)

1. **Fundação:** movimento, combate, câmera, HUD, save.
2. **Vertical Slice:** primeira região, primeiro boss, primeiro Eco, primeiros NPCs.
3. **Expansão:** novas regiões, novos inimigos, novos sistemas.
4. **Conteúdo:** lore, colecionáveis, segredos, áudio.
5. **Polimento:** performance, bugs, feedback, Steam, marketing.

Ordem de prioridade (Vol. IX, Cap. 4): **Jogabilidade → Legibilidade →
Performance → Arte → Efeitos → Conteúdo. Nunca inverter.**

### 8.3 A Vertical Slice em detalhe

- **Objetivo (Vol. IX, Cap. 5):** "Convencer qualquer pessoa. Jogadores.
  Investidores. Imprensa. Steam. Que o jogo vale a pena. Ela deve parecer um jogo
  terminado. Mesmo sendo apenas uma pequena parte dele."
- **Conteúdo (Vol. IX, Cap. 5):** Entrada → Primeira região → Mini-chefe →
  Novo Eco → Hub → Boss → Final da demo.
- **Definição (Vol. XXV, Cap. 3):** "O primeiro grande objetivo do projeto não é
  terminar o jogo. É construir uma única região com qualidade final. Ela deve
  conter: uma introdução; um mapa completo; um mini-chefe; um Arauto; um NPC; um
  Eco; uma transformação visual; trilha sonora definitiva; interface praticamente
  final. Se essa região convencer alguém a comprar o jogo, o projeto está no
  caminho certo."
  - **Atenção — divergência:** o Vol. IX define a Vertical Slice como 2 horas e
    3 regiões; o Vol. XXV a define como **uma única região** com qualidade final.
    Ver §10. Recomendação no §9.
- **Checklist de aprovação (Vol. IX, Cap. 21):** a Vertical Slice só é aprovada se
  possuir: combate completo; um boss memorável; um Eco funcional; NPCs; sistema
  de save; interface definitiva; áudio consistente; efeitos visuais; animações
  polidas; performance estável.
- **Marco da Vertical Slice (Vol. XXV, Cap. 8):** ✔ Combate finalizado. ✔ Primeiro
  chefe. ✔ Música definitiva. ✔ Save funcionando. ✔ Controle completo.
- **Regra do MVP (Vol. XXV, Cap. 2):** "A primeira versão precisa provar apenas
  quatro coisas: O combate é divertido. A exploração é recompensadora. Os Ecos
  funcionam. Um chefe é memorável. Todo o resto pode esperar."

### 8.4 Demo, Steam e lançamento (Vol. IX, Caps. 17–22; Vol. XXV, Caps. 16–23, 28)

- **Roadmap de marcos (Vol. IX, Cap. 17):** Marco 0 — Projeto existe
  (documentação, conceitos, arte); Marco 1 — Movimento perfeito; Marco 2 —
  Combate perfeito; Marco 3 — Primeiro boss; Marco 4 — Primeiro Eco; Marco 5 —
  Vertical Slice; Marco 6 — Página Steam; Marco 7 — Demo Pública; Marco 8 —
  Early Access (opcional); Marco 9 — Versão 1.0.
- **Linha do tempo recomendada (Vol. XXV, Apêndice A):** Mês 1–3 Protótipo jogável;
  Mês 4–8 Vertical Slice; Mês 9–16 Produção principal; Mês 17–20 Content Complete;
  Mês 21–23 Beta e polimento; Mês 24 Lançamento. "Os prazos variam conforme a
  equipe, mas a sequência de objetivos permanece válida." Regra de estimativa
  (Vol. XXV, Cap. 10): **Estimativa × 2 + 20%**.
- **Demo (Vol. IX, Cap. 20):** objetivo é "fazer o jogador desejar continuar. Não
  mostrar tudo. Mostrar apenas o suficiente." Ideal: **25 a 45 minutos.**
  (Vol. XXV, Cap. 20: "A demo termina no momento em que o jogador quer continuar.
  Nunca mostrar tudo.")
- **Página da Steam (Vol. IX, Cap. 18):** só deve ser criada quando existirem:
  logo final, trailer, **20 screenshots**, GIFs, descrição, Capsule Art e sistema
  funcionando. "Nunca abrir uma página apenas com conceitos. A primeira impressão
  influencia muito o algoritmo da Steam e a confiança dos jogadores."
- **Trailer (Vol. IX, Cap. 19):** 10 segundos de atmosfera → 20 segundos de
  gameplay → 20 segundos de boss → 20 segundos de transformação → 10 segundos de
  título (80 segundos no total). "Nenhum trailer deve explicar o jogo. Ele deve
  despertar curiosidade." (Vol. XXV, Cap. 19: o primeiro trailer responde em menos
  de 30 segundos: como é o combate? qual é a atmosfera? quem é o protagonista?
  o que torna este jogo único?)
- **Early Access (Vol. IX, Cap. 22):** "não serve para terminar o jogo. Serve para:
  validar balanceamento; encontrar bugs; medir interesse; ouvir feedback. A
  história principal deve permanecer íntegra."
- **Marketing (Vol. XXV, Caps. 16–18):** começa cedo — compartilhar GIFs,
  animações, chefes, trilhas, bastidores. "Criar comunidade leva tempo." O objetivo
  do marketing inicial não é vender — **é gerar wishlists**. "Cada wishlist aumenta
  a visibilidade no lançamento."
- **Steam — preparação (Vol. XXV, Cap. 17):** página oficial, trailer, screenshots,
  descrição, requisitos, cápsulas gráficas, tags, idiomas suportados. "A página
  da Steam é parte do jogo."
- **Localização (Vol. XXV, Cap. 21):** planejar desde cedo; separar textos do
  código. Português, inglês, espanhol; japonês futuramente.
- **Acessibilidade (Vol. XXV, Cap. 22):** opções mínimas — remapeamento de
  controles; ajuste de volume independente; tamanho da interface; intensidade de
  efeitos visuais; opções para reduzir tremores de câmera.
- **Performance (Vol. XXV, Cap. 23):** 60 FPS estáveis; carregamentos curtos; uso
  eficiente de memória; compatibilidade com Steam Deck como objetivo futuro.
- **Definition of Done (Vol. IX, Cap. 25; Vol. XXV, Cap. 5):** uma funcionalidade
  só é concluída quando funciona em diferentes situações; não introduz regressões;
  possui documentação atualizada; está integrada aos demais sistemas; foi revisada
  visualmente e em gameplay; não depende de placeholders; funciona, está otimizada,
  possui áudio, possui VFX, foi testada, não possui bugs críticos.
  **"'Funciona no meu computador' não é concluído."**
- **Critérios de corte (Vol. IX, Cap. 7; Vol. XXV, Caps. 1, 6):** "Isso melhora o
  jogo? Ou apenas aumenta o tamanho? Se aumenta o tamanho. Cortar." Todo novo
  sistema deve responder: "'Este recurso torna o jogo significativamente melhor?'
  Se a resposta não for um 'sim' claro, ele entra em uma lista para uma futura
  atualização, não para a versão 1.0." Categorias: Obrigatório (sem isso o jogo
  não existe — ex.: combate, chefes, save, mapa); Importante (melhora muito, mas
  pode entrar depois — ex.: modo foto, NG+ expandido); Futuro (não entra na
  versão inicial).
- **Métricas (Vol. IX, Cap. 24; Vol. XXV, Caps. 13, 28):** toda build deve
  registrar tempo até o primeiro chefe, mortes por região, uso dos Ecos, áreas
  pouco exploradas, pontos onde jogadores abandonam a demo e quais chefes geram
  mais tentativas. Sucesso antes de olhar vendas: taxa de conclusão da demo,
  tempo médio de sessão, número de wishlists, avaliações, retenção.
- **Regra final (Vol. XXV, Cap. 30):** "É melhor lançar um jogo excelente de
  8 horas do que um jogo inacabado de 30 horas. Qualidade cria reputação.
  Reputação cria estúdio."
- **Pós-lançamento (Vol. XXV, Caps. 26–27):** planejar antes do lançamento — Patch
  Day 1, correções rápidas, balanceamento, atualizações gratuitas, conteúdo futuro.
  Expansões devem responder "'O que o jogador nunca viu antes?' Não basta
  adicionar mais mapas." Expansões futuras possíveis (Vol. VII, Apêndice C):
  mitologias de outras culturas como Ecos estrangeiros, regiões ocultas do templo,
  antigos portadores de Ecos, guerras esquecidas entre facções, chefes opcionais
  ligados a deuses nunca mencionados na campanha principal — com a ressalva de não
  transformar o jogo em "multiverso mitológico".

---

## 9. Escopo mínimo viável para Steam — recomendação fundamentada na Bíblia

> Esta seção é **recomendação**, não citação: ela aplica as regras da Bíblia
> (§8) à situação real do projeto (desenvolvedor solo, jogo atual com 5 salas e
> sem chefes). Cada item indica de qual regra da Bíblia ele deriva.

### 9.1 A meta concreta: demo pública + página Steam (não o jogo completo)

A Bíblia é explícita: "Nunca desenvolver pensando diretamente no jogo completo"
(Vol. IX, Cap. 2) e o primeiro grande objetivo "não é terminar o jogo. É construir
uma única região com qualidade final" (Vol. XXV, Cap. 3). A Regra Final
(Vol. XXV, Cap. 30) — "um jogo excelente de 8 horas" em vez de "um jogo inacabado
de 30 horas" — reforça que o caminho para a Steam é **uma demo que prova o jogo**,
seguida da página Steam, com o jogo completo construído depois, por expansão
(Fases 3–5 do Vol. IX, Cap. 3).

**Meta recomendada:** uma **demo pública de 25–45 minutos** (Vol. IX, Cap. 20) +
**página Steam** com os pré-requisitos do Vol. IX, Cap. 18. O jogo completo
(8 horas, todas as regiões) é o Marco 9 — não a primeira entrega.

### 9.2 O que é indispensável (deriva dos checklists da Bíblia)

| Item | Conteúdo mínimo | Base na Bíblia |
|---|---|---|
| Movimento | Andar, correr, pular (buffer + coyote), dash, ataque aéreo, ataque descendente | Vol. II, Caps. 3–5; Vol. XXIII, Caps. 11, 19, 34–36 |
| Combate completo | Combo de 3 golpes, ataque carregado, hit stop, shake, partículas, som, feedback; inimigos que ensinam (Duelista, Controlador, à distância) | Vol. IX, Cap. 21; Vol. II, Caps. 6–10; Vol. XV, Cap. 2 |
| Um boss memorável | **O Último Arauto (Minotauro)** — único chefe detalhado na Bíblia, com entrada, 2 fases, transformação em Avatar da Ordem e derrota com entrega do Eco | Vol. XIV, Cap. 17; Vol. V, Caps. 13, 18; Vol. IX, Cap. 21 |
| Um Eco funcional | **Eco da Ordem** — único com portador e recompensa confirmados; dá golpes pesados/escudos/contra-ataques + transformação visual (rachaduras douradas, olhos, espada) | Vol. XII, Cap. 7; Vol. II, Cap. 17; Vol. X, Cap. 17 |
| Primeira região | **Catedral da Ordem** — única região com chefe + catálogo de inimigos + atmosfera definidos; estrutura Entrada → Exploração → Desafio → Descoberta → Atalho → Mini-chefe → Novo caminho → Boss → Conexão | Vol. VI, Cap. 7; Vol. XVI, Cap. 5 |
| Entrada + Hub | Entrada (ensina sem tutorial) + Vila dos Peregrinos (hub, Peregrino + 1–2 NPCs) | Vol. VI, Caps. 5–6; Vol. IX, Cap. 5 |
| Mini-chefe | 1 mini-chefe antes do boss (ex.: Elite — Sentinela de Mármore, a única ficha de inimigo preenchida) | Vol. XVI, Cap. 5; Vol. XII, Cap. 5 |
| NPCs | O Peregrino (primeiro NPC) + Escriba ou Ferreiro; diálogos curtos (máx. 20 linhas) | Vol. VII, Caps. 7–8; Vol. XVIII, Cap. 20 |
| Save | Altares/checkpoints (descanso: salva, recupera vida, inimigos reaparecem, ritual, ambiente responde) + autosave; morte com "O Eco se dispersa..." | Vol. II, Caps. 21–22; Vol. X, Cap. 23 |
| Interface definitiva | HUD mínimo (Vida/Círculo de Eco, Energia, Eco equipado, Fragmentos); menus como códice; sem placeholders | Vol. XIX, Caps. 3–5, 9; Vol. IX, Cap. 21 |
| Áudio consistente | Música adaptativa (exploração/combate/boss), ambiência por camada, leitmotiv do Eco da Ordem, silêncio usado como atmosfera | Vol. XX, Caps. 5, 19; Vol. VIII, Cap. 23 |
| Atmosfera final | Paleta oficial, luz com significado (dourado no altar, luz reduzida no boss), parallax, partículas, foreground/background/skybox, 1 sala de contemplação + 1 ponto panorâmico | Vol. I, §§7, 17; Vol. IV, Cap. 20; Vol. VIII, Cap. 7; Vol. VI, Caps. 20–21 |
| Performance | 60 FPS estáveis, sem softlocks, sem crashes, sem assets faltando | Vol. IX, Cap. 15; Vol. XXV, Cap. 23 |

**Sobre o parry:** o parry é "extremamente difícil, extremamente recompensador,
**não obrigatório**, mas poderoso" (Vol. XXIII, Cap. 13) — e não aparece nos
Volumes II e V–VIII. Recomendação: **fora do indispensável** para a demo; entra
se houver folga, pois a Ordem já dá "contra-ataques" como identidade (Vol. II,
Cap. 17) — decidir com o Murilo se o contra-ataque da Ordem é o parry ou outra
mecânica.

### 9.3 O que pode ficar para depois (com justificativa da Bíblia)

| Item | Por que pode esperar | Base |
|---|---|---|
| Demais regiões (Biblioteca, Jardins, Minas, Abismo, Mausoléu, Trono) | Expansão é a Fase 3; a Vertical Slice é uma região | Vol. IX, Cap. 3; Vol. XXV, Cap. 3 |
| Demais Ecos (Memória, Liberdade, Sacrifício, + 6) | Um Eco funcional basta para provar o sistema; cada Eco é um sistema inteiro (cor, som, partículas, transformação, reações) | Vol. IX, Cap. 21; Vol. XXI, Cap. 5 |
| Demais chefes (Testemunha Cega, Fome do Rio Negro, Arautos II/III, secretos) | Um chefe memorável prova o framework; os demais usam o mesmo framework depois | Vol. IV, Cap. 10; Vol. XXV, Cap. 2 |
| Finais (5 caminhos) | São conteúdo de fim de jogo; a demo termina no boss; a afinidade invisível pode ser registrada desde já sem exibir finais | Vol. VII, Cap. 22; Vol. IX, Cap. 20 |
| NG+ | Categoria "Importante", não obrigatória; pode entrar depois | Vol. XXV, Cap. 6 |
| Mercado Negro, craft profundo, economia regional | Sistemas de meio/fim de jogo; Fragmentos só precisam ter 1–2 usos na demo (ex.: Ferreiro) | Vol. XXI, Caps. 19, 26, 28 |
| Colecionáveis completos (Livro das Memórias cheio) | Fase 4 (Conteúdo); na demo basta a estrutura + poucas entradas | Vol. IX, Cap. 3 |
| Modo foto, conquistas completas, localização total | "Importante"/"Futuro"; localização (EN/ES) planejada desde cedo, mas a demo pode sair em PT-BR + EN | Vol. XXV, Caps. 6, 21 |
| Multiplayer, PvP, procedural, criação de personagem, árvores de habilidade, dezenas de armas | **Lista proibida** — nunca entram no desenvolvimento principal | Vol. XXV, Cap. 7 |

### 9.4 O que fazer com o jogo atual (5 salas já existentes)

O jogo atual tem 5 salas com trabalho visual recente (Jardins Mortos, Santuário,
Arquivo, Câmara, Limiar) — mas **nenhuma delas é uma região da Bíblia** (§2.4) e
nenhuma tem chefe. Duas opções, a decidir com o Murilo:

- **Opção A (recomendada): reconstruir a primeira região como a Catedral da Ordem.**
  Aproveita-se o aprendizado técnico e os assets genéricos (chão texturizado,
  luz, parallax, névoa), mas o mapa, os inimigos (Hoplita, Arqueiro de Bronze,
  Estátua Vigilante, Servo Acorrentado, Centurião Sem Face), o mini-chefe e o
  boss (Último Arauto) são construídos conforme a Bíblia. A Entrada e a Vila
  viram as outras duas "regiões" da contagem do Vol. IX (2h/3 regiões) ou a
  Catedral sozinha cumpre a definição do Vol. XXV (1 região com qualidade final).
- **Opção B: remapear as 5 salas existentes para regiões da Bíblia** (ex.: Jardins
  Mortos → Jardim das Raízes Eternas; Arquivo → Biblioteca Afogada; Santuário →
  Catedral; Câmara → ?; Limiar → Trono Partido?). Exige decidir o mapeamento e
  aceitar que a primeira região jogável seria o Jardim, não a Catedral — o que
  contraria a ordem natural do Vol. VI, Cap. 3 (Catedral antes do Jardim) e deixa
  a demo sem o único boss detalhado da Bíblia.

Em qualquer opção, o trabalho já feito (chão, fundos, altar, luz, parallax,
atmosfera) **não se perde**: são sistemas e técnicas reutilizáveis — mas as salas
precisam ganhar identidade de região da Bíblia (nome, Eco dominante, inimigos,
música, paleta e chefe próprios) para passar no Teste da Steam (Vol. VIII,
Apêndice B).

### 9.5 Sequência prática sugerida (deriva dos marcos da Bíblia)

1. **Decisões com o Murilo** (§11) — sem elas, a reescrita constrói sobre areia.
2. **Fundação** (Fase 1, Vol. IX, Cap. 3): movimento, combate, câmera, HUD, save —
   na arquitetura do Vol. IV (componentes, Resources, eventos, state machines).
3. **Primeira região** (Catedral da Ordem): mapa completo, inimigos do catálogo,
   mini-chefe, NPCs (Peregrino + Escriba), Eco da Ordem, transformação visual,
   trilha definitiva, interface praticamente final.
4. **Boss** (Último Arauto) + final da demo (Vol. IX, Cap. 5).
5. **Checklist da Vertical Slice** (Vol. IX, Cap. 21) + Definition of Done
   (Vol. IX, Cap. 25) + playtests.
6. **Página Steam** (pré-requisitos do Vol. IX, Cap. 18) + trailer de 80s
   (Vol. IX, Cap. 19) + **demo pública de 25–45 min** (Vol. IX, Cap. 20).
7. **Depois:** expansão por região, na ordem natural do Vol. VI, Cap. 3, com
   congelamento de conteúdo antes do Beta (Vol. XXV, Cap. 15) e Early Access
   apenas se fizer sentido (Vol. IX, Cap. 22).

---

## 10. Contradições internas da Bíblia (resolver antes da reescrita)

1. **Cores de Memória e Liberdade invertidas.** Vol. II, Cap. 17 + Vol. VIII,
   Cap. 5: Memória = azul/turquesa/prata; Liberdade = roxo/magenta/violeta.
   Vol. XIX, Cap. 17: Liberdade = azul/turquesa; Memória = roxo/âmbar. (Ver §3.5;
   verificado diretamente no texto.)
2. **Último Arauto: primeiro boss ou chefe final?** Vols. V (Cap. 13) e VI
   (Cap. 7): primeiro grande boss, chefe da Catedral da Ordem, recompensa Eco da
   Ordem (Vol. XII, Cap. 7). Vols. XX (Cap. 13), XXI (Cap. 16) e XXII (Caps. 15,
   16, 21, 27): confronto final, recompensa **Eco do Sacrifício**. As duas
   versões não podem ser verdadeiras ao mesmo tempo.
3. **Listas de regiões divergentes.** 6 regiões (Vol. III, Cap. 8) vs. 9 regiões
   (Vol. VI, Caps. 5–13) vs. 10 regiões no macro-mapa "não definitivo"
   (Vol. XVI, Apêndice B) vs. funções do organismo (Vol. XVI, Cap. 2).
4. **Ordem de progressão incompleta.** O exemplo do Vol. VI, Cap. 3 omite as Minas
   dos Ecos; o Vol. XXI, Apêndice A, usa apenas "Arauto I/II/III" genéricos.
5. **Vertical Slice: 3 regiões/2h ou 1 região?** Vol. IX, Cap. 2: 2 horas, 3
   regiões. Vol. XXV, Cap. 3: uma única região com qualidade final.
6. **Duração da campanha:** Vol. I, §3 (Pilar 4): "após 15 horas". Vol. XXV,
   Cap. 30: "um jogo excelente de 8 horas". (Provavelmente 15h era a ambição
   inicial e 8h a meta revisada — a definir.)
7. **Minotauro = Último Arauto?** O Vol. XII, Cap. 7 os trata como o mesmo ser
   ("O Último Arauto / Minotauro"); o Vol. V, Cap. 18 chama o Minotauro de
   "Nosso Arauto" sem conectar explicitamente os dois. A maioria das evidências
   aponta para o mesmo ser — confirmar com o Murilo.
8. **Testemunha Cega e Fome do Rio Negro: chefes reais ou exemplos?** No
   Vol. XVIII, Cap. 26 são **exemplos de estilo de nomeação**; no Vol. XXII,
   Cap. 16 recebem verbos dominantes (Observar/Consumir) como chefes. Status
   ambíguo.
9. **Parry existe ou não?** Ausente nos Volumes II e V–VIII; presente como
   mecânica opcional e poderosa no Vol. XXIII, Cap. 13, e como "contra-ataque" na
   lista do Vol. X, Cap. 16.
10. **"Altar" vs. "santuário".** O checkpoint é definido como "altar" no Vol. II,
    Cap. 21 — mas a palavra "altar" **não aparece** nos Volumes XV–XXVII, onde
    "santuário" aparece sem definição (Vol. XXI, Cap. 3).
11. **Perguntas obrigatórias sobre chefes diferem.** Vol. I, §14: "Qual Eco
    carrega? Por que o jogador precisa derrotá-lo?" Vol. III, Cap. 16: "Qual
    mentira acredita? Qual Eco o sustenta?"
12. **Estamina vs. Energia.** O jogo "não utilizará estamina tradicional"
    (Vol. II, Cap. 15) — mas o HUD tem "Energia" como "estabilidade espiritual"
    (Vol. XIX, Cap. 5). São conceitos diferentes (energia não é barra de ação),
    mas a distinção nunca é explicitada.

---

## 11. A definir com o Murilo (lista de decisões antes da reescrita)

1. **Cores dos Ecos:** Memória = azul e Liberdade = roxo (Vols. II/VIII, já usado
   no trabalho atual) ou o inverso (Vol. XIX, Cap. 17, v1.0)? Registrar a decisão.
2. **Último Arauto:** primeiro boss da Catedral com Eco da Ordem, ou chefe final
   com Eco do Sacrifício — ou dois momentos/seres distintos?
3. **Lista canônica de regiões:** qual lista vale (A, B ou C do §2.2)? E qual o
   mapeamento das 5 salas atuais para regiões da Bíblia (ou reconstruir)?
4. **Ordem de progressão final** das regiões, incluindo onde entram as Minas dos
   Ecos.
5. **Primeiro Eco:** é o Eco da Ordem (do Último Arauto)? Qual Eco dá o Double
   Jump?
6. **Chefes:** Testemunha Cega e Fome do Rio Negro são chefes reais? Quem são
   Arauto I, II e III e onde ficam? Quantos chefes terá a v1.0?
7. **Ecos jogáveis na v1.0:** só Ordem/Memória/Liberdade/Sacrifício, ou os 10 da
   lista do Vol. XVIII, Cap. 10? O que cada um dá em gameplay (habilidade nomeada)?
8. **Finais:** quantos dos 5 caminhos entram na v1.0 e como a afinidade os decide?
9. **Parry:** entra na demo como mecânica ou fica para depois? O contra-ataque da
   Ordem é o parry?
10. **Checkpoints:** manter "altares" (nome atual do jogo) ou adotar "santuários"?
    Quais as opções ao descansar?
11. **Nome do protagonista:** "O Vaso" (criado fora da Bíblia, 0 ocorrências no
    texto) permanece como identidade oficial?
12. **Armas:** quais das 4 armas nomeadas entram, e quando (a demo usa só a
    Espada do Primeiro Juramento)?
13. **Duração e preço:** meta de 8h (Vol. XXV) ou 15h (Vol. I)? Preço e data não
    existem na Bíblia — decisão de publicação, não de design.
14. **Vertical Slice:** seguir a definição de 1 região (Vol. XXV) ou de 3 regiões /
    2h (Vol. IX)?
15. **NPCs e quests da demo:** quais NPCs entram (Peregrino + quem?) e há alguma
    quest invisível concreta na demo?

---

### Decisões registradas (2026-12-09, por Murilo)

1. **Cores dos Ecos:** seguir a Bíblia; onde houver contradição, Muse decide o que parecer melhor. Decisão aplicada: Memória = azul/turquesa, Liberdade = roxo (maioria dos volumes; já usado no trabalho visual atual).
2. **Último Arauto:** primeiro chefe, concede o Eco da Ordem. O "chefe final" da Bíblia fica para outro ser/forma posterior.
3. **Regiões:** reconstruir a primeira região como a **Catedral da Ordem**, reaproveitando as 5 salas atuais como base de layout.
4. **Protagonista sem nome:** "O Vaso" era apenas um nome teórico. O jogador escreve a história do personagem; sem nome é mais poético. Manter o sprite; remover o nome da UI e dos textos.
5. **Escopo Steam:** demo pública de 25–45 min + página na Steam (Catedral + Arauto + Eco da Ordem + save + HUD). Não o jogo completo de uma vez.

## 12. Fontes por volume (para consulta)

- **Vol. I** — Visão, pilares, protagonista, Ecos (regras), mundo, chefes, level
  design, game feel, atmosfera, IA, princípios de ouro, manifesto.
- **Vol. II** — Core gameplay: loop, movimento, pulo, dash, ataque, combo, hit
  stop, shake, vida, cura, estamina (não), Ecos (primeiros 3), progressão, estados,
  checkpoints, morte.
- **Vol. III** — Lore: origem dos Ecos, guerra invisível, Queda, templo, regiões,
  facções, Arautos, Último Arauto, chefes, NPCs, objetos de lore, mistério,
  transformações.
- **Vol. IV** — Arquitetura técnica: estrutura, scripts, componentes, state
  machines, eventos, Resources, save/flags, UI, áudio, câmera, luz, shaders,
  performance, pipeline de arte com IA.
- **Vol. V** — Combate e inimigos: filosofia, tríade, classes, telegraphs, ritmo,
  dificuldade, hitboxes, IA, Último Arauto, estrutura de boss, Minotauro, morte
  de chefes, recompensas, elites, ecossistema, catálogo de inimigos (3 áreas).
- **Vol. VI** — Atlas e level design: mapa, ordem de exploração, 9 regiões,
  conexões, verticalidade, segredos, puzzles, ritmo, salas memoráveis, mapa do
  jogador.
- **Vol. VII** — Narrativa e NPCs: Peregrino, Escriba, Curandeira, Ferreiro,
  Colecionador, quests invisíveis, afinidade, finais (5 caminhos), última conversa,
  Silêncio (nota de direção criativa).
- **Vol. VIII** — Direção de arte: paleta, luz, composição, arquitetura, vegetação,
  silhueta, transformação do protagonista, animação, partículas, interface, áudio,
  pipeline de arte, prompts de IA, Teste da Steam.
- **Vol. IX** — Produção: MVP/Vertical Slice/jogo completo, 5 fases, prioridades,
  critérios de aprovação e corte, pipeline, roadmap de marcos, página Steam,
  trailer, demo, Early Access, métricas, Definition of Done.
- **Vol. X** — Sistemas centrais: input, movimento, combate (fluxo, hit stop,
  i-frames, sem estamina), IA, boss AI, arena, save, inventário, relíquias, HUD,
  câmera, áudio, performance.
- **Vol. XI** — Cosmologia e lore: Primeiro Eco, Silêncio, Grande Templo,
  civilizações, Arautos, Minotauro, protagonista, nomes de NPCs para o Vaso,
  Ecos sem moral, Grande Revelação.
- **Vol. XII** — Banco de dados de conteúdo: fichas (inimigo, boss, NPC, Eco,
  região, relíquia), Sentinela de Mármore, Último Arauto, VFX, áudio, documentos,
  nomenclatura, referências.
- **Vol. XIII** — Experiência do jogador: primeiros 5 minutos, ritmo, recompensa,
  silêncio, absorção de Eco, curiosidade, momentos memoráveis, final.
- **Vol. XIV** — Design de chefes: 5 pilares, estrutura universal, entrada,
  pré-figuração, telegraphs, transformação, fases, arena, música, morte,
  recompensa, chefes secretos, chefe final, revisão do Minotauro.
- **Vol. XV** — Inimigos: funções, regra dos 3 encontros, famílias, 3 exemplos
  detalhados, elites, IA, cooperação, silhueta, drops, matriz de encontros.
- **Vol. XVI** — Level design: templo-organismo, 5 leis do mapa, estrutura de
  região, loops, verticalidade, luz, segredos, backtracking, região inicial,
  macro-mapa (10 regiões, não definitivo).
- **Vol. XVII** — Quests: missões invisíveis, estados de NPCs, arquétipos, cadeias,
  escolhas, memórias, eventos perdíveis, diário, última conversa.
- **Vol. XVIII** — Narrativa: regra dos 30%, eras, lista de 10 Ecos, linguagem por
  facção, diálogos, símbolos, máscaras, medo, finais, última frase, nomes de
  chefes (exemplos).
- **Vol. XIX** — UI/UX: HUD, Círculo de Eco, energia, Fragmentos, menus-códice,
  tipografia, cores dos Ecos (versão invertida), checkpoints, game over,
  conquistas.
- **Vol. XX** — Áudio: camadas por região, música dinâmica, instrumentação por Eco,
  ambiência, passos, verticalidade sonora, vozes dos Ecos, vitória, assinatura de
  absorção (3 notas).
- **Vol. XXI** — Economia e progressão: 5 camadas, Fragmentos, morte e perda,
  armas (4 nomeadas), armaduras, relíquias (máx. 6 slots), craft, comerciantes,
  Mercado Negro, escala de poder (~3x), cadência de recompensa, NG+, linha de
  progressão (Arauto I/II/III), Eco do Sacrifício.
- **Vol. XXII** — Inimigos e chefes: hierarquia, famílias, telegraphing, fases,
  verbos dos chefes (Resistir/Observar/Consumir), IA, arena, morte, recompensa.
- **Vol. XXIII** — Combate: golpes, parry, stagger, cancelamentos, números
  (hit stop 3–8f, buffer 120ms, coyote 80ms), linguagem dos Ecos, 12 mandamentos.
- **Vol. XXIV** — Técnica: estrutura de pastas, Git, save (só dados), tags,
  performance (60 FPS).
- **Vol. XXV** — Produção: escopo, regra do MVP, Vertical Slice (1 região),
  roadmap 24 meses, gestão de escopo, lista proibida, Steam, wishlist, trailer,
  demo, localização, acessibilidade, regra final (8h excelentes > 30h inacabadas).
- **Vol. XXVI** — Estúdio: missão, DNA, filosofia narrativa e visual, pipeline,
  checklist de qualidade.
- **Vol. XXVII** — Manual do diretor criativo: regras de decisão, silêncio,
  segunda impressão, mistério, escopo.
