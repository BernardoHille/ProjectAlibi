extends RefCounted
# Each choice holds its line, one whitelisted effect, next node and optional fact.
const PEOPLE := {"beto":"Beto","nilo":"Nilo","juninho":"Juninho","celia":"Dona Célia","lucas":"Lucas","augusto":"Augusto Ferraz","rafael":"Rafael","marcelo":"Marcelo","lia":"Lia","tomas":"Tomás","ivo":"Ivo","vera":"Vera","rui":"Rui","dora":"Dora","mauro":"Mauro","davi":"Davi","irene":"Irene","amanda":"Amanda","pedro":"Pedro","jair":"Jair","marta":"Marta","alvaro":"Álvaro","paulo":"Paulo","mae":"Dona Lurdes"}
const PHONE := [
	["Contato","É essa propriedade. Rafael está aí dentro. Ferraz vai sair do país hoje."],
	["Você","E as provas?"],
	["Contato","Rafael sabe onde estão. Se achar o rapaz, consegue as duas coisas."],
	["Você","Alguma sugestão de como entrar?"],
	["Contato","Você está vendo a casa. Eu não. Improvisa."]
]
const GATE := [
	["Beto","Cara, cadê essa pizza? Pedi faz quase uma hora."],
	["Nilo","Também, nesse fim de mundo. Deve ter errado a entrada de novo."],
	["Beto","Se chegar fria, vou pedir meu dinheiro de volta."],
	["Nilo","Você pediu de calabresa?"],
	["Beto","Metade calabresa, metade frango com catupiry."]
]
const NODES := {
"juninho":["Aí, parceiro. O aplicativo me mandou pro meio de um potreiro. É aqui que pediram pizza?",[
	["É. Calabresa e frango com catupiry.","favor","rapido","pedido"],
	["Posso levar pra você. Qual é a casa?","favor","favor"],
	["Boa sorte.","",""]]],
"favor":["A do portão de madeira e vidro. Pega o boné, a camisa e a caixa na van. Já volto pra cidade com o próximo pedido.",[["Deixa comigo.","",""]]],
"rapido":["Salvou meu turno! Me faz esse favor? Tem uniforme limpo na van, junto com a pizza. O Beto ficou de pagar na entrega.",[["Pode deixar.","",""]]],
"kit":["Vai lá antes que o queijo vire sola. Ah, o boné é meu, tá?",[["Vou cuidar bem dele.","",""]]],
"beto":["Boa noite. Espera um pouco, você está na lista?",[
	["Eu vim entregar a pizza.","","sem"],
	["É aqui a recepção?","","recepcao"],
	["Acho que errei o endereço.","",""]]],
"sem":["E a caixa, ficou pra próxima? Se for convidado, fala com o Nilo.",[["Deixa pra lá.","",""]]],
"pizza":["Boa noite! É a pizza?",[
	["Metade calabresa, metade frango com catupiry.","sabores","certa","pedido"],
	["Isso mesmo. Forno do Nono.","entrega","certa2"],
	["Me mandaram entregar lá dentro.","","cobranca"],
	["Esquece, vou voltar.","",""]]],
"certa":["Até que enfim! Leva pra Célia na cozinha, porta da direita. Se alguém perguntar, diz que o Beto mandou.",[["Valeu, Beto.","",""]]],
"certa2":["Pode deixar na bancada do serviço, pela direita. Depois vem direto pra cá.",[["Combinado.","",""]]],
"cobranca":["Quem mandou? Olha, se é a nossa, só me diz de onde veio.",[["Forno do Nono.","entrega","certa2"],["Vou conferir.","",""]]],
"nilo":["Boa noite. O pessoal da recepção já está lá dentro. Veio com a comitiva?",[
	["Cheguei separado. É sobre o Instituto.","convite","sim","reuniao"],
	["Que comitiva?","reuniao","recepcao"],
	["Estou só de passagem.","",""]]],
"recepcao":["Hoje é o brinde do Instituto da Serra. O fotógrafo ainda não veio. Você é da imprensa?",[
	["Vim cobrir o brinde. O fotógrafo chega depois.","convite","sim","sem_caixa"],
	["Não. Obrigado.","",""]]],
"sim":["Então vai, já vão servir o jantar. Fica entre o salão e a varanda, por favor.",[["Boa noite.","",""]]],
"liberado":["Já pode passar. Não esquece de voltar por aqui.",[["Obrigado.","",""]]],
"celia":["A mesa é no salão. Se o doutor perguntar, não fui eu que mandei servir antes dele.",[
	["Onde o pessoal guarda os vinhos?","celia","adega"],
	["O Beto me mandou.","celia","adega","gorjeta"],
	["Não vou atrapalhar.","",""]]],
"adega":["Na esquerda do hall, descendo. Ouvi um rapaz tossir lá embaixo. Fui ver e o Marcelo me mandou subir. Em vinte anos ele nunca fez isso.",[["Vou dar uma olhada.","",""]]],
"cozinha":["Chegou a janta dos meninos? Deixa na bancada ali ao lado da cafeteira. Tem gente aqui que pula almoço e ainda reclama de fome.",[["Já deixo.","",""]]],
"ivo":["Minha filha pediu pra eu gravar o jogo. Bem hoje a TV da copa resolveu sair do ar.",[["Torcer pelo rádio dá mais sorte.","",""]]],
"lia":["O Ferraz jurou que hoje ia ser um jantar entre amigos. Já contei três discursos e nem serviram a entrada.",[["Onde ele está?","varanda","brinde"],["Bom jantar.","",""]]],
"brinde":["Ele fica nessa dança entre a sala e a varanda. Toda hora sai pra atender o telefone.",[["Obrigado.","",""]]],
"rafael":["Quem é você? O Ferraz mandou acertar as contas?",[
	["Vim tirar você daqui.","","retorno"],["O que você descobriu?","","trama"],["Espera, vou olhar o corredor.","",""]]],
"retorno":["Demorou, hein? Consigo andar. Escuta, lá no escritório tem um livro verde de 1999. Tem gente muito maior que o Ferraz envolvida nisso.",[
	["Vamos. Fique perto de mim.","seguir",""],["Vou buscar o livro. Espere aqui.","ficar","","sem_provas"],["Quem mais está envolvido?","","trama"],["Quer que eu ligue pra sua mãe?","numero","varandinha","sem_numero"],["Fique aqui até eu voltar.","ficar",""]]],
"trama":["Eles lançam pontes e escolas que nunca saíram do papel. Eu assinei duas daquelas notas antes de entender. Vão jogar tudo nas minhas costas.",[
	["Vem comigo. Preciso do seu depoimento.","seguir",""],["Então espere aqui.","ficar",""]]],
"solto":["E agora? Não vou ficar mais uma noite aqui embaixo.",[
	["Fique perto. Vamos sair.","seguir",""],["Espere aqui. Volto já.","ficar",""],["Me conte sobre as obras.","","trama"],["Sua mãe sabe onde você está?","numero","varandinha","sem_numero"],["Consegui falar com ela.","","avisado","recado_agente"]]],
"augusto":["Desculpe, nós já nos conhecemos? Tenho a impressão de ter visto você em algum lançamento.",[
	["Foi no jantar do Instituto.","reuniao","negocios"],["Fiquei sabendo da viagem.","","viagem","voo"],
	["As escolas no livro de 1999 não existem.","","confronto","provas"],["Rafael me mandou.","","confronto","resgate"],
	["Quero encerrar isso, Ferraz.","","duelo"],["Engano seu. Boa noite.","",""]]],
"viagem":["O Lucas fala demais. A gente se mata pra dar emprego e não pode nem tirar férias em paz.",[["É só uma viagem?","","negocios"],["Boa viagem.","",""]]],
"negocios":["A primeira escola foi em 99. Tem até uma fotografia no escritório. A serra inteira veio cortar a fita.",[["Gostaria de ver essa fotografia.","visita_autorizada","visita"],["E as outras?","","confronto"],["Aproveite a festa.","",""]]],
"visita":["Suba pela galeria, vire à esquerda. Se o Marcelo implicar, diga que a casa ainda é minha.",[["Obrigado.","",""]]],
"confronto":["Você não imagina quantas pessoas assinaram aquelas folhas. Se eu cair, não caio sozinho.",[["É pra isso que estou aqui.","","duelo"],["A conversa acaba aqui.","",""]]],
"duelo":["Espera. Quanto te ofereceram? Eu cubro.",[["[Ação] Eliminar Augusto Ferraz.","alvo",""],["Ainda não terminamos.","",""]]],
"marcelo":["O doutor não recebe mais fornecedores a esta hora. O jantar está servido lá embaixo.",[["O que houve na adega?","bilhete","ordens"],["Entendido.","",""]]],
"ordens":["Depósito três, assunto da família. Esquece que ouviu.",[["Sem problema.","",""]]],
"lucas":["Deixo o carro ligado, desligo o carro... já faz duas horas que estou esperando.",[
	["Vai pra longe hoje?","voo","voo"],
	["Precisa de ajuda?","ordem","ajuda","sem_caixa"],
	["Boa sorte.","",""]]],
"voo":["Até o aeroporto. E faz um favor, não comenta com a dona Célia. Ele nem se despediu do pessoal.",[["Fica entre nós.","",""]]],
"ajuda":["A iluminação da piscina pifou de novo. A equipe me deixou uma ordem de serviço e um uniforme no porta-malas.",[["Deixa que eu resolvo.","",""]]],
"rui":["Devolvi minha taça cheia. Já perdi a conta dos brindes.",[["Saúde.","",""]]],
"vera":["O Instituto adora mostrar o corte da fita. Nunca mostra a escola depois que chove.",[
	["A senhora dava aula lá?","escola","escola"],["Procuro o Rafael.","","ausente"],["Com licença.","",""]]],
"ausente":["Rafael? Ele nunca faltava a um jantar desses. Pergunte pra Célia, na cozinha.",[["Obrigado.","",""]]],
"escola":["Dei aula até o teto ceder. O Augusto guarda as fotos da nossa turma num álbum na suíte. Se alguém mostrasse isso pra Amanda, aquela moça do jornal...",[["Vou ver o que posso fazer.","",""]]],
"amanda":["Amanda, da Voz da Serra. Posso anotar o seu nome pra legenda?",[
	["Aqui está a foto da turma. Confira a data.","publicado","denuncia","foto_turma"],
	["O que aconteceu com a escola?","escola","reportagem"],
	["Hoje eu prefiro ficar fora da foto.","",""]]],
"reportagem":["A mesma reforma foi paga quatro vezes. Uma fotografia da turma resolve a dúvida sobre o ano. A Vera diz que o álbum está na suíte do andar de cima.",[["Se eu achar, volto aqui.","",""]]],
"denuncia":["As telhas já tinham caído em 98. O que foi que ele inaugurou em 99? Isso vai pra primeira página, mesmo que ele não queira.",[["Deixe o nome da Vera fora disso.","",""]]],
"publicado":["A redação confirmou a capa. E o nome da Vera não aparece em lugar nenhum.",[["Ótimo trabalho.","",""]]],
"davi":["Pede malpassada, devolve pra passar mais, depois diz que passou do ponto. Adivinha quem?",[["O dono da casa?","varanda","brinde"],["Boa noite.","",""]]],
"irene":["Levaram o vinho e esqueceram o livro de safras. O de 99 o patrão esconde no escritório.",[["Ele gosta dessa safra?","caderno","livro"],["Entendi.","",""]]],
"livro":["Desse livro, sim. Nunca vi garrafa de vinho com recorte de jornal.",[["Interessante.","",""]]],
"jair":["A festa é de dia e a piscina precisa ficar acesa de noite. Vai entender.",[["Quem cuida disso?","","piscina"],["Bom trabalho.","",""]]],
"piscina":["O Lucas deixou o pedido na estrada. O painel fica na lateral da cozinha, entre a garagem e a piscina.",[["Obrigado.","",""]]],
"pedro":["O doutor Ferraz não viaja leve. Já são quatro malas.",[["Vai pra onde?","voo","destino"],["Boa sorte com a quinta.","",""]]],
"destino":["Quem sabe é o Lucas. Só me mandou deixar o carro pronto pra ir ao aeroporto.",[["Obrigado.","",""]]],
"tomas":["Minha mãe estudou naquela primeira escola. Hoje só tem mato no terreno.",[["O que houve?","reuniao","obras"],["Com licença.","",""]]],
"obras":["O Instituto anuncia reforma todo ano. A última vez que eu vi pedreiro lá foi no século passado.",[["Estranho.","",""]]],
"dora":["Se o patrão perguntar, a sobremesa estava na geladeira quando saí.",[["Vou guardar o segredo.","",""]]],
"mauro":["Quem ganha na rodada de domingo? O pessoal da portaria apostou um jantar.",[["Pelo visto, uma pizza.","",""]]],
"marta":["O Marcelo tem um jeito de pedir as coisas. Ele diz “por favor” só depois que você faz.",[
	["Foi você que levou o jantar ao depósito?","","bandeja","bilhete"],
	["O que ele pediu dessa vez?","celia","lencois"],["Com licença.","",""]]],
"lencois":["Lençol limpo pra um depósito. Quando pedi o sujo em troca, ele fechou a porta na minha cara.",[
	["Como chego lá?","bilhete","quartinho"],["Boa noite, Marta.","",""]]],
"quartinho":["Desce pela escada à esquerda no hall. É a porta 03, atrás da adega. E vê se o rapaz está bem, por favor.",[["Vou ver.","",""]]],
"bandeja":["Fui eu. Ele me passou um número. Fiquei de ligar pra mãe dele, a dona Lurdes. Só que o Marcelo não me larga.",[
	["Me dá o número. Eu ligo.","numero","linha"],["Vou falar com ele primeiro.","",""]]],
"linha":["Na mesa do escritório tem um telefone. Pede pra ela deixar a luz da varanda acesa. Ele disse que ela ia entender.",[["Pode deixar.","",""]]],
"marta_fim":["Deu certo a ligação? Bom. Já estava me dando um nó aqui na garganta.",[["Ela está esperando por ele.","",""]]],
"varandinha":["Pede pra ela deixar a luz da varanda acesa. Eu me perdi no mato uma vez, menino ainda. Foi assim que achei o caminho de volta.",[
	["Vem comigo. Tem um telefone no escritório.","seguir",""],["Espere aqui. Eu falo com ela.","ficar",""]]],
"mae":["Alô? Se é da firma, já falei que ele não veio pra casa. Eu não vou assinar mais nada.",[
	["Ele me pediu pra senhora deixar a luz da varanda acesa.","recado","luzacesa"],
	["Desculpe, liguei na hora errada.","",""]]],
"mae_perto":["Alô? É você, Rafa? Eu tô aqui, meu filho.",[
	["Passar o telefone para Rafael.","ouviu","rafa_telefone"],
	["Ele pediu pra deixar a luz da varanda acesa.","recado","luzacesa"],
	["Desligar sem dizer nada.","",""]]],
"luzacesa":["Só ele sabe disso. Diz pra ele que eu nunca mais apaguei aquela luz. Tá ouvindo? Nunca.",[["Eu digo, dona Lurdes.","",""]]],
"rafa_telefone":["Rafa, respira. Eu ouvi. Tem sopa no fogão e a luz tá acesa. Traz o seu amigo também.",[["Devolver o fone ao gancho.","",""]]],
"avisado":["Eu sabia. Deve estar na mesma cadeira de balanço até agora. Vamos logo.",[["Vamos.","seguir",""]]],
"alvaro":["Lá de cima, depois daquela curva, dá pra ver a escola. Se você conseguir achar uma escola no meio do mato, me aponta.",[
	["Por que o senhor conhece tão bem o terreno?","planta","carbono"],
	["O senhor aparece na foto de inauguração?","planta","negativa","catalogo"],
	["Desculpe interromper.","",""]]],
"carbono":["Eu fiz as plantas. Só levantaram a fachada. Guardei a quarta via na minha bolsa de lona. O motorista já levou a bolsa pra garagem.",[
	["Se eu trouxer, o senhor assina?","","testemunho"],["Vamos olhar mais tarde.","",""]]],
"negativa":["O de bigode no canto sou eu. Olha a minha cara. A planta de verdade tá na bolsa de lona em cima dos caixotes da garagem.",[["Posso pegar?","","testemunho"]]],
"testemunho":["Fica à direita de quem entra pelo portão. Me encontra aqui depois. E não dobra o papel no meio outra vez.",[["Combinado.","",""]]],
"alvaro_volta":["A dobrinha no meio. Vinte e tantos anos e tem gente tentando apagar esse risco de lápis.",[
	["Assine aqui e guarde uma cópia.","assinou","atestou"],["Ainda não.","",""]]],
"atestou":["Pronto. O livro de pagamentos tem uma faixa verde. Mil novecentos e noventa e nove. É o mesmo da mesa do Augusto.",[["Obrigado por não ter jogado isso fora.","",""]]],
"alvaro_fim":["Se a Amanda ligar, eu atendo. Dessa vez eu atendo.",[["Ela vai ligar.","",""]]],
"paulo":["Chuva lá embaixo e aqui nem uma nuvem. Como é que eu vou pegar a transmissão assim?",[
	["O União virou. Quatro a três.","dedicatoria","dedicou","placar"],
	["Que transmissão?","partida","noventa"],["Até mais.","",""]]],
"noventa":["Final do municipal. Noventa e quatro vírgula sete. Experimenta o radinho na lavanderia, lá no fundo da cozinha. Avisa se der gol!",[["Vou tentar.","",""]]],
"dedicou":["Quatro?! Vou dedicar a próxima música ao turno da noite. Diz pro Mauro que ele me deve uma pizza.",[["Com borda recheada.","",""]]],
"paulo_fim":["O Mauro mandou dizer que a pizza ficou pra semana que vem. Como sempre.",[["Não esquece de cobrar.","",""]]],
"placar_mauro":["Quatro a três? Eu saio da frente do rádio dois minutos e acontece uma coisa dessas. Vai lá. E não lembra o Paulo da aposta.",[["Pode deixar.","",""]]],
"aborda":["Ô, amigo. O que está fazendo aqui?",[
	["Mauro, o União virou. Quatro a três!","passar","placar_mauro","placar_ok"],
	["Ferraz me convidou para ver a foto de 99.","passar","segue","patrao_ok"],
	["A luz da piscina está por minha conta.","passar","segue","piscina_ok"],
	["O Beto pediu que eu procurasse a Célia.","passar","segue","beto_ok"],
	["Vim registrar o brinde do Instituto.","passar","segue","foto_ok"],
	["A Célia me pediu um vinho.","passar","segue","vinho_ok"],
	["Desculpa. Já estou voltando.","recuar","aviso"],
	["Não é da sua conta.","insistir",""]]],
"segue":["Tudo bem. Faz o que precisa e volta. Não me deixa em apuros.",[["Pode deixar.","",""]]],
"aviso":["Vou dar um tempo pra você sair daqui. Da próxima vez, chamo o Marcelo.",[["Entendi.","",""]]],
"fora":["Você de novo? Última chance. Volte por onde veio.",[["Estou de saída.","recuar",""],["Sai da frente.","insistir",""]]]
}
