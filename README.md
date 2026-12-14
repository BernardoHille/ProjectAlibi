# ÁLIBI
### Operação 01 · Casa de Vidro

Um convite que não chegou. Uma pizza que está atrasada. Um empresário que pretende sumir esta noite.

![Estrada de chegada](screenshots/estrada.jpg)

Jogo brasileiro de infiltração social em terceira pessoa. Descubra uma maneira de entrar na residência de Augusto Ferraz, localize Rafael, recupere as provas e resolva o destino do anfitrião. A ordem muda o que as pessoas sabem e dizem. O carro de extração fica do outro lado da estrada.

## Jogar

1. Abra o arquivo `project.godot` no Godot 4.8 estável, com suporte a Forward+.
2. Aguarde o primeiro carregamento dos recursos e pressione **F5**. A mansão e o elenco são montados na abertura da cena.
3. Escolha **Jogar**. Experimente ouvir os dois seguranças perto da guarita antes de atravessar a estrada.

| Comando | Ação |
|---|---|
| WASD e mouse | Caminhar e girar a câmera |
| Shift, C ou Ctrl | Correr ou andar agachado |
| Q | Alternar o ombro da câmera |
| E | Conversar, examinar, trocar de roupa, pedir que Rafael espere ou acompanhe |
| Setas e Enter, números ou clique | Escolher uma resposta |
| Tab | Abrir e fechar o diário |
| 1 a 3 ou ← → no diário | Alternar entre notas, pessoas e documentos |
| ↑ ↓ e E no diário | Percorrer a seção e reler o documento selecionado |
| ← → no rádio | Procurar outra emissora. A e D fazem a sintonia fina |
| Botão direito e clique esquerdo | Focar e realizar uma ação de confronto a curta distância |
| Esc | Fechar a leitura, sair de uma conversa ou abrir a pausa |

O menu de pausa oferece salvamento e configurações de som, mouse e gráficos. A partida também mantém um ponto automático e uma cópia anterior. As conversas à distância usam caixas sobre os personagens, sem dublagem.

Há quatro histórias opcionais na festa. Uma pergunta na galeria, um álbum, o rádio da lavanderia ou um telefonema podem mudar o que acontece depois. O diário guarda o que você descobriu e permite reler os documentos da casa.

![Salão ao entardecer](screenshots/sala.jpg)
![O agente](screenshots/agente.jpg)
![Leitura durante a missão](screenshots/jogo_bilhete.jpg)

## Produção

- [Direção de arte e fontes dos modelos](docs/ART_DIRECTION.md)
- [Inventário dos pacotes e conversão](docs/ASSET_CATALOG.md)
- [Testes](docs/TEST_REPORT.md) e [histórico de produção](docs/PROGRESS.md)
- [Planta e circulação](docs/LEVEL_DESIGN.md), [decisões](docs/DECISIONS.md) e [briefing](docs/MASTER_BRIEF.md)
- [Créditos](THIRD_PARTY_ASSETS.md)

As capturas acima mostram a versão com recursos incluídos no repositório. Na cópia de desenvolvimento, objetos de cena e personagens adicionais podem usar uma biblioteca local opcional. A missão inteira funciona sem ela.

## Exportação

Instale os templates da mesma versão do Godot e crie a pasta `builds/Alibi`. Com os recursos importados, use o preset *Windows Desktop* ou execute `godot --headless --export-release "Windows Desktop" builds/Alibi/Alibi.exe`. Mantenha o arquivo de dados junto ao executável. Os arquivos de desenvolvimento e as capturas ficam fora da exportação.
