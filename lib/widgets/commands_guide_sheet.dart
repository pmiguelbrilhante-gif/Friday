import 'package:flutter/material.dart';

class _CommandItem {
  final String title;
  final List<String> examples;
  final String? note;

  const _CommandItem({
    required this.title,
    required this.examples,
    this.note,
  });
}

class _CommandCategory {
  final String name;
  final IconData icon;
  final List<_CommandItem> commands;

  const _CommandCategory({
    required this.name,
    required this.icon,
    required this.commands,
  });
}

class CommandsGuideSheet extends StatelessWidget {
  const CommandsGuideSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF000000),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: Color(0xFF222222), width: 1),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, scrollController) => Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
              child: Row(
                children: [
                  const Icon(Icons.terminal_rounded, color: Colors.white, size: 22),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'MANUAL DE PROTOCOLOS',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(color: Color(0xFF1E1E1E), height: 1),
            Expanded(
              child: CommandsGuideList(scrollController: scrollController),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF000000),
      body: SafeArea(child: CommandsGuideList()),
    );
  }
}

class CommandsGuideList extends StatelessWidget {
  final ScrollController? scrollController;

  const CommandsGuideList({super.key, this.scrollController});

  static const List<_CommandCategory> _categories = [
    _CommandCategory(
      name: 'Comunicação & WhatsApp',
      icon: Icons.chat_bubble_outline_rounded,
      commands: [
        _CommandItem(
          title: 'Enviar Mensagem Guiada (3 Etapas)',
          examples: [
            '"Enviar mensagem"',
            '"Manda uma mensagem no zap"',
            '"Mensagem no WhatsApp"',
          ],
          note: 'A SEXTA-FEIRA mantém o microfone aberto e pergunta: 1) Nome do contato na agenda, 2) Texto da mensagem, 3) Confirmação ("Sim", "Pode mandar" ou "Descartar").',
        ),
      ],
    ),
    _CommandCategory(
      name: 'Navegação & GPS',
      icon: Icons.near_me_outlined,
      commands: [
        _CommandItem(
          title: 'Protocolo Casa (Rota Automática)',
          examples: ['"Protocolo casa"', '"Ir para casa"', '"Voltar para casa"'],
          note: 'Requer que o seu endereço residencial esteja salvo nas Configurações.',
        ),
        _CommandItem(
          title: 'Traçar Rota para Destino',
          examples: [
            '"Me leve para [destino]"',
            '"Trace uma rota até [destino]"',
            '"Navegar para [destino]"',
          ],
        ),
        _CommandItem(
          title: 'Abrir Mapa',
          examples: ['"Abrir mapa"', '"GPS"', '"Navegação"'],
        ),
      ],
    ),
    _CommandCategory(
      name: 'Música & YouTube Music',
      icon: Icons.graphic_eq_rounded,
      commands: [
        _CommandItem(
          title: 'Buscar Faixa ou Artista',
          examples: [
            '"Tocar Arctic Monkeys"',
            '"Bota The Score"',
            '"Coloca [nome da música]"',
          ],
        ),
        _CommandItem(
          title: 'Abrir Reprodutor Geral',
          examples: ['"Tocar"', '"Tocar música"'],
        ),
        _CommandItem(
          title: 'Protocolos Musicais Especiais',
          examples: [
            '"Tocar o louvor" / "Tocar Efésios"',
            '"Protocolo lançar a braba" / "Protocolo conforto"',
            '"Protocolo festa" / "Modo festa"',
          ],
        ),
      ],
    ),
    _CommandCategory(
      name: 'Aplicativos & Bancos',
      icon: Icons.apps_rounded,
      commands: [
        _CommandItem(
          title: 'Atalhos Financeiros Diretos',
          examples: [
            '"Abrir carteira" / "Pagar por aproximação"',
            '"Abre o Nubank" / "Abrir banco Nubank"',
            '"Abrir Inter" / "Abrir banco Inter"',
          ],
        ),
        _CommandItem(
          title: 'Abrir Qualquer App Instalado',
          examples: [
            '"Abrir [nome do app]"',
            '"Abre o zap" / "Abre o insta"',
            '"Abrir Chrome" / "Abrir YT Music"',
          ],
          note: 'Reconhece apelidos comuns (zap, insta, face, yt) e encontra apps mesmo pelo segundo nome.',
        ),
      ],
    ),
    _CommandCategory(
      name: 'Hardware & Controle do Aparelho',
      icon: Icons.tune_rounded,
      commands: [
        _CommandItem(
          title: 'Lanterna',
          examples: [
            '"Ligar lanterna" / "Acender a luz" / "Iluminar"',
            '"Desligar lanterna" / "Apagar a luz"',
          ],
        ),
        _CommandItem(
          title: 'Volume de Mídia',
          examples: [
            '"Aumentar volume" / "Mais alto"',
            '"Diminuir volume" / "Mais baixo"',
            '"Volume no máximo" / "Potência máxima"',
          ],
        ),
        _CommandItem(
          title: 'Câmera, Bateria & Bluetooth',
          examples: [
            '"Abrir câmera" / "Tirar foto"',
            '"Nível da bateria" / "Carga"',
            '"Ativar Bluetooth" / "Conectar fone"',
          ],
        ),
      ],
    ),
    _CommandCategory(
      name: 'Cronômetro Interno',
      icon: Icons.timer_outlined,
      commands: [
        _CommandItem(
          title: 'Controle de Tempo',
          examples: [
            '"Iniciar cronômetro" / "Continuar cronômetro"',
            '"Pausar cronômetro" / "Parar cronômetro"',
            '"Tempo do cronômetro" / "Status do cronômetro"',
            '"Zerar cronômetro" / "Resetar cronômetro"',
          ],
        ),
      ],
    ),
    _CommandCategory(
      name: 'Agenda & Pesquisa Web',
      icon: Icons.event_note_outlined,
      commands: [
        _CommandItem(
          title: 'Criar Compromisso no Calendário',
          examples: [
            '"Me lembre de [assunto]"',
            '"Agendar [assunto]"',
            '"Marcar compromisso [assunto]"',
          ],
        ),
        _CommandItem(
          title: 'Busca na Internet',
          examples: [
            '"Pesquise sobre [tema]"',
            '"Busque por [tema]"',
            '"Faça uma busca nível 3 [tema]"',
          ],
        ),
      ],
    ),
    _CommandCategory(
      name: 'Relógio, Sistema & Personalidade',
      icon: Icons.psychology_outlined,
      commands: [
        _CommandItem(
          title: 'Hora, Data & Diagnóstico',
          examples: [
            '"Que horas são?" / "Horas"',
            '"Que dia é hoje?" / "Data"',
            '"Status" / "Sistema"',
          ],
        ),
        _CommandItem(
          title: 'Interação & Easter Eggs',
          examples: [
            '"Conte uma piada" / "Me faça rir"',
            '"Quem é o chefe?" / "Quem é seu criador?"',
            '"Ativar armas" / "Modo de combate"',
          ],
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      itemCount: _categories.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF0D0D0D),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF262626)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.auto_awesome, color: Colors.white, size: 18),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Fale naturalmente: você pode usar vocativos e expressões como "Ei sexta-feira, por favor...", "bota", "abre" ou "aí pra mim" antes ou depois de qualquer comando.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12.5,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final category = _categories[index - 1];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF1F1F1F)),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              initiallyExpanded: index == 1,
              iconColor: Colors.white,
              collapsedIconColor: Colors.white54,
              leading: Icon(category.icon, color: Colors.white, size: 20),
              title: Text(
                category.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              children: category.commands.map((cmd) {
                return Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cmd.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: cmd.examples.map((ex) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFF141414),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFF2A2A2A)),
                            ),
                            child: Text(
                              ex,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontFamily: 'monospace',
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      if (cmd.note != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          cmd.note!,
                          style: const TextStyle(
                            color: Colors.white38,
                            fontSize: 11.5,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
}