# Verificação em Godot

## Método

Editor Godot 4.8 stable no Windows, renderizador Forward+ em Vulkan, RTX 3060. A cena de QA é `res://tests/lab.tscn`, executada pelo Godot MCP Toolkit. Os métodos abaixo são chamados no escopo `/root/Lab`. Espere `detail()` retornar a conclusão antes de iniciar a próxima operação. As capturas e os relatórios locais usam a pasta `builds`.

| Chamada | Uso |
|---|---|
| `checks()` | Casos de lógica, reação social e persistência com cenários controlados |
| `configure(true,true,true)` | Ativa opcionais, viewport 1920 × 1080 e capturas da partida |
| `configure(false,true,false)` | Desativa opcionais, mantém 1080p, dispensa escrita de capturas |
| `start("pizza",true,1)` | Percurso completo com o relógio normal |
| `start("van",true,4)` | Percurso acelerado para regressão, com frequência de física proporcional |
| `gallery()` | Posições de estudo de arte, luz e UI no mapa real |
| `detail()` | Rota, progresso, última etapa, veredito, medição e estado do jogo |

Os percursos utilizam ações de movimento, giro por deslocamento relativo do mouse, teclado para interações e escolhas. O roteiro conhece o mapa, aceita abordagens e encontra personagens pela posição atual. Não move o agente por teleporte nem ativa itens de missão diretamente. Os ensaios de lógica e a galeria usam estados definidos para inspeção. A galeria não vale como conclusão de fase.

## M5 · 14 de dezembro de 2026

Passaram 379 verificações de lógica, 10 de comportamento social e 13 de salvamento. Os testes usam gravações específicas de QA. Com todas as combinações abaixo foi possível extrair Rafael, alcançar o resultado e concluir a operação. As rotas incluem repetição de abordagem, passagem em alerta e objetivos em seis ordens.

| Rota | Primeiro | Segundo | Terceiro |
|---|---|---|---|
| pizza | Rafael | Arquivos | Augusto |
| social | Arquivos | Rafael | Augusto |
| muro | Augusto | Arquivos | Rafael |
| van | Rafael | Augusto | Arquivos |
| ordem | Arquivos | Augusto | Rafael |
| acao | Augusto | Rafael | Arquivos |

O ensaio da pizza com complementos locais em 1920 × 1080, preset alto, velocidade normal, registrou 10.882 quadros de renderização, 100,0 FPS médios, mediana de 9,92 ms, p95 de 12,65 ms e pior intervalo de 54,35 ms. O ensaio terminou com dois questionamentos, zero alarmes e zero recuperações de posição. O mesmo percurso sem complementos também passou em 1080p. Os resultados de desempenho são da sessão gráfica com o MCP e SubViewport. O primeiro segundo e a gravação das capturas são excluídos. Os percursos acelerados servem à regressão funcional.

Os arquivos `screenshots/jogo_*.jpg` vêm da partida automatizada sem complementos. Os demais são vistas de estudo geradas pela engine. O enquadramento e a hora são controlados para comparação visual.

## Limites

O ensaio direto do executável foi feito no M4. A validação dos marcos a partir do M5 ocorre pelo MCP. A duração do percurso automatizado não prevê o tempo da primeira partida humana. Ainda não há medição de público para a meta de 45 a 75 minutos.
