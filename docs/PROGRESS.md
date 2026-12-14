# Estado da produção
## M0 · 14/12/2026
Windows 11 Pro, NVIDIA GeForce RTX 3060, Vulkan 1.4.357 Forward+. Godot 4.8.stable.official.6b1d9928d em ~/Downloads/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64.exe. Projeto em ~/Documents/ProjectAlibi. Blender 5.1.1, Node 22.23.1, Python 3.14.4, Git 2.50.1. Toolkit MCP 1.1.2 respondeu à inspeção da árvore de main.tscn.
Prova gráfica e headless com tests/probe.gd passou em ambos os modos. Piso detectado, caminho com dois pontos, captura local builds/probe.png em 720×405 com sombra e névoa. Templates Windows x86_64 extraídos do pacote 4.8 stable oficial após conferir SHA512. Próximo marco é a estrada e a primeira sala jogável.

## M1 · 14/12/2026
Estrada, guarita, van, sala e cozinha jogáveis. Blender em background para modelo articulado, mapas próprios de superfície, névoa localizada, fontes locais e sombras Forward+. Passes de revisão da neblina, geometria do rosto e janela oeste. Diálogo direto com teclado e mouse. Conversas ambientais sem dublagem acima do NPC conforme orientação recebida.
Adiantados em M2 o diário, pista, entrega, recepção e travessia. Falta reação individual, objetivos no mundo, pisos, menu completo e salvamento.
Tests/logic.gd com 177 verificações sem falhas. Tests/play.gd com rotas pizza, van, social, muro passou até entrada (entrega na cozinha para as duas primeiras). O primeiro ensaio falhou pelo ponteiro virtual headless. Agora o evento relativo é entregue diretamente ao handler e os movimentos usam o InputMap. Sem injeção de posição ou flags nesses percursos. Fotos usam poses de inspeção separadas.

## M2 · 14/12/2026
M1 publicado em 5556df4. Adicionada navegação Recast sobre colisões, rotinas de Ivo, Célia e Lia, suspeita individual, conversa contextual, advertência, escalada e dano. tests/social.gd passou os 10 cenários com posições controladas (não é uma partida). Percursos pizza, social e muro repetidos com NPCs ativos sem falhas. Próximo marco é a integração vertical e a missão completa.

## M3 · 14/12/2026
M2 publicado em b70fa88. Três pisos navegáveis, investigação, Augusto em rotina, resgate e extração com Rafael, consequência de testemunhas, câmera final, resultado, configurações e pontos de controle. Três playtests headless completos com inputs, pizza (resgate, provas, alvo), social (provas, resgate, alvo), muro (alvo, provas, resgate). Nenhum reposicionamento de recuperação. Uma partida com alerta. Teste save.gd passou 13 verificações. Playtest social gráfico com 5.110 frames de física até os resultados, sem erro. A duração de 1min17s no relógio de missão desse teste usa percurso direto, aceleração de escolhas e exclui as conversas. Não mede a primeira partida humana. Próximo marco é arte, paisagismo, áudio, profundidade social e otimização.

## M4 · 14/12/2026
M3 publicado em eb4302e. Vinte personagens, conversas sobre a cabeça, investigação opcional A escola de papel, área de lazer, garagem, água animada e noite. Trilha e sons originais, sem vozes. Agrupamento de malhas articuladas reduziu de 3.034 a 1.369 as chamadas na estrada na comparação com 15 atores. Depois a população cresceu para 20. Playtest jornal passou. Preset Windows e primeira exportação. No teste direto do executável, o teclado virtual não funcionou com o código físico isolado. Corrigido com suporte a códigos lógicos e físicos. Reexportação validada com Jogar por Enter, diário e pausa. Próximo marco é regressão, apresentação e entrega.

## M5 · 14/12/2026
M4 publicado em 43dbea2. Nova direção de arte aplicada à casa, aos personagens e à estrada. Análise de 255 candidatos de 14 famílias. Recriados o agente e seus figurinos no Blender com pintura de baixa resolução e animação por esqueleto. Conversão de veículos, jardim, copa e objetos de uso cotidiano, com biblioteca local opcional. Sete documentos legíveis durante a operação. SSIL e SSR no perfil alto. Galeria de comparação com efeitos de tela desligados e capturas da partida.
A regressão cobre as seis ordens de objetivos. A rota da pizza foi concluída em 1080p com e sem complementos locais. Resultados e condições em TEST_REPORT.md. O próximo passe é a câmera de conversa, objetos de investigação, atuação e aprofundamento do percurso.

## M6 · 14/12/2026
M5 publicado em 782bc2e. Refinamento das malhas e projeções UV, mãos sob a caixa, animação de fala e câmera de diálogo com teste de obstrução. Sombras locais, fotos e livros de investigação, decoração de época e vegetação dos pacotes substituindo as folhas sem textura. Novos testes de câmera em partida e medição de 1080p no perfil alto. Próximo marco inclui histórias opcionais, introdução, saída e validação da distribuição local.

## M7 · 14/12/2026
M6 publicado em 715cf9a. Elenco ampliado para 23 NPCs, quatro histórias opcionais, telefone, rádio sintonizável, diário de pessoas e documentos, seis combinações de diálogo de saída e consequências no relatório. Compatibilidade com a gravação v2. Passaram 581 verificações e as seis ordens da operação em 1080p. Escala e efeitos são registrados por percurso. Em seguida, revisar a chegada na estrada, a transição para o controle e o embarque com Rafael.
