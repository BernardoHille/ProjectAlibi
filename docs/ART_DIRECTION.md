# Casa de Vidro · estudo de forma, tecido e luz

## O que mudou na modelagem

Os personagens da biblioteca têm ombros estreitos, mãos construídas em poucos volumes e variações de tom já pintadas no rosto e na roupa. Nos 88 corpos preparados para comparação, o menor tem 866 triângulos e o maior tem 1.868. O número central da lista ordenada fica ao redor de 1.300. A densidade varia especialmente nos cabelos e acessórios.

Em ÁLIBI, a gola clara separa o cabelo escuro do casaco quando a câmera está atrás do agente. A costura em V, as dobras da manga e a luz quebrada do couro são pintadas. A parte grisalha das têmporas, o topete e as orelhas usam recortes no contorno. A altura da câmera privilegia a leitura da jaqueta e da nuca durante a exploração.

![Casaco do agente sem efeitos de tela](../screenshots/casaco_cru.jpg)

O agente e seus disfarces são originais. O Blender gera esqueletos com malhas deformáveis, coordenadas UV e pesos por segmento. O sistema de poses corrige os diferentes eixos locais dos ossos dos figurantes. O mapa conserva a planta, a estrutura de concreto, a sala envidraçada, os desníveis e os percursos originais.

## Escalas na imagem

| Elemento | Aplicação |
|---|---|
| Agente | Atlas de 512 × 342 com frente, costas e perfis |
| Figurinos | Dois atlas de 768 × 512 para oito roupas |
| Rostos | Nove campos de 128 × 128, com silhuetas de cabelo modeladas |
| Pedra, concreto, madeira, tecido e piso | Nove amostras de 128 × 128 num atlas de 384 × 384 |
| Forno do Nono | Identidade de 256 × 128 para caixa e veículo |
| Copa e pequenos objetos | Altura pelo piso ou tampo, escala em metros, desgaste e sombra pintada |
| Veículos | 304 a 476 triângulos nos oito candidatos. Faróis, vincos e rodas definidos pela textura |
| Vegetação | Folhagem recortada por alfa e copas instanciadas. Cor mais fria no fundo |

Os materiais usam amostragem pelo vizinho mais próximo com mipmaps. A derivada é calculada antes da repetição do atlas para preservar as bordas entre ladrilhos. O sistema de iluminação diferencia o verniz do piso, o couro, a lataria, a alvenaria e o metal.

## Luz de fim de tarde

A sala recebe o sol raso através das esquadrias do oeste. A luz volumétrica local e a névoa marcam a altura dos vãos. O perfil alto inclui sombras direcionais, oclusão ambiente, iluminação indireta e reflexos em espaço de tela. A noite mistura preenchimento frio e luminárias quentes. A qualidade reduzida preserva todas as interações e reduz o custo de sombras, volumetria e resolução interna.

![Sala sem efeitos de tela](../screenshots/cru.jpg)

A captura de controle desliga FXAA, SSAO, SSIL, SSR, brilho e ajustes de cor. Permanecem a iluminação do mundo, a atmosfera, as sombras e a conversão HDR. A cena não usa distorção de vértices, redução de paleta nem filtro de tela para criar os detalhes de superfície.
