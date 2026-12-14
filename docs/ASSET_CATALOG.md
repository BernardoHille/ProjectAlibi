# Coleção de referência PSX

Levantamento local de 18 arquivos compactados e 28 arquivos avulsos de trabalho. Foram catalogadas 3.853 entradas, incluindo variantes, pastas internas e fontes repetidas entre versões. Há 1.048 FBX, 531 GLB, 178 arquivos Blender, 60 OBJ, 4 DAE e 1.891 imagens PNG ou JPEG. O inventário completo e as prévias ficam em `builds/catalog`.

O Blender preparou 255 candidatos isolados. A seleção compara proporções, leitura a três metros, recortes de cabelo e plantas, densidade, textura, escala, pivô e função na cena. A tabela conta os triângulos do GLB convertido de cada candidato, somados por malha e primitiva indexada.

| Origem | Candidatos | Triângulos | Destino |
|---|---:|---:|---|
| Classic 64 Asset Pack 0.6 | 31 | 8–512 | Livros, caixas, componentes de garagem, despensa, estrada e jardim |
| PSX Style Cars, GGBotNet | 8 | 304–476 | Carro do agente, van de entrega, veículos da garagem, áudio da extração |
| Characters PSX 1.2 | 88 | 866–1.868 | Referência de corpo e figurantes com retarget local |
| PSX Kitchen Props Pack | 20 | 16–952 | Pratos, bebida, forno, utensílios, pizza servida |
| All.rar | 22 | 12–324 | Cesta, frutas, mantimentos, revista e área de serviço |
| House.rar | 11 | 20–640 | Máquina de lavar, jardim e manutenção |
| Models pack psx - new | 17 | 8–50 | Vegetação rasteira, trepadeiras |
| Objects Interior (Village) Demo | 11 | 12–320 | Poltrona, telefone, livros, ventilador e luminária |
| Survival | 5 | 73–304 | Mochila, copo e suprimentos |
| RetroModelPack | 7 | 12–538 | Relógio, balde, armário e tábua |
| Street Furniture | 6 | 12–418 | Condicionador de ar e disquete |
| URBAN | 13 | 12–346 | Mobiliário externo, tubulação, lixeira, sinalização |
| DoriHome.fbx e texturas | 10 | 20–480 | Violão, sacolas, liquidificador |
| itchiosovpack1.blend e texturas | 6 | 140–360 | Rádio, chaleira, televisão e conservas |

As variantes Characters Extras, Characters Extras 01 e Characters psx anteriores têm sobreposição com a edição 1.2. O pacote Models pack psx anterior traz alternativas DAE. Os compactados fbx e textures correspondem em parte ao material avulso. A seleção evita colocar versões repetidas no mesmo cômodo. Foram preparados 33 GLB para o repositório e 95 GLB para avaliação local, dos quais 14 são variações de pessoas. O contador do M6 registrou 546 instâncias individuais de 114 tipos de cenário e outros 11 modelos como figurantes. No M7 o contador continuou em 546 instâncias de cenário. A partida confirmou 14 personagens da coleção local, com a entrada de Marta, Álvaro e Paulo. Há 23 NPCs e o protagonista. As copas agrupadas em MultiMesh não entram nessa contagem.

## Reconstrução opcional

As pastas de trabalho ficam fora do controle de versão. Para repetir o processo com a mesma biblioteca local, crie `builds` e adicione um arquivo vazio `.gdignore` tanto em `builds` quanto na raiz da pasta dos pacotes. Use Python 3.11 ou posterior, tar compatível com RAR e Blender 5.1.

```sh
python tools/catalog.py
python tools/select_assets.py
blender -b --factory-startup --disable-autoexec -t 4 -P tools/curate.py
python tools/install_art.py
```

Antes de instalar, o método `preview()` de `tests/lab.tscn` permite fotografar as peças isoladas em Godot. O índice associa cada conversão à origem. O script de instalação trabalha por lista explícita. Os carros e objetos da coleção Classic 64 entram em `assets/curated`. O restante fica em `assets/local_psx` e pode ser omitido completamente.

O elenco original é independente desses pacotes. Para recriá-lo use `blender -b --factory-startup --disable-autoexec -t 4 -P tools/tailor.py`. A construção da casa, as colisões, a lógica de permissão e os pontos interativos pertencem ao projeto. Nenhum cenário pronto é usado como planta.
