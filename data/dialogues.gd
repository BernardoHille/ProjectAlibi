extends RefCounted
# Each choice holds its line, one whitelisted effect, next node and optional fact.
const PEOPLE := {"beto":"Beto","nilo":"Nilo","juninho":"Juninho","celia":"Dona Célia","lucas":"Lucas","augusto":"Augusto Ferraz","rafael":"Rafael","marcelo":"Marcelo","lia":"Lia","tomas":"Tomás","ivo":"Ivo","vera":"Vera","rui":"Rui","dora":"Dora","mauro":"Mauro"}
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
"aborda":["Ô, amigo. O que está fazendo aqui?",[
	["O Beto pediu que eu procurasse a Célia.","passar","segue","beto_ok"],
	["Vim registrar o brinde do Instituto.","passar","segue","foto_ok"],
	["A Célia me pediu um vinho.","passar","segue","vinho_ok"],
	["Desculpa. Já estou voltando.","recuar","aviso"],
	["Não é da sua conta.","insistir",""]]],
"segue":["Tudo bem. Faz o que precisa e volta. Não me deixa em apuros.",[["Pode deixar.","",""]]],
"aviso":["Vou dar um tempo pra você sair daqui. Da próxima vez, chamo o Marcelo.",[["Entendi.","",""]]],
"fora":["Você de novo? Última chance. Volte por onde veio.",[["Estou de saída.","recuar",""],["Sai da frente.","insistir",""]]]
}
