# ÁLIBI | ProjectAlibi
## Master brief para Astra Persistent — Operação 01: Casa de Vidro

**Versão:** 1.0 · **Idioma do jogo:** português brasileiro · **Plataforma:** Windows PC · **Estado:** especificação inicial, não implementação existente

> Um jogo que poderia ter sido modelado em 1999, mas iluminado em 2026.
>
> Todo mundo tem algo a esconder.

---

## 0. Mandato de desenvolvimento (leia primeiro)

Você é o agente responsável por desenvolver **ÁLIBI**, um jogo single-player de infiltração social, exploração e ação em terceira pessoa. Trabalhe em modo Persistent, assumindo as responsabilidades de game designer, level designer, programador, technical artist, artista de ambientes e QA. O resultado esperado é um projeto Godot realmente executável, editável e, se o ambiente permitir, exportado para Windows. Não entregue apenas um GDD, um render, uma cena estática ou uma coleção de sistemas desconectados.

O documento é a fonte inicial de verdade. Leia-o inteiro antes de alterar o projeto. Preserve os pilares mesmo quando precisar reduzir a implementação. Tome decisões de detalhe autonomamente, registre as decisões e use soluções simples quando forem suficientes. As falas, nomes, números e medidas aqui são propostas de produção, ajustáveis desde que a intenção se mantenha. Não transforme a estética retrô em desculpa para acabamento ruim.

### 0.1 Prioridades, nesta ordem

1. Loop completo de jogo com começo fora da propriedade, oportunidades descobertas pelo jogador, infiltração, três objetivos e extração.
2. Identidade visual **Cinematic PSX**: arquitetura brasileira convincente, assets retrô coerentes e iluminação cinematográfica moderna.
3. NPCs com percepção contextual, diálogos e consequências persistentes; ser visto não equivale a falhar.
4. Diferentes abordagens válidas, sem uma única sequência obrigatória.
5. Estabilidade, controles responsivos, animação, áudio, legibilidade e desempenho.
6. Expansão de conteúdo e refinamentos opcionais apenas depois de validar o núcleo.

### 0.2 Regras para autonomia

- Primeiro inspecione o repositório/diretório atual, ferramentas disponíveis, versão do Godot, GPU/renderizador e permissões. Não presuma que o ambiente é Windows: o alvo é Windows, o ambiente do agente pode ser Linux ou outro.
- Se o projeto já existir, preserve mudanças não relacionadas. Não apague trabalho anterior nem sobrescreva arquivos do usuário indiscriminadamente. Se vazio, inicialize um projeto Godot 4 estável.
- Use GDScript tipado, cenas e recursos nativos. Não use Narrative Pro 2, Unreal, Unity, Babylon.js, Three.js ou uma aplicação web como substituto silencioso.
- Instale/configure dependências apenas quando permitido e necessário. Não exponha tokens, credenciais ou serviços MCP à internet; não use serviços pagos ou compre assets sem autorização.
- Trabalhe em milestones pequenos e verificáveis. Planeje, implemente, execute, observe, corrija e repita. Não pare após o primeiro resultado visual funcional: compare capturas e refine composição, luz e materiais.
- Quando houver Git, faça commits pequenos e descritivos por milestone, sem misturar alterações alheias. Não invente URL de repositório nem publique ou faça push para um remoto não autorizado. Registre branch e commits reais.
- Não declare testes aprovados se não foram executados. Diferencie teste automatizado de lógica, playtest gráfico, inspeção estática e validação manual pendente.
- Não espere uma resposta do usuário a cada escolha artística ou detalhe técnico. Se uma limitação impedir uma tarefa, registre a limitação, use um caminho alternativo compatível e prossiga com trabalho útil. Não finja que a limitação foi resolvida.
- Não reduza toda a missão a uma cinemática ou a diálogos que apenas mudam textos. Cada escolha central deve alterar o estado real do jogo.

### 0.3 Entregáveis

Projeto com `project.godot`, cena inicial, assets e scripts-fonte, instruções de execução, configuração de inputs, testes de lógica e smoke tests, evidências visuais reais quando disponíveis, registro de progresso, licenças e créditos de assets, preset de exportação Windows e build se os templates estiverem disponíveis. Ao terminar, reporte o que foi feito, como rodar, caminhos reais, testes executados, limitações e trabalho pendente. Não entregue somente screenshots.

---

## 1. Identidade do projeto

| Item | Decisão |
|---|---|
| Nome de trabalho | **ÁLIBI** (Alibi sem acento em identificadores) |
| Diretório/repositório sugerido | `ProjectAlibi` |
| Primeira missão | **Operação Casa de Vidro** |
| Tagline proposta | Todo mundo tem algo a esconder. |
| Gênero | Third-person immersive sim / stealth social / action-adventure |
| Plataforma | Desktop Windows, teclado e mouse inicialmente |
| Modo | Single-player offline, sem backend obrigatório |
| Engine | Godot 4, renderizador Forward+ |
| Linguagem | GDScript |
| Direção visual | Cinematic PSX (low-poly retrô + iluminação moderna) |
| Cenário | Mansão brasileira de alto padrão, região serrana do Sul do Brasil |
| Horário | Fim de tarde, transição para a noite |
| Escopo | Uma missão compacta, autocontida, rejogável |
| Duração desejada | 45–75 min na primeira partida da versão completa; protótipo inicial menor |

Nome e tagline são provisórios: não há verificação de marca registrada ou disponibilidade comercial. Todos os personagens, empresas, lugares específicos e crimes da missão são ficcionais. Não reproduza pessoas, mapas privados, empresas, logos ou propriedades reais identificáveis.

### 1.1 Referências (influências, não cópias)

- **Hitman / Blood Money / World of Assassination:** sandbox pequeno, disfarces com contexto, oportunidades ambientais, NPCs com rotinas, missão rejogável.
- **Uncharted:** progressão dramática, composição de cena, exploração legível e momentos cinematográficos, sem transformar todo o nível em corredor linear.
- **John Wick e Max Payne:** linguagem cinematográfica de ação, enquadramentos e protagonista profissional; Max Payne (2001) também é referência de escala, proporções e câmera.
- **Perfect Dark (Carrington Villa):** múltiplos objetivos em uma residência, variedade espacial em um nível compacto.
- **Gloomwood, Blood West, Compound Fracture, Murder House, HROT, DUSK:** geometria retrô, materiais com personalidade e atmosfera.
- **El Paso, Elsewhere:** terceira pessoa e iluminação expressiva; **Fallen Aces:** agência e interações emergentes; **Selaco:** acabamento moderno em visual retrô; **The Drifter:** composição de luz e cor, não como referência de geometria 3D.

Use essas obras para estudar princípios gerais. Crie identidade, personagens, arquitetura, UI, trilha, texturas e modelos originais. Não extraia assets de jogos comerciais nem recrie fases existentes.

### 1.2 Fantasia do jogador

Você é um profissional discreto, inteligente e adaptável. O poder principal não é a arma: é perceber algo que os demais personagens ignoram, compreender o contexto e improvisar. O jogador deve poder explorar sem saber previamente a solução, descobrir uma oportunidade e utilizá-la. Uma pequena falha não deve obrigar reload; a missão reage a ela.

### 1.3 Pilares não negociáveis

- A missão começa **fora da mansão**, na estrada; o jogador não recebe uma rota de infiltração pronta.
- Oportunidades descobertas organicamente por observação, exploração e conversa.
- A oportunidade da pizza é uma sequência central: conversa dos guardas → van da pizzaria na estrada → disfarce e entrega → acesso narrativo limitado à área de serviço.
- Disfarce altera permissões e conversas, não concede invisibilidade.
- NPCs podem conversar antes de qualquer hostilidade; ser visto em local inadequado pode gerar questionamento e chance de resolver a situação na lábia.
- Persuasão depende do contexto: área, NPC, informações e estado atual. Não é um botão universal nem um atributo de carisma aleatório.
- Três objetivos principais independentes após a infiltração: resgatar Rafael, eliminar Augusto Ferraz e recuperar os arquivos.
- A conclusão exige a extração de Rafael; ordem dos objetivos livre e reconhecida em diálogos.
- Estética PSX deliberada, com iluminação volumétrica, sombras modernas e proporções humanas plausíveis.
- A mansão é brasileira, rica e habitada, não um cenário genérico com bandeiras colocadas por cima.

---

## 2. Premissa, personagens e narrativa

### 2.1 Sinopse

Augusto Ferraz, empresário de 52 anos com patrimônio em imóveis e logística, mantém uma rede criminosa escondida sob uma imagem pública respeitável. Rafael, informante que descobriu provas comprometedoras, desapareceu e está preso em uma dependência da propriedade. Augusto pretende deixar o país. Um contato anônimo envia o protagonista para resgatar Rafael, obter as provas e eliminar o alvo antes da partida.

Na superfície, a propriedade está em uma noite comum: funcionários preparando o jantar, convidados conversando, seguranças fazendo seu turno e uma entrega atrasada. Por baixo, há uma operação em andamento. A discrepância entre normalidade e ameaça é o motor dramático.

Não imponha um cronômetro real apertado na primeira versão. A urgência pode ser narrativa; se houver eventos temporizados, devem ser testados, previsíveis e não provocar softlocks. O jogador precisa poder explorar.

### 2.2 Elenco principal

| NPC | Personalidade e função |
|---|---|
| Protagonista | Profissional reservado, fala econômica, humor seco. Silhueta marcante, roupas discretas; nome e passado ainda abertos. |
| Augusto Ferraz | Empresário rico, carismático, arrogante e aparentemente tranquilo. Figura central da missão. Tem rotina narrativa e pode conversar com o jogador em condições válidas. |
| Rafael | Informante capturado. Cansado, mas lúcido e capaz de andar. Fornece contexto e informações, não é um objeto de quest. |
| Marcelo | Chefe de segurança. Mais exigente que guardas comuns. Coordena o estado de alerta por eventos do jogo. |
| Dona Célia | Governanta experiente. Conhece a casa, desconfia de Augusto e pode se tornar uma aliada. |
| Lucas | Motorista. Aguarda instruções de viagem; contextualiza a partida de Augusto em diálogos. |
| Juninho | Entregador da pizzaria fictícia Forno do Nono. Está atrasado e quer terminar seu expediente. Alívio cômico discreto. |
| Guardas da guarita | Dois colegas no início da missão, com conversa sobre a pizza. Diferencie vozes, silhuetas e personalidade. |
| Funcionários e convidados | Dão vida ao lugar, oferecem conversas de ambientação, pistas e pequenas interações. |

Alvo da versão completa: cerca de 20–30 NPCs, se desempenho e qualidade permitirem. Vertical slice: 5–8 NPCs úteis. Evite multiplicar NPCs estáticos que não acrescentam nada. Use português brasileiro natural, sem caricaturas regionais ou estereótipos. Legendas obrigatórias; dublagem opcional, sem clonar vozes de pessoas reais.

---

## 3. Roteiro jogável — começo, meio e fim

A estrutura em capítulos é uma organização do roteiro, não uma ordem rígida de quests. O meio da missão é não linear. Falas são exemplos de tom e conteúdo, ajustáveis durante produção. Interações sensíveis são abstrações ficcionais de gameplay vinculadas a estados do jogo, não simulações realistas de sistemas de segurança ou procedimentos criminosos.

### 3.1 Capítulo I — Do lado de fora

**Cena inicial:** estrada asfaltada cercada de vegetação, terreno serrano, final de tarde, céu dourado. O protagonista chega de carro ou já está estacionado num recuo. Uma tomada curta estabelece a propriedade, sem revelar toda a planta. Em seguida o jogador assume o controle a pé. Veículo dirigível não é requisito: a chegada pode ser uma cena breve ou contextualização visual.

**Diálogo inicial (telefone):**

- Contato: “É essa propriedade. Rafael está aí dentro. O Ferraz pretende sair do país ainda hoje.”
- Protagonista: “E as provas?”
- Contato: “Rafael descobriu onde ele guarda os arquivos. Encontre o rapaz e talvez consiga as duas coisas.”
- Protagonista: “Alguma sugestão de como entrar?”
- Contato: “Você está vendo a casa. Eu não. Improvisa.”

HUD: **Infiltre-se na propriedade.** O briefing registra os três objetivos narrativos no diário, mas o primeiro passo visível é aberto. Não coloque trilha luminosa, waypoint obrigatório na van, explicação de todas as rotas ou marcador através da parede para Rafael. Ensine só controles básicos e interação.

Elementos da aproximação: estrada, recuo do carro, vegetação, vista parcial da mansão, portão/guarita, van da pizzaria, área externa explorável e pontos de interação ficcionais. O nível deve comunicar onde é possível ir com composição, sinalização ambiental e enquadramento.

### 3.2 Oportunidade A — A pizza chegou (obrigatória na vertical slice)

Os dois guardas conversam quando o jogador se aproxima o suficiente. A conversa acontece de maneira diegética, com legendas opcionais por proximidade; não deve ser perdida para sempre caso o jogador não esteja olhando para eles. A pista fica registrada no diário quando ouvida.

- Segurança 1: “Cara, cadê essa pizza? Pedi faz quase uma hora.”
- Segurança 2: “Também, nesse fim de mundo. Deve ter errado a entrada de novo.”
- Segurança 1: “Se chegar fria, eu vou pedir meu dinheiro de volta.”
- Segurança 2: “Você pediu de calabresa?”
- Segurança 1: “Metade calabresa, metade frango com catupiry.”

A van branca, de estilo utilitário compacto brasileiro, está estacionada na estrada. Identidade visual original da pizzaria fictícia **Forno do Nono** (crie letreiro e embalagens próprios). Juninho reclama do aplicativo e do atraso. Disponibilize uma interação claramente ficcional e voluntária: o entregador aceita que o protagonista ajude na entrega; a van oferece uniforme e caixa de pizza como objetos de quest. Não torne obrigatório agredir Juninho. O jogador pode encontrar a van antes de ouvir a conversa, e ainda assim descobrir a oportunidade por diálogo; ouvir a guarita desbloqueia uma opção adicional.

Na guarita:

- Segurança: “Boa noite. É a pizza?”
- Respostas possíveis: “Isso mesmo, Forno do Nono.” / “[Pista descoberta] Metade calabresa, metade frango com catupiry.” / “Me mandaram entregar lá dentro.” / “Esquece, vou voltar.”

O resultado é controlado pelas regras narrativas do jogo. Com o item de quest e contexto adequado, o jogador recebe permissão temporária de entrega; a resposta baseada na pista torna a interação mais favorável. Sem requisitos, o NPC pode negar a passagem ou sugerir retorno. A permissão abre a sequência de entrega e vale apenas para o escopo previsto pela missão.

Dentro da propriedade, leve a pizza a um ponto de interação na área de serviço. Os guardas/funcionários reconhecem a entrega em diálogos. O item e o estado de quest são atualizados. O jogador agora pode decidir o que fazer; a rota da pizza não conclui nenhum dos três objetivos automaticamente.

**Teste chave:** jogador que nunca ouviu a conversa não vê a resposta especial; jogador que ouviu vê a opção e consegue uma reação diferente. Vestir uniforme não abre todas as áreas.

### 3.3 Outras abordagens (alternativas reais de gameplay)

| Rota | Intenção lúdica | Requisito de produção |
|---|---|---|
| B — Boa conversa | Infiltração pelo diálogo, sem começar com disfarce de pizza | NPC de recepção oferece uma pequena ramificação contextual, com permissão limitada gerada por estado narrativo; há opção de recuar sem punição grave. |
| C — Ninguém me viu | Stealth e exploração por um percurso ficcional nos fundos | Obstáculo de travessia sinalizado pelo level design e interação de navegação própria do jogo; não precisa copiar vulnerabilidades ou procedimentos reais. |
| D — Ordem de serviço | Abordagem de funcionário/manutenção | Quest curta e item de autorização fictício; recompensa com acesso restrito ao papel narrativo. |
| E — Sem sutileza | Abordagem de ação, com consequências | Transição para estado de combate do jogo, objetivos ainda alcançáveis salvo falha explícita. Não exigir simulação tática realista. |

Acesso vertical opcional pode ser um pequeno percurso inspirado em aventura cinematográfica, desde que controles e animações estejam bem implementados. Na primeira vertical slice, implemente pizza + uma alternativa jogável; antes da primeira missão completa, pizza + diálogo + stealth são essenciais. D, E e travessia vertical podem vir depois, sem comprometer a entrega do núcleo.

### 3.4 Capítulo II — Uma casa cheia de segredos

O jogador entra em uma casa aparentemente normal: jantar em preparação, convidados conversando, funcionários trabalhando, seguranças comentando futebol, Augusto recebendo empresários. A missão passa a apresentar três objetivos simultâneos, sem impor a ordem.

Exemplos de eventos ambientais: um funcionário reclama de ordens recentes; Dona Célia comenta que uma área não está disponível; Lucas recebe uma ligação sobre uma viagem; os convidados mencionam uma reunião. As pistas alimentam o diário e liberam interações específicas. Não transforme todos os diálogos em exposição ou tutorial. Alguns existem só para dar vida à casa.

### 3.5 Capítulo III — O informante

Rafael está preso em uma dependência ficcional do subsolo, visualmente distinta dos ambientes luxuosos. O acesso é um desafio abstrato de quest, resolvido por uma interação, estado de diálogo ou exploração prevista pelo jogo. Evite puzzles arbitrários sem indicação.

Ao encontrá-lo:

- Rafael: “Quem é você?”
- Protagonista: “Vim tirar você daqui.”
- Rafael: “Demorou, hein?”
- Protagonista: “Você consegue andar?”
- Rafael: “Consigo. Mas escuta, o Ferraz tem os arquivos no escritório. Tem gente muito maior que ele envolvida nisso.”

Opções: “Vamos embora agora.” / “Preciso recuperar os arquivos primeiro.” / “O que você sabe sobre o Ferraz?” / “Espere aqui até eu voltar.”

O diálogo reconhece arquivos já recuperados e Augusto já eliminado. Rafael pode acompanhar o jogador ou esperar em um ponto narrativo seguro designado pelo jogo, sem bloquear objetivos restantes. Implemente follow/wait, recuperação de navegação e tratamento de distância; nunca deixe um erro de pathfinding invalidar a missão. Libertar não é o mesmo que extrair: o estado do informante muda para resgatado/aguardando/acompanhando, e a conclusão geral requer extração.

### 3.6 Capítulo IV — Os arquivos

O escritório de Augusto, no piso superior, é um ambiente de destaque visual: madeira, estantes, arte brasileira fictícia, fotografias originais, prêmios empresariais e vista da serra. O objetivo é interagir com um conjunto de evidências ficcionais mediante um pequeno desafio investigativo.

Pelo menos duas soluções no jogo completo: informação fornecida por Rafael; investigação de objetos interativos; ou ramificação com um NPC. Não simule invasão de dispositivos reais: a interação de obtenção dos arquivos é uma abstração claramente ligada ao estado da missão.

Ao recuperar as provas:

- Contato: “Recebi os arquivos. Caramba... isso é muito maior do que pensávamos.”
- Protagonista: “Então espero que valha a pena.”
- Contato: “Vale. Tire o Rafael daí.”

Adapte a última linha se Rafael já estiver em segurança. O evento registra `evidence_acquired` uma única vez e habilita opções de diálogo narrativas.

### 3.7 Capítulo V — O anfitrião

Augusto não é um marcador estático. Ele possui uma rotina de cenas/atividades e deslocamentos plausíveis dentro do sandbox, com conversas e reações ao estado da missão. Se o jogador não estiver hostil, pode existir uma conversa opcional com ele.

- Augusto: “Desculpe, nós já nos conhecemos?”
- Opções contextuais: resposta neutra; pergunta sobre negócios; confronto verbal com fatos descobertos; encerrar conversa.

O objetivo ficcional é **eliminar Augusto**, resolvido pelo sistema de ação do jogo ou por um evento narrativo implementado e testado. Não é necessário criar uma simulação detalhada de assassinatos, acidentes ou procedimentos reais. Use animações e efeitos estilizados não gráficos. A conclusão atualiza `target_eliminated` e pode alterar o comportamento dos NPCs quando o evento é percebido pelo jogo; não force um alarme automático independente da situação.

### 3.8 Capítulo VI — Hora de ir embora

Quando os três objetivos estiverem cumpridos (Rafael libertado, provas recuperadas, Augusto eliminado), o objetivo de extração torna-se conclusivo. O jogador deve alcançar um ponto de saída com Rafael em estado válido de extração. Se chegar antes, a UI informa quais objetivos estão pendentes e permite voltar.

Variações de desfecho: **Fantasma** (sem alerta global), **Impostor** (identidade social mantida), **Caos** (alerta/ação). Na versão inicial, todas podem usar o mesmo ponto de conclusão com falas e estatísticas diferentes. Perseguição de carro é opcional pós-MVP, não requisito para fechar a missão.

Cena final curta: Rafael entra no carro, o protagonista prepara a saída.

- Rafael: “Você sempre trabalha desse jeito?”
- Se a oportunidade da pizza foi utilizada, Protagonista: “Hoje foi até tranquilo. Só esqueci de cobrar a entrega.”
- Caso contrário, frase curta contextual, por exemplo: “O importante é que você está aqui.”

Fade out, **OPERAÇÃO CONCLUÍDA**, tela de resultados e opções de reiniciar missão / voltar ao menu. Nenhuma cutscene deve impedir reinício ou causar duplicação de eventos.

---
## 4. Level design — a propriedade

### 4.1 Princípios

A mansão é um sandbox compacto, vertical e denso, com conexões espaciais coerentes. Não crie uma cidade inteira nem um labirinto de corredores sem função. Cada ambiente precisa ter uma função arquitetônica plausível, uma composição visual reconhecível e, quando relevante, uma função de gameplay. O jogador deve conseguir se orientar por marcos visuais mesmo com HUD mínimo.

Use uma propriedade inteiramente inventada, com planta não baseada em residências reais. Estruture o nível em zonas de permissões de jogo, não em uma simulação de instalações de segurança do mundo real. O blockout deve ser iterado com a câmera final, colisões e navegação antes do detalhamento artístico.

| Área | Função espacial e lúdica |
|---|---|
| Estrada e aproximação | Introdução, vista da mansão, descoberta da van, escolhas iniciais |
| Exterior da propriedade | Jardim, vegetação, percurso de exploração, contraste luz/sombra |
| Guarita e chegada | Primeiro diálogo, validação da oportunidade da pizza |
| Térreo social | Hall, sala de estar, jantar, biblioteca, circulação de convidados |
| Térreo de serviço | Cozinha, lavanderia/apoio, circulação de funcionários e entrega |
| Área externa de lazer | Piscina, churrasqueira, varanda, quadra opcional, socialização |
| Pavimento superior | Corredor, escritório, suíte, quartos, sacada; investigação e privacidade |
| Subsolo | Adega, depósito e espaços técnicos; resgate de Rafael, mudança de atmosfera |
| Garagem e edícula | Apoio à residência e continuidade do cenário; personagens e ambientação |
| Saída | Ponto narrativo de extração e conclusão, sem exigir veículos dirigíveis |

### 4.2 Arquitetura e escala

A propriedade tem dois pavimentos, um subsolo parcial e espaços externos. Prefira uma residência modernista/contemporânea de luxo com volumes horizontais, grandes janelas, varandas, materiais naturais, interiores modernos e paisagismo exuberante. A arquitetura pode combinar influência modernista brasileira com escolhas contemporâneas.

Use metros como unidade lógica (1 unidade Godot ≈ 1 m). Protagonista com cerca de 1,78 m; portas residenciais em torno de 2,10–2,30 m de altura; ambientes com pé-direito adequado e hall com pé-direito duplo. Adapte largura de circulação, escadas e áreas interativas à câmera e ao capsule collider, mantendo escala humana crível. As dimensões são parâmetros de blockout do jogo, não projeto arquitetônico real. Valide em terceira pessoa antes de fixá-las.

Evite plantas simétricas por conveniência, corredores idênticos, cômodos vazios ou repetição excessiva de assets. Não é obrigatório modelar tudo que existiria em uma mansão real: áreas decorativas podem ser fechadas de maneira legível, e áreas jogáveis devem ter prioridade. Fachada e interiores precisam corresponder espacialmente. Não use teleporte entre pavimentos como solução primária.

### 4.3 Identidade brasileira

- Concreto aparente, madeira ripada, pedras nacionais genéricas, pisos claros e grandes esquadrias.
- Churrasqueira, área gourmet, louças, copos, cafeteira, filtro de água, utensílios e embalagens brasileiras fictícias.
- Piscina, espreguiçadeiras, vegetação tropical/subtropical; araucárias, samambaias e paisagismo compatível com o Sul.
- Carros e utilitários com silhuetas inspiradas no mercado brasileiro, sem necessidade de marca ou logo comercial.
- Placas, interfone, tomadas, calendário, jornais, livros, televisão, obras de arte e letreiros em português brasileiro.
- Funcionários falando de futebol ou assuntos cotidianos; áudio de pássaros, insetos, vento e atividade doméstica.
- Riqueza expressa pelo espaço, mobiliário, iluminação, vista e materiais, sem transformar cada objeto em dourado ou mármore.

A ambientação deve ser reconhecivelmente brasileira mesmo sem bandeiras. A casa deve parecer habitada: livros desalinhados, cadeiras, toalhas, objetos pessoais, materiais de limpeza e atividade cotidiana em quantidades plausíveis.

### 4.4 Layout conceitual por pavimento (não é planta final)

```text
EXTERIOR      estrada / recuo / vista da casa / jardim / lazer
TÉRREO        núcleo social + núcleo de serviço + conexões verticais
PISO SUPERIOR núcleo privado + escritório + sacada
SUBSOLO       adega + apoio + área narrativa de Rafael
```

Construa um diagrama de adjacências próprio do jogo e registre em `docs/LEVEL_DESIGN.md`. Preserve conexões legíveis, diversidade de caminhos e diferenciação dos ambientes. Evite fornecer uma visão isométrica total ao jogador no começo; a descoberta faz parte da proposta.

### 4.5 Composição e orientação

Crie marcos visuais: uma árvore imponente na chegada, uma escultura original no hall, escada de destaque, janela panorâmica, piscina iluminada, quadros e materiais característicos dos setores. Use luz, contraste, cor e sons para comunicar função dos espaços. Evite setas gigantes, marcadores permanentes de NPCs através de paredes e uma sobrecarga de ícones.

No início de cada etapa de produção, fotografe o cenário na altura e perspectiva do personagem. Percorra todas as áreas previstas. Teste portas, desníveis, cantos estreitos, colisões de câmera, navmesh e leitura do ambiente. O cenário não pode ser bonito apenas em uma câmera estática de apresentação.

---

## 5. Direção artística — Cinematic PSX

### 5.1 Conceito visual

A geometria lembra jogos 3D do final dos anos 1990/início dos 2000, mas a iluminação não está limitada à tecnologia da época. O contraste deliberado entre superfícies retrô e atmosfera moderna é o diferencial. Busque beleza cinematográfica, não fidelidade a defeitos de hardware do PS1.

**Não confundir:** não é voxel, Minecraft, toy low-poly, flat design genérico, personagem de blocos, pixel art 2D nem um filtro PSX aplicado a assets AAA. É um mundo 3D de baixa complexidade geométrica, proporções realistas, silhuetas fortes e texturas autorais.

| Elemento | Direção |
|---|---|
| Geometria | Low-poly intencional; superfícies planas, quinas e volumes reconhecíveis |
| Personagens | Proporções humanas realistas, rostos simplificados, roupas e silhuetas distintas |
| Texturas | Resolução baixa, geralmente 64–256 px por material/objeto; 512 px ou atlas quando justificado |
| Amostragem | Nearest quando apropriado, mipmaps/anisotropia ajustados para reduzir cintilação; não sacrificar leitura |
| Iluminação | Moderna, cinematográfica, luz direcional e luminárias locais |
| Sombras | Dinâmicas, suaves onde adequado, estáveis em movimento |
| Volumetria | Raios solares visíveis, especialmente por janelas; neblina localizada e discreta |
| Materiais | Madeira, concreto, pedra, metal, tecido, vidro; acabamento retrô com resposta à luz coerente |
| Reflexos | Seletivos, principalmente água, vidro e superfícies de destaque |
| Animação | Fluida, legível, física estilizada e movimentos humanos convincentes |
| Resolução | UI nativa; resolução 3D configurável e efeito pixel opcional |
| Vertex jitter/affine mapping | Opcionais, sutis, desativáveis; não comprometer estabilidade visual |
| Câmera | Terceira pessoa sobre o ombro, perspectiva natural e colisão funcional |

Não imponha todos os efeitos PSX simultaneamente. Se o dithering, jitter ou textura affine dificultar a leitura, reduza ou retire. Prefira texturas e geometria retrô como base, não uma camada pesada de pós-processamento.

### 5.2 Paleta e atmosfera

- Exterior inicial: dourado de fim de tarde, vegetação verde profunda, sombras alongadas e asfalto dessaturado.
- Interior social: âmbar, madeira, creme, concreto, luz de luminárias e contraste com céu externo.
- Escritório: madeira escura, reflexos discretos, recortes de luz, detalhes de status.
- Subsolo: contraste frio/quente mais pronunciado, luzes contidas, leitura clara apesar da tensão.
- Anoitecer: exterior azulado, luminárias douradas, piscina azul/verde, janelas como fontes de brilho.

A transição do entardecer para a noite deve ser suave e não alterar arbitrariamente a jogabilidade. Na primeira versão, aceite momentos de iluminação controlados por progresso narrativo ou uma interpolação lenta e limitada. Evite implementar um ciclo solar completo antes de garantir o aspecto de cada cena.

### 5.3 Iluminação: requisito de destaque

Use Forward+ para a versão principal. Configure `WorldEnvironment`, exposição/tone mapping, céu, luz direcional e luzes locais. Estude composição antes de aumentar intensidade ou habilitar todo efeito disponível.

- **God rays:** `FogVolume` e volumetric fog, luz solar e interação com sombras. Crie ao menos um ambiente em que os feixes atravessem uma janela de forma nítida, volumétrica e estável quando o jogador se move. Evite névoa uniforme que lave a cena. A volumetria nativa requer Forward+ [R1].
- **Sombras:** recortes de esquadrias no piso, personagens em movimento, vegetação e móveis. Elimine acne, vazamento e clipping visíveis dentro do orçamento de desempenho.
- **Iluminação indireta:** compare lightmaps/LightmapGI com SDFGI/VoxelGI ou soluções apropriadas à versão e hardware; não ative todos indiscriminadamente. Para ambientes fixos, bake pode ser melhor. Use ReflectionProbe quando adequado.
- **SSAO/SSIL:** contato visual entre objetos, sem contornos escuros artificiais.
- **Glow, exposição e color grading:** acabamento sutil; janelas e luminárias brilhantes sem estourar toda a imagem.
- **Partículas:** poeira nas zonas iluminadas, discretamente. Efeitos não devem atravessar paredes de maneira evidente.
- **Água:** piscina com shader simples, reflexos estilizados e movimento lento; não gastar o orçamento em simulação física realista.

Crie presets de qualidade. Caso GPU/renderização Forward+ não estejam disponíveis no ambiente do agente, mantenha o projeto principal configurado para Forward+ e crie fallback explícito para testes, com feixes estilizados se necessário. Não apresente fallback como volumetria nativa validada. Não altere silenciosamente a engine.

### 5.4 Assets e pipeline de modelagem

Priorize assets originais, low-poly, reutilizáveis e consistentes. O agente pode usar Blender em background com Python, Blender MCP se realmente disponível, glTF/GLB e ferramentas nativas do Godot. Não dependa de trabalho manual no editor para cada objeto.

- Crie módulos de paredes, pisos, esquadrias e mobiliário; varie composição e acabamento para impedir aspecto de kit repetido.
- Modele peças-chave autorais: van Forno do Nono, caixas de pizza, protagonista, guarda, mobiliário brasileiro, escultura e escritório.
- Use UVs e texturas coerentes, normal/smoothing apropriados. Geometria low-poly não deve ter buracos, z-fighting ou iluminação quebrada.
- Rig humanoide consistente; crie animações ou use recursos licenciados e compatíveis. Garanta pés no chão, mãos sem deformação exagerada, movimento sem deslizamento excessivo.
- Variações de roupas por meshes/materials; disfarce muda aparência visível e estado lógico juntos.
- Evite assets de terceiros incompatíveis entre si. Registre URL, autor, licença, versão e alterações em `THIRD_PARTY_ASSETS.md`. Se licença não estiver clara, não incorpore. Não use logos, modelos ou áudio extraído de jogos comerciais.
- Preserve arquivos-fonte e scripts de geração dos assets importantes; não entregue somente meshes binárias sem origem.

Metas iniciais ajustáveis: personagens principais em poucos milhares de triângulos (por exemplo, 800–3.000), objetos pequenos de dezenas a centenas, móveis/veículos com geometria suficiente para a silhueta. Não sacrificar identidade ou animação para atingir uma contagem arbitrária. Use instancing/MultiMesh para repetição, LOD quando necessário e texturas em atlas onde fizer sentido. Meça antes de otimizar.

### 5.5 Cenas obrigatórias para revisão visual

Capture em 1920×1080 (ou resolução disponível, declarada), sem overlay de debug, a partir do jogo real:

1. Estrada ao entardecer com personagem e mansão ao fundo.
2. Guarita com seguranças e silhueta do protagonista.
3. Van de pizza e ambiente brasileiro.
4. Hall/sala mobiliada com raios de sol atravessando a janela e sombra da esquadria.
5. Close em um personagem com material, textura e iluminação final.
6. Escritório em luz cinematográfica.
7. Subsolo com contraste e visibilidade adequada.
8. Piscina/jardim no início da noite.
9. Diálogo em gameplay com UI final.

Na primeira vertical slice, 1–5 e 9 já são exigidos quando houver renderização disponível. Cada screenshot precisa representar uma cena realmente navegável. Use sequências curtas de frames se o efeito em movimento for importante. Não fabrique imagens nem use concept art como evidência de execução.

---

## 6. Gameplay sistêmico

### 6.1 Controles iniciais (proposta)

| Input | Ação |
|---|---|
| WASD | Movimento relativo à câmera |
| Mouse | Orbitar/olhar |
| Shift | Correr |
| Ctrl ou C | Agachar (configurável) |
| E | Interagir/conversar |
| Mouse direito | Mirar, se combate habilitado |
| Mouse esquerdo | Ação/ataque no estado apropriado |
| R | Recarregar, se aplicável |
| Tab | Diário de missão e pistas |
| Esc | Pausa/menu |

Evite conflitos entre UI e combate: clique em diálogo não aciona arma. Bloqueie ou redirecione input conforme modo, restitua mouse capture ao sair, e não acumule comandos após pause. Adicione sensibilidade de mouse, opções de volume, qualidade gráfica e inversão do eixo Y. Controle por gamepad é opcional após o teclado/mouse funcionar.

### 6.2 Movimentação e câmera

Use `CharacterBody3D`, aceleração e desaceleração, gravidade, escadas e rampas confiáveis, controle de direção baseado em câmera, animações idle/walk/run/crouch e transições. Utilize `SpringArm3D` ou solução equivalente com colisão e interpolação. Câmera sobre o ombro com distância/FOV ajustáveis, não muito próxima a ponto de ocultar o ambiente. Não permita atravessar paredes ou portas. Estabilidade de frame e responsividade são mais importantes que movimentos cinematográficos exagerados.

### 6.3 Interação contextual

Interface única de interação com prompt discreto (E — Conversar, E — Examinar, E — Entregar, etc.). Priorize um objeto ou NPC visível, com alcance lógico e feedback. Use interface comum para interações (`can_interact`, `get_prompt`, `interact`, nomes ilustrativos), sem duplicar código por cena. Pistas registradas uma vez; diálogo e inventário reconhecem estado atual. Interações inválidas devem retornar feedback claro, não quebrar a quest.

### 6.4 Sistema de disfarces e acesso

Estados iniciais: roupa civil, entregador, convidado (identidade narrativa), funcionário, segurança. Implemente civil + entregador primeiro; demais conforme milestones. Identidade e permissões devem ser dados, não várias condicionais desconexas por NPC. Use tags, resources e IDs estáveis.

Cada zona tem política de acesso por papel e autorização de quest: `ALLOWED`, `QUESTIONABLE`, `RESTRICTED`. A política deve ser coerente com a ficção, mas deliberadamente abstrata. As regras abaixo são parâmetros do jogo, não protocolos de segurança reais.

| Zona de jogo | Entregador | Convidado | Funcionário | Segurança |
|---|---|---|---|---|
| Recepção/entrada | Permitido após autorização | Permitido após autorização | Permitido | Permitido |
| Área de serviço | Permitido durante entrega | Questionável | Permitido | Permitido |
| Salão social | Questionável | Permitido | Permitido | Permitido |
| Lazer | Restrito | Permitido | Permitido | Permitido |
| Área privada | Restrito | Questionável | Questionável | Permitido |
| Escritório | Restrito | Restrito | Restrito | Questionável |
| Área narrativa reservada | Restrito | Restrito | Restrito | Questionável |

Uma autorização de diálogo é escopo/tempo de gameplay, não acesso permanente global. Mostre ao jogador uma indicação sutil de zona restrita quando necessário. Se trocar roupa, atualize mesh, tags e reações. Não apague suspeita ou hostilidade automaticamente pela troca. Não exija simulação de credenciais reais ou cópia de equipamentos de controle de acesso.

### 6.5 Conversas e lábia contextual

O sistema de diálogo é um pilar, não um menu cosmético. Dados de diálogos devem suportar nós, falas, opções, condições, efeitos e próxima transição; opções desbloqueadas por pista podem ficar ocultas ou identificadas como novas. Adote escolha determinística baseada em condições narrativas, em vez de aleatoriedade opaca. Use câmera contextual discreta, mantendo sensação de jogo 3D.

**Exemplo de lógica abstrata:**

```text
contexto = papel_atual + zona_de_jogo + flags_de_pistas + estado_do_NPC + estado_da_missão
opções_visíveis = diálogo.filtrar_por_condições(contexto)
resultado = opção_escolhida.aplicar_efeitos(contexto)
resultados possíveis: autorização narrativa / advertência / recuo / suspeita / hostilidade
```

A autorização só é válida para os contextos explicitamente definidos pelo designer. Uma opção adequada pode resolver uma abordagem em zona questionável; uma interação num setor narrativo altamente restrito pode apenas oferecer recuo. Não construa um sistema universal de blefe para qualquer situação. Evite skill checks baseados apenas em um atributo de carisma. O jogador deve compreender por que a resposta teve consequência, sem necessariamente ver todos os números.

Exemplo em diálogo de abordagem: “Ô, amigo. O que você está fazendo aqui?” Opções: resposta neutra, opção de contexto descoberta, pedir desculpa e voltar, encerrar. Resultados variam pela zona e pelo estado do NPC. O jogador que aceita uma advertência tem chance de recuperar o fluxo, enquanto insistência muda a situação.

Interrompa ou encerre diálogos se personagem/NPC entrar em condição incompatível; não congele o mundo inteiro por padrão. NPCs em combate ou com identidade já comprometida não iniciam diálogo civil comum. Permita conversas ambientais sem efeito de quest: futebol, trabalho, jantar e pequenos comentários.

### 6.6 Percepção e estados dos NPCs

Implemente uma FSM legível, com estado individual separado do estado da missão. Use `NavigationAgent3D` e percepção de jogo baseada em volumes/raycast, intervalos de verificação e tags. Não presuma que o Godot entrega uma IA de stealth pronta. O objetivo é comportamento legível e consistente, não reproduzir procedimentos policiais ou privados reais.

```text
ROTINA → SUSPEITA → ABORDAGEM → DESFECHO
                         ├─ diálogo válido → rotina/autorização
                         ├─ recuo → advertência/resolução
                         └─ condição hostil → identidade comprometida
```

A percepção não deve atravessar obstáculos opacos nem reagir a entidades fora de contexto. Um guarda reconhecer o jogador não significa automaticamente que todos os NPCs reconhecem. O estado global pode progredir por eventos ficcionais explícitos, com feedback. Use temporizadores e limiares calibráveis em resources; não hardcode cada guarda. O jogador deve poder cometer pequenos erros e continuar. Evite estados irreversíveis por uma única interação ambígua.

Estado global proposto: `NORMAL`, `SUSPICIOUS`, `ALERT`, `LOCKDOWN`. Lockdown é uma variante dramática opcional, não falha obrigatória. Toda rota essencial precisa continuar possível por alguma transição do jogo; não deixe o usuário preso por uma flag. Não implemente alarme automático por completar um dos objetivos.

### 6.7 Rotinas, vida ambiental e ação

NPCs seguem uma lista de atividades narrativas: caminhar entre pontos de interesse, parar, conversar, sentar, cozinhar (animação simples), olhar o ambiente e reagir ao jogador. Use pontos definidos por dados, não sequências frágeis de coordenadas em scripts. Evite colisões/engarrafamento; caminhos devem se recuperar ou escolher uma atividade alternativa se bloqueados. Desempenho: escalone atualização de percepção e rotina sem prejudicar a consistência perto do jogador.

O combate é secundário à infiltração na primeira entrega. Se implementado, faça um sistema ficcional de ação em terceira pessoa, legível, estilizado, com animação, HUD mínimo, feedback audiovisual, saúde e reinício. Não modele em detalhe armas reais, técnicas táticas ou métodos de eliminação do mundo real. O objetivo de Augusto precisa funcionar em gameplay, não ser completado por um cheat ou um botão de debug acessível na partida normal. Não exija matar NPCs secundários. Sem gore explícito. Preserve agência quando a abordagem social falha.

### 6.8 Diário, inventário e objetivos

Inventário pequeno com itens relevantes da missão; não criar loot RPG sem propósito. Diário mostra pistas descobertas, objetivos ativos/concluídos e informações de personagens. Não revela oportunidades não descobertas. Um item/flag de quest deve ser persistente e idempotente.

Após a infiltração, o jogador pode completar os objetivos em qualquer ordem, incluindo as seis permutações possíveis. Estado mínimo:

```text
mission_started, property_entered, pizza_clue_heard,
pizza_opportunity_discovered, pizza_disguise_equipped,
pizza_delivered, evidence_acquired, target_eliminated,
rafael_state = CAPTIVE | WAITING | FOLLOWING | EXTRACTED,
mission_completed
```

Use IDs estáveis para NPCs, pistas, objetivos, diálogos e itens. `mission_completed` só é verdadeiro se Rafael for extraído e as provas/alvo estiverem resolvidos. Não perca oportunidade permanente quando um NPC fica indisponível sem fornecer alternativa para os objetivos principais. Defina explicitamente falhas reais do jogo (por exemplo, morte do protagonista) e ofereça reinício/checkpoint.

### 6.9 Save e avaliação final

Salve pelo menos em checkpoints significativos e ofereça reiniciar a missão. Salvar/carregar preserva flags, inventário, roupa, estados dos NPCs relevantes, posição válida, objetivos e progresso do informante. Use dados serializáveis e versão de schema; não salve referências diretas a nós. Se salvar durante diálogo/combate for complexo, bloqueie com feedback explícito. Valide idempotência de eventos após load.

Tela de conclusão: objetivos 3/3, tempo, informante extraído, provas, alvo, alarmes globais, NPCs secundários afetados, diálogos resolvidos e oportunidades descobertas. Classificações propostas: Fantasma, Diplomata, Ator, Investigador, Improvisador. Defina regras transparentes e determinísticas; nenhum estilo único precisa ser o correto. A tela deve refletir métricas reais, não valores fictícios fixos.

---
## 7. Interface, áudio e apresentação

UI nativa em Godot `Control`, com estilo thriller discreto: fundo grafite, texto marfim, acento âmbar/oliva, tipografia condensada para títulos e fonte legível para textos. Não imite literalmente a interface de Hitman e não faça um dashboard web. A identidade visual do menu deve combinar com o jogo.

- Menu principal: ÁLIBI, Operação Casa de Vidro, Jogar/Continuar, Configurações, Sair. Utilize uma câmera em cena real ou composição original como fundo.
- HUD: objetivo atual, interação, feedback de suspeita, indicação de zona quando pertinente, estado do informante; elementos de combate só quando necessários.
- Diálogo: nome do NPC, legenda e opções selecionáveis por mouse/teclado; opção baseada em informação descoberta recebe indicador discreto. Não deixe UI cobrir a ação ou texto ultrapassar container.
- Diário: objetivos, pistas, itens importantes e progresso; navegação e retorno claros.
- Pause, configurações e resultados com suporte a 16:9, 1080p e 720p; teste escalonamento e legibilidade. Legendas configuráveis, contraste suficiente, opção de reduzir camera shake, jitter e flashes.

Áudio é parte da ambientação: passos com variação de superfície, vozes ou legendas diegéticas, pássaros, vento, cozinha, portas, água e ruído distante. Use `AudioStreamPlayer3D` para fontes ambientais, mix buses (master, música, SFX, diálogo) e variação de intensidade conforme contexto. Trilha original ou licenciada, suspense contido, sem músicas comerciais não autorizadas. Priorize som de interação e reação dos NPCs; a ausência de dublagem não impede um protótipo bom, mas os diálogos precisam ser legíveis e naturais.

---

## 8. Stack e ambiente de desenvolvimento

### 8.1 Escolha tecnológica

Godot 4 estável + Forward+ + GDScript é a decisão atual. O projeto é desktop e não precisa rodar no navegador. A edição textual de `.gd`, `.tscn`, `.tres` e `.gdshader`, aliada à CLI, permite trabalho agêntico sem dependência constante de cliques. Godot oferece física, animação, navegação e volumetria, reduzindo a necessidade de integrar bibliotecas separadas.

Não existe benchmark confirmado de custo de tokens do Astra Persistent para este projeto. A escolha é técnica, não uma promessa de economia medida. Confirme o suporte a GPU, execução gráfica e MCP no ambiente real antes de investir horas em efeitos gráficos. Caso a validação seja impossível, continue lógica e assets em paralelo e registre o bloqueio; não migre para outra engine sem autorização.

| Tecnologia | Responsabilidade |
|---|---|
| Godot 4 (estável, versão fixada no projeto) | Engine, cenas, física, navegação, iluminação e UI |
| GDScript | Código de gameplay e testes |
| Forward+ | Renderização de referência e volumetria |
| Blender + Python | Modelagem, rigs, UV, exportação e geração procedural |
| GLB/glTF | Importação de modelos e animações |
| Godot shaders | Estética retrô, materiais e efeitos customizados quando necessário |
| NPGameDev Godot MCP Toolkit | Inspeção de editor/runtime, execução e validação visual |
| CLI Godot + scripts de teste | Verificação automatizada, smoke tests e exportação |
| Git | Versionamento e checkpoints de desenvolvimento |

### 8.2 Preflight técnico obrigatório

Registre em `docs/PROGRESS.md`: SO, versão exata do Godot, caminho do executável, renderizador, GPU detectada, versão do Blender, Node.js, MCP disponível, suporte de captura visual, template de exportação e caminho do projeto. Se algum comando não existir, tente a alternativa permitida. Não assuma que MCP local do usuário está acessível a uma sessão remota.

Valide primeiro uma cena mínima com CharacterBody3D, câmera, luz, sombras, material e FogVolume. Execute de forma gráfica e capture uma imagem. Teste também um script headless. Se o ambiente só tiver modo headless, ele serve para lógica, não para validar god rays ou qualidade visual. [R1, R2]

### 8.3 MCP recomendado — NPGameDev Godot MCP Toolkit

O toolkit é um addon para Godot com servidor npm separado; ambos precisam estar configurados para o fluxo MCP. A documentação consultada descreve suporte a Godot 4.2+, Node.js 22+ e operações agrupadas de edição e execução. Confirme requisitos e versões do release instalado, bem como a capacidade do cliente Astra de iniciar servidores MCP. [R3–R6]

Links:

- Addon: https://github.com/NPGameDev/godot-mcp-toolkit
- Servidor: https://github.com/NPGameDev/godot-mcp-server
- Clientes MCP: https://github.com/NPGameDev/godot-mcp-server/blob/main/docs/mcp-clients.md
- Eficiência de contexto: https://github.com/NPGameDev/godot-mcp-server/blob/main/docs/token-efficiency.md
- Skill complementar: https://github.com/NPGameDev/godot-mcp-toolkit/tree/main/addons/godot_mcp_toolkit/CompanionSkills/godot-mcp-toolkit

Instalação sugerida: instalar addon via Asset Library/Asset Store conforme versão do Godot ou release oficial; ativar em Project Settings → Plugins; garantir que o servidor npm e o plugin estejam conectados conforme documentação. Para cliente MCP que aceite `mcpServers` via JSON, exemplo genérico (não é configuração Astra verificada):

```json
{
  "mcpServers": {
    "godot-mcp-toolkit": {
      "command": "npx",
      "args": ["-y", "@npgamedev/godot-mcp-server"]
    }
  }
}
```

No Windows, se o cliente não resolver `npx`, pode ser necessário executar através de `cmd /c npx` segundo a documentação do cliente. Prefira fixar uma versão após confirmar compatibilidade em vez de baixar uma versão diferente em toda sessão. Não copie a configuração literalmente sem checar o esquema do ambiente. Não exponha endpoints do addon fora da máquina/rede autorizada.

Use MCP para inspeção de árvore de cena e runtime, execução/pausa, entrada de teste, screenshots, operações que dependam do editor e depuração. Nomes e disponibilidade de ferramentas variam com a versão: descubra capacidades reais e consulte a documentação antes de chamar. Se MCP não existir, use CLI, scripts de geração e execução/captura gráfica por ferramentas disponíveis. O jogo não deve depender de MCP no runtime da build final.

### 8.4 Eficiência de tokens e contexto

- Leia arquivos do projeto diretamente e edite por patch; não consulte o editor para cada propriedade textual.
- Use MCP seletivamente; carregue grupos de ferramentas necessários, não todos simultaneamente. A documentação do toolkit inclui métricas do custo de registro das ferramentas e orientações sobre uso econômico [R5, R6]. Esses números não equivalem a tokens totais do projeto.
- Agrupe operações coerentes e filtre saída. Não despeje árvore inteira de cena, logs gigantes ou centenas de screenshots em cada ciclo.
- Reutilize cenas, recursos e scripts. Prefira funções parametrizadas e geração procedural reproducível a milhares de linhas repetidas.
- Mantenha `PROGRESS.md` compacto, com estado, próximos passos, decisões e referências de evidências. Após compactação de contexto, leia esse arquivo, o master brief e apenas os módulos pertinentes.
- Use testes determinísticos para validar regressões; reserve inspeção visual para mudanças relevantes. Não execute testes repetidos idênticos sem alteração.
- Se o ambiente fornecer métricas, registre tokens/tempo por milestone; se não, não invente números. Não sacrifique qualidade central apenas para minimizar tokens.

### 8.5 Comandos de referência

Adapte `godot` ao executável instalado e a sintaxe ao SO. Não presuma que todos os comandos foram executados.

```bash
# Identificar versão
godot --version
# Importar e verificar o projeto em ambiente sem interface
godot --headless --path . --editor --import
# Smoke test de inicialização (ajustar conforme versão e cena)
godot --headless --path . --quit-after 120
# Rodar visualmente
godot --path .
# Exportar após configurar preset e instalar templates
godot --headless --path . --export-release "Windows Desktop" builds/Alibi.exe
```

Crie testes de lógica usando runner próprio ou framework de testes apropriado e compatível; fixe dependências. Capture screenshots por MCP, ferramenta gráfica ou função de debug do jogo executando em janela real. Movie Maker pode ajudar com sequências offline; não substitui testes de input e gameplay. [R2]

---

## 9. Arquitetura do projeto

Estrutura sugerida; adapte a convenções do repositório existente. Não crie diretórios vazios apenas para cumprir organograma.

```text
ProjectAlibi/
├── project.godot
├── AGENTS.md
├── README.md
├── THIRD_PARTY_ASSETS.md
├── docs/
│   ├── MASTER_BRIEF.md
│   ├── PROGRESS.md
│   ├── DECISIONS.md
│   ├── LEVEL_DESIGN.md
│   ├── ART_DIRECTION.md
│   └── TEST_REPORT.md
├── scenes/
│   ├── main/
│   ├── missions/casa_de_vidro/
│   ├── environments/
│   ├── characters/
│   ├── props/
│   └── ui/
├── scripts/
│   ├── core/
│   ├── player/
│   ├── npc/
│   ├── dialogue/
│   ├── missions/
│   ├── interaction/
│   ├── access/
│   ├── combat/
│   └── ui/
├── data/
│   ├── dialogues/
│   ├── missions/
│   ├── npc_profiles/
│   ├── access_policies/
│   └── items/
├── assets/
│   ├── models/
│   ├── textures/
│   ├── materials/
│   ├── animations/
│   ├── audio/
│   └── fonts/
├── shaders/
├── tools/                 # scripts de modelagem/geração e QA
├── tests/
├── screenshots/           # evidências selecionadas
└── builds/                # exportações, normalmente fora do Git
```

### 9.1 Divisão de responsabilidades

| Módulo | Papel e limites |
|---|---|
| GameSession | Ciclo de partida, pausa, início, reset, carregamento |
| MissionState | Flags e transições centrais; única fonte de verdade da missão |
| QuestManager | Objetivos derivados de eventos de missão, progresso e UI |
| PlayerController | Movimento, câmera, input e estados de controle |
| InteractionComponent | Seleção e execução de interações no mundo |
| DialogueRunner | Condições, opções, execução de efeitos e UI |
| KnowledgeStore | Pistas descobertas e fatos usados em diálogos |
| Inventory / Identity | Itens de quest, disfarce, visual e tags |
| AccessPolicy / AccessZone | Regras e autorizações contextuais por dados |
| NPCBrain | FSM individual, rotina, percepção e abordagem |
| MissionDirector | Eventos de fase e estado global de alerta |
| CompanionController | Follow/wait e estado de Rafael |
| ActionSystem | Ação e feedback de combate estilizado |
| SaveService | Serialização versionada e restauração |
| ResultsTracker | Métricas e avaliação de partida |
| AudioManager / UI | Apresentação e configurações, sem duplicar lógica de missão |

Nomes são sugestões, não exigência de classes exatas. Use composição e signals; evite um singleton gigante ou uma quest com todas as condicionais duplicadas. Autoloads só para serviços verdadeiramente globais. Não guarde todos os dados de uma partida em Resources compartilhados que possam vazar estado entre instâncias.

### 9.2 Dados e eventos

Defina tipos/IDs estáveis; `StringName`/Resources tipados podem ser úteis. Dialogues data-driven, com IDs de nós, NPC, texto, conditions, effects e next node. Não avalie código arbitrário vindo de arquivos de diálogo. Efeitos são operações conhecidas e validadas. Eventos exemplificativos: `clue_discovered`, `identity_changed`, `access_granted`, `npc_state_changed`, `objective_completed`, `alert_changed`, `companion_state_changed`, `mission_completed`.

Transições importantes devem ser idempotentes; quest e UI escutam o estado em vez de mutá-lo independentemente. Use assertions e logs de debug úteis. Ao recarregar, restaure primeiro estado e depois atualize entidades visuais/IA. Teste cenários de eventos repetidos e em ordem diferente.

### 9.3 Depuração e observabilidade

Crie ferramentas de debug opcionais em build de desenvolvimento: visualização de navmesh e zonas, estado de NPC selecionado, flags de missão, replay de input/test harness, presets de iluminação para comparação. Permita iniciar cenas de teste isoladas por argumentos/configuração de desenvolvimento. Não disponibilize atalhos de conclusão ou invencibilidade na build normal. Use logs curtos com IDs para investigar regressões.

---

## 10. Estratégia de implementação em modo Persistent

Não tente produzir a mansão inteira e todos os sistemas de uma vez. Trabalhe em entregas jogáveis. O objetivo final é a missão completa, mas a qualidade da fundação deve preceder o crescimento de escopo.

### Milestone 0 — Ambiente e prova técnica

- [ ] Inspecionar projeto, Git e dependências, registrar versões e capacidades.
- [ ] Criar projeto Forward+ e prova mínima de renderização, física e navegação.
- [ ] Verificar MCP ou fallback; executar projeto e teste headless.
- [ ] Confirmar screenshot real quando possível; registrar limitações de GPU.
- [ ] Criar README, AGENTS.md, PROGRESS.md e copiar este brief para docs.

**Saída:** execução reproduzível e decisão fundamentada sobre capacidades do ambiente. Não confundir renderização headless com validação artística.

### Milestone 1 — Vertical slice artística e interativa

- [ ] Estrada, guarita, van, trecho exterior e uma sala mobiliada com janela.
- [ ] Protagonista original em terceira pessoa, colisões, câmera e animações básicas.
- [ ] Pelo menos um guarda animado e um NPC interativo.
- [ ] Materiais retrô, sombras dinâmicas, god rays, poeira discreta e composição visual.
- [ ] Passagem exterior/interior e interação de diálogo.
- [ ] Screenshots de referência e revisão de pelo menos dois passes visuais quando disponível.

**Saída:** uma pequena experiência que já se parece com o jogo final, não um blockout cru. Corrigir problemas de escala, sombras e câmera antes de ampliar a área.

### Milestone 2 — Infiltração e lábia

- [ ] Diálogo da guarita sobre pizza e descoberta de pista.
- [ ] Van, Juninho, uniforme e item de entrega, diálogo contextual e permissão limitada.
- [ ] Pelo menos uma rota alternativa jogável.
- [ ] Estados de suspeita individual, abordagem, recuo e consequência narrativa.
- [ ] Zonas de acesso e reação coerente dos NPCs.
- [ ] Diário e UI funcional de escolhas.

**Saída:** jogador começa fora e consegue entrar por caminhos distintos; a pista altera uma conversa real. Ser visto em contexto questionável não produz combate instantâneo obrigatório.

### Milestone 3 — Mansão e objetivos paralelos

- [ ] Blockout validado do térreo, piso superior, subsolo e áreas externas essenciais.
- [ ] Integração de navmesh, portas e transições verticais.
- [ ] Objetivos independentes: Rafael, arquivos, Augusto, com estados persistentes.
- [ ] Follow/wait e extração; diálogos que reconhecem a ordem dos eventos.
- [ ] Estado de alerta e ação básica; pelo menos três abordagens iniciais no produto completo.
- [ ] Conclusão, tela de avaliação, restart e checkpoints.

**Saída:** primeira missão completa do início ao fim, inclusive ao mudar a ordem dos objetivos.

### Milestone 4 — Arte, conteúdo e polimento

- [ ] Substituir placeholders restantes nas áreas principais por assets coerentes e autorais.
- [ ] Expandir rotinas e NPCs úteis, diálogos ambientais e oportunidades alternativas.
- [ ] Identidade brasileira nos detalhes, sinalização, mobiliário, som e paisagismo.
- [ ] Finalizar UI, menus, áudio, iluminação, transição entardecer/noite e animações.
- [ ] Otimizar iluminação, malhas, texturas, draw calls, NPCs e streaming apenas conforme necessidade medida.
- [ ] Implementar opções de acessibilidade e qualidade gráfica.

**Saída:** apresentação coesa, sem dependência de cenas estáticas ou assets genéricos que descaracterizem o estilo.

### Milestone 5 — QA, entrega e exportação

- [ ] Rodar bateria de testes; corrigir regressões, softlocks e erros de runtime.
- [ ] Playtest com cada rota essencial e múltiplas ordens de objetivos.
- [ ] Validar checkpoints, restart, pause, menus e resolução.
- [ ] Capturas finais e relatório de desempenho com hardware/resolução/preset reais.
- [ ] Exportar Windows quando templates e ambiente permitirem; testar build, não apenas editor.
- [ ] README com passos para rodar; créditos e licenças; relatório de limitações e decisões.

**Saída:** projeto pronto para o usuário abrir e jogar. Se exportação não for possível, entregue projeto executável pela engine e explique o que falta para exportar.

### Escopo pós-MVP (não iniciar antes do núcleo)

Perseguição dirigível, combate avançado, bullet time, finalizações cinematográficas, cobertura dedicada, dezenas de disfarces, dublagem completa, missões adicionais, gamepad e editor de missões. São possibilidades futuras, não justificativas para atrasar a primeira entrega. Não use Narrative Pro 2 ou plugins de gameplay proprietários como dependência.

---

## 11. Critérios de aceitação e testes

Crie testes de lógica e integração antes de declarar um milestone concluído. Use estado determinístico e fixtures de jogo. Registre resultados em `docs/TEST_REPORT.md` com data, commit, comando, resultado real e evidência quando apropriada.

| ID | Caso | Resultado esperado |
|---|---|---|
| ENV-01 | Abrir projeto e iniciar jogo | Cena correta, sem erros fatais |
| ENV-02 | Executar validação headless | Scripts e lógica carregam; não implica renderização validada |
| VIS-01 | Cena inicial jogável | Estrada, mansão e personagem reconhecíveis; composição retrô coerente |
| VIS-02 | Sala com janela | Feixes volumétricos visíveis em Forward+ e sombras de esquadrias/objetos |
| VIS-03 | Câmera em movimento | Sem clipping grave, flicker excessivo ou salto de exposição |
| VIS-04 | Trocar disfarce | Mesh/aparência e estado de identidade sincronizados |
| CTRL-01 | Caminhar, correr, agachar | Resposta correta; sem atravessar geometria |
| CTRL-02 | Interagir, abrir diálogo e sair | Input/câmera restaurados; sem ação de combate acidental |
| PIZ-01 | Ouvir guardas antes da van | Pista registrada, opção especial desbloqueada |
| PIZ-02 | Encontrar van primeiro | Oportunidade disponível; opção de pista não aparece indevidamente |
| PIZ-03 | Obter uniforme e entregar | Autorização narrativa válida apenas no contexto previsto |
| PIZ-04 | Tentar sem requisitos | NPC recusa/permite recuo; não há acesso mágico |
| SOC-01 | Conversar em área permitida | Diálogo comum, ausência de hostilidade sem motivo |
| SOC-02 | Ser visto em zona questionável | Guarda aborda, oferece respostas contextuais |
| SOC-03 | Resolver abordagem com diálogo | Estado da conversa e NPC atualizados corretamente |
| SOC-04 | Aceitar advertência | Chance de recuar sem escalada automática |
| SOC-05 | Repetir escolha inválida | Consequência de jogo coerente, sem loop de diálogo infinito |
| SOC-06 | Zona narrativa restrita | Disfarce comum não oferece permissão universal |
| SOC-07 | Guarda desconfiado | Estado individual não é replicado magicamente para todos |
| ALT-01 | Rota social sem pizza | Infiltração possível conforme ramo narrativo |
| ALT-02 | Rota de exploração/stealth | Infiltração possível sem diálogo obrigatório da pizza |
| NPC-01 | Rotina durante exploração | NPCs se movimentam, não ficam presos sistematicamente |
| NPC-02 | Obstrução e desníveis | Navegação recupera ou escolhe alternativa válida |
| QST-01 | Obter arquivos antes de Rafael | Rafael reconhece o progresso; estado íntegro |
| QST-02 | Rafael antes dos arquivos | Informação de quest disponibilizada |
| QST-03 | Augusto resolvido primeiro | Demais objetivos continuam disponíveis |
| QST-04 | Seis ordens dos objetivos | Todas concluem logicamente, sem softlock |
| QST-05 | Evento repetido | Não duplica objetivo, recompensa ou diálogo crítico |
| EXT-01 | Chegar à saída cedo | UI informa pendências, partida continua |
| EXT-02 | Três objetivos e Rafael junto | Conclusão e resultados consistentes |
| EXT-03 | Rafael espera | Jogador retoma acompanhamento e extrai depois |
| ALT-03 | Alerta/ação | Partida permanece recuperável ou falha por condição explícita |
| SAVE-01 | Save/load de checkpoint | Flags, posição, identidade e NPCs relevantes restaurados |
| SAVE-02 | Reiniciar missão | Estado limpo; nenhuma flag de partida anterior |
| UI-01 | 720p e 1080p | Texto e opções legíveis, sem clipping |
| UI-02 | Pausa e configurações | Volume, mouse e qualidade respondem |
| PERF-01 | Percorrer nível completo | Frame time e FPS reportados; sem travamentos recorrentes |
| BUILD-01 | Rodar exportação Windows | Menu e missão acessíveis; se indisponível, registrar como não executado |

Para QST-04, automatize as seis permutações em teste de estado; faça playtests completos em pelo menos três ordens distintas quando possível. Não use atalhos de debug para afirmar que um caminho de jogador funciona. Teste a jogabilidade real com input simulado ou interação gráfica, além das condições lógicas.

### 11.1 Metas de qualidade e desempenho

Meta inicial proposta: 60 FPS em 1080p no preset alto em hardware desktop compatível com Forward+ (por exemplo, uma GPU da classe RTX 3060), sujeita a medição em equipamento disponível. Não é garantia; reporte FPS médio, percentis ou frame times quando possível e hardware real. Preset baixo deve preservar jogabilidade e estilo, reduzindo sombras, GI e volumetria conforme necessário. Se o ambiente só oferece renderização por software, registre isso sem extrapolar para GPU real.

Gate visual: não aprovar screenshots com objetos flutuando, cômodos vazios em áreas de destaque, aparência voxel, personagens desproporcionais, textura borrada sem intenção, volumetria que parece fumaça uniforme ou exposição que impede leitura. Compare antes/depois de mudanças relevantes de iluminação e arte. Avalie na perspectiva do jogador.

Gate de gameplay: nenhum bloqueio de progresso em rotas essenciais; escolhas de diálogo realmente alteram o estado; informação ouvida tem consequência; objetivo e saída não concluem indevidamente; restart restaura partida limpa.

---

## 12. Protocolo de persistência e relatório

`docs/PROGRESS.md` deve ser curto e atualizado ao fechar etapas. Modelo:

```markdown
# Estado atual
- Milestone / commit:
- Implementado e verificado:
- Testes executados (com resultados):
- Evidências visuais (caminhos):
- Decisões e desvios do brief:
- Limitações / falhas conhecidas:
- Próximos passos concretos:
```

No início de uma nova sessão, leia o brief, PROGRESS.md, decisões e módulos relevantes. Não reinicie o projeto por desconhecer o contexto anterior. Se houver conflito entre estado real e documentação, verifique código/testes e atualize o registro. Não acumule screenshots redundantes, logs grandes, caches `.godot` ou builds no histórico do Git. Mantenha `.gitignore` coerente; preserve assets-fonte e metadados necessários à importação.

### 12.1 Relatório final esperado do agente

1. Resumo do que está realmente jogável.
2. Caminho do projeto, versão da engine, configuração necessária e como iniciar a missão.
3. Caminho da build exportada (se criada), screenshots e vídeo (se criado).
4. Abordagens/objetivos implementados e testes realizados, com evidências.
5. Desempenho medido e hardware utilizado.
6. Limitações, falhas conhecidas, sistemas incompletos e dependências ausentes.
7. Decisões tomadas em relação ao brief, incluindo mudanças de escopo.
8. Commits/branch e próximos passos, sem alegar push ou publicação não realizados.

---

## 13. Referências técnicas verificadas para o setup

As referências abaixo são documentação de partida, consultada em 14/12/2026. Use a documentação correspondente à versão efetivamente instalada, não exemplos de versões incompatíveis. Compatibilidade do Astra Persistent com MCP/GPU não está comprovada por estas fontes.

- [R1] Godot — Volumetric fog and fog volumes: https://docs.godotengine.org/en/stable/tutorials/3d/volumetric_fog.html
- [R2] Godot — Command line tutorial: https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html
- [R3] NPGameDev — Godot MCP Toolkit: https://github.com/NPGameDev/godot-mcp-toolkit
- [R4] NPGameDev — Godot MCP Server: https://github.com/NPGameDev/godot-mcp-server
- [R5] NPGameDev — Token efficiency: https://github.com/NPGameDev/godot-mcp-server/blob/main/docs/token-efficiency.md
- [R6] NPGameDev — Companion workflow skill: https://github.com/NPGameDev/godot-mcp-toolkit/blob/main/addons/godot_mcp_toolkit/CompanionSkills/godot-mcp-toolkit/SKILL.md
- Godot — documentação geral: https://docs.godotengine.org/en/stable/
- Godot — download: https://godotengine.org/download/windows/
- Blender — Python API: https://docs.blender.org/api/current/

---

## 14. Instrução final ao Astra

Comece agora pelo Milestone 0 e progrida de forma autônoma, sem encerrar após a prova técnica ou a primeira screenshot. Seu objetivo é implementar a missão completa, priorizando uma vertical slice de qualidade e expandindo a partir dela. Utilize as ferramentas que realmente estiverem disponíveis, meça resultados e revise o jogo em execução. Se alguma limitação de ambiente for incontornável, entregue o máximo funcional possível e deixe o restante claramente documentado.

Nunca substitua a experiência por uma demonstração técnica genérica. A sensação desejada é a de um thriller brasileiro interativo: uma estrada ao entardecer, uma mansão que esconde algo, uma conversa sobre pizza que parece banal, uma decisão tomada pelo jogador e um mundo que reage a ela. Faça com que a missão recompense curiosidade, atenção, criatividade e improviso.

**ÁLIBI — Operação Casa de Vidro.**
