# Decisões de produção
- Casa e mobiliário são módulos GDScript determinísticos. O editor mostra os nós da cena inicial. Execute com F5 para percorrer os volumes finais. A versão M5 substituiu o modelo segmentado por malhas com pesos de esqueleto modeladas no Blender. O controlador de poses atua nos ossos em tempo real.
- O efeito de entardecer mistura o tempo da partida e o progresso dramático, com interpolação gradual. Sem prazo para concluir. A iluminação usa sol, preenchimento de ambiente, luminárias locais e um foco volumétrico exterior para reforçar a janela oeste.
- Conversas ambientais têm identificação e caixa sobre o NPC. Nas conversas diretas o nome fica também sobre o interlocutor e as respostas ficam embaixo. Falas sem dublagem, conforme pedido de 14/12.
- O confronto é uma ação ficcional curta. A eliminação de Augusto exige decisão explícita ou ação em alcance. O alerta de testemunhas é separado do objetivo. O jogador pode sair sem afastar nenhum segurança.
- Escolhas sociais dependem de fatos, autorização e local. O recuo é temporário. Esc durante uma abordagem conta como recuo. A segunda advertência do mesmo guarda pode gerar alerta.
- O arquivo de salvamento é um dicionário versionado sem objetos. A gravação temporária mantém uma cópia anterior. Testes usam caminhos separados da partida do usuário.
- O Git inicial estava ausente. Origin configurado no repositório indicado pelo usuário. Publicação a cada marco autorizada em 14/12. Nenhum serviço remoto é necessário durante o jogo.
