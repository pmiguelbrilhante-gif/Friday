import 'dart:io';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:installed_apps/installed_apps.dart';
import 'package:installed_apps/app_info.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum EdithState { normal, aguardandoNomeContato, aguardandoMensagem, aguardandoConfirmacao }

class _IntentRoute {
  final RegExp pattern;
  final Future<CommandResponse> Function(RegExpMatch match, String rawCommand) handler;

  _IntentRoute(String regex, this.handler)
      : pattern = RegExp(regex, caseSensitive: false);
}

class LocalBrainService {
  final String userName;
  final String homeAddress;

  EdithState _estadoAtual = EdithState.normal;
  String _nomePendente = '';
  String _numeroPendente = '';
  String _mensagemPendente = '';

  LocalBrainService({required this.userName, this.homeAddress = ''});

  // cronometro
  static final Stopwatch _cronometro = Stopwatch();

  String _formatarCronometro(Duration duration) {
    int h = duration.inHours;
    int m = duration.inMinutes.remainder(60);
    int s = duration.inSeconds.remainder(60);

    String res = "";
    if (h > 0) res += "$h ${h == 1 ? 'hora' : 'horas'}, ";
    if (m > 0) res += "$m ${m == 1 ? 'minuto' : 'minutos'} e ";
    res += "$s ${s == 1 ? 'segundo' : 'segundos'}";
    return res;
  }

  String _removerAcentos(String text) {
    return text
        .replaceAll(RegExp(r'[áàâãä]'), 'a')
        .replaceAll(RegExp(r'[éèêë]'), 'e')
        .replaceAll(RegExp(r'[íìîï]'), 'i')
        .replaceAll(RegExp(r'[óòôõö]'), 'o')
        .replaceAll(RegExp(r'[úùûü]'), 'u')
        .replaceAll(RegExp(r'[ç]'), 'c');
  }

  String _normalizarComando(String raw) {
    String limpo = _removerAcentos(raw.toLowerCase().trim());

    // remove pontuação 
    limpo = limpo.replaceAll(RegExp(r'[?!.,;]'), ' ');

    // remove palavras sem afetar o comando principal
    limpo = limpo.replaceAll(
      RegExp(
        r'\b(sexta-feira|sexta feira|sexta|ei|ola|oi|por favor|pfv|por gentileza|faz favor|faz o favor|consegue|pode|poderia|pra mim|para mim|ai|mano|cara|brother|velho|entao|tipo)\b',
      ),
      ' ',
    );

    return limpo.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  Future<CommandResponse> processCommand(String text) async {
    final comandoBruto = text.toLowerCase().trim();
    final comandoNormalizado = _normalizarComando(text);


    // Fluxo de memória do Whatsapp
    
    if (_estadoAtual == EdithState.aguardandoConfirmacao) {
      if (RegExp(r'\b(enviar|sim|pode mandar|manda|pode enviar|confirma|positivo|beleza|ok)\b')
          .hasMatch(comandoNormalizado)) {
        _estadoAtual = EdithState.normal;
        return CommandResponse(
          text: 'Preparando envio para $_nomePendente, Senhor.',
          hasAction: true,
          functionName: 'send_whatsapp_message',
          args: {'phone': _numeroPendente, 'text': _mensagemPendente},
          keepListening: false,
        );
      } else if (RegExp(r'\b(descartar|nao|cancela|cancelar|aborta|esquece|deixa)\b')
          .hasMatch(comandoNormalizado)) {
        _estadoAtual = EdithState.normal;
        return CommandResponse(
          text: 'Envio abortado, Senhor. Como posso ajudar agora?',
          hasAction: false,
          keepListening: false,
        );
      } else {
        return CommandResponse(
          text: 'Desculpe, Senhor. Devo enviar a mensagem para $_nomePendente ou descartar?',
          hasAction: false,
          keepListening: true,
        );
      }
    }

    if (_estadoAtual == EdithState.aguardandoMensagem) {
      _mensagemPendente = text.trim();
      _estadoAtual = EdithState.aguardandoConfirmacao;
      return CommandResponse(
        text: 'A mensagem para $_nomePendente é: "$_mensagemPendente". Devo enviar, Senhor?',
        hasAction: false,
        keepListening: true,
      );
    }

    if (_estadoAtual == EdithState.aguardandoNomeContato) {
      if (RegExp(r'\b(cancelar|cancela|esquece|deixa pra la|aborta)\b').hasMatch(comandoNormalizado)) {
        _estadoAtual = EdithState.normal;
        return CommandResponse(text: 'Cancelado, Senhor.', hasAction: false, keepListening: false);
      }

      String nomeFalado = _removerAcentos(comandoBruto);
      final status = await FlutterContacts.permissions.request(PermissionType.read);

      if (status == PermissionStatus.granted) {
        List<Contact> contatos = await FlutterContacts.getAll(properties: {ContactProperty.phone});
        Contact? contatoEncontrado;

        for (var c in contatos) {
          String nomeAgenda = _removerAcentos((c.displayName ?? '').toLowerCase());
          if (nomeAgenda.isNotEmpty && (nomeAgenda.contains(nomeFalado) || nomeFalado.contains(nomeAgenda))) {
            contatoEncontrado = c;
            break;
          }
        }

        if (contatoEncontrado != null && contatoEncontrado.phones.isNotEmpty) {
          String numeroLimpo = contatoEncontrado.phones.first.number.replaceAll(RegExp(r'[^0-9+]'), '');
          if (!numeroLimpo.startsWith('+') && numeroLimpo.length >= 10) {
            numeroLimpo = '+55$numeroLimpo';
          }
          _numeroPendente = numeroLimpo;
          _nomePendente = contatoEncontrado.displayName ?? 'Contato';
          _estadoAtual = EdithState.aguardandoMensagem;

          return CommandResponse(
            text: 'Contato de $_nomePendente localizado. O que deseja dizer?',
            hasAction: false,
            keepListening: true,
          );
        } else {
          return CommandResponse(
            text: 'Não encontrei esse nome na agenda. Pode repetir?',
            hasAction: false,
            keepListening: true,
          );
        }
      } else {
        _estadoAtual = EdithState.normal;
        return CommandResponse(text: 'Permissão negada.', hasAction: false);
      }
    }

   
    // Linguagem natural

    final List<_IntentRoute> rotas = [
      // WHATSAPP
      _IntentRoute(
        r'\b(enviar|mandar|manda|envia)\s+(uma\s+)?mensagem\b|\bmensagem\s+(no|pelo|via)\s+(whatsapp|zap|whats)\b',
        (m, raw) async {
          _estadoAtual = EdithState.aguardandoNomeContato;
          return CommandResponse(
            text: 'Para quem deseja enviar a mensagem, Senhor?',
            hasAction: false,
            keepListening: true,
          );
        },
      ),

      // HORAS, DATA, STATUS
      _IntentRoute(
        r'\b(que\s+horas\s+sao|horas|horario)\b',
        (m, raw) async {
          final agora = DateTime.now();
          final horaFormatada = '${agora.hour.toString().padLeft(2, '0')}:${agora.minute.toString().padLeft(2, '0')}';
          return CommandResponse(text: 'Agora são exatamente $horaFormatada, Senhor.');
        },
      ),
      _IntentRoute(
        r'\b(que\s+dia\s+e\s+hoje|data\s+de\s+hoje|data)\b',
        (m, raw) async {
          final agora = DateTime.now();
          const dias = ['segunda-feira', 'terça-feira', 'quarta-feira', 'quinta-feira', 'sexta-feira', 'sábado', 'domingo'];
          final diaSemana = dias[agora.weekday - 1];
          return CommandResponse(text: 'Hoje é $diaSemana, ${agora.day} do ${agora.month} de ${agora.year}, Senhor.');
        },
      ),
      _IntentRoute(
        r'\b(status|sistema)\b',
        (m, raw) async => CommandResponse(
          text: 'Sistemas operacionais estáveis. Operando com máxima eficiência e latência zero, Senhor.',
        ),
      ),

      // MÚSICAS
      _IntentRoute(
        r'\b(tocar|toca|colocar|coloca|bota)\s+(o\s+)?louvor(\s+top)?\b|\b(tocar|toca|colocar|bota)\s+efesios\b',
        (m, raw) async => CommandResponse(
          text: 'Conectando à sua espiritualidade. Iniciando o louvor, Senhor.',
          hasAction: true,
          functionName: 'play_worship',
        ),
      ),
      _IntentRoute(
        r'\bprotocolo\s+(lancar\s+a\s+braba|conforto)\b',
        (m, raw) async => CommandResponse(
          text: 'Preparando a braba, Senhor. Iniciando a faixa top.',
          hasAction: true,
          functionName: 'play_song',
        ),
      ),
      _IntentRoute(
        r'\b(ativar\s+)?(protocolo|modo)\s+festa\b',
        (m, raw) async => CommandResponse(
          text: 'Ativando o protocolo festa. Iniciando a seleção musical no YouTube Music.',
          hasAction: true,
          functionName: 'play_party_music',
        ),
      ),
      _IntentRoute(
        r'\b(?:tocar|toca|colocar|coloca|bota)\b(?:\s+(.+))?$',
        (m, raw) async {
          String musica = (m.group(1) ?? '').replaceAll(RegExp(r'^(a|o|uma)\s+'), '').trim();
          if (musica.isEmpty || musica == 'musica' || musica == 'som') {
            return CommandResponse(
              text: 'Abrindo o reprodutor de áudio, Senhor.',
              hasAction: true,
              functionName: 'play_ytmusic',
            );
          }
          return CommandResponse(
            text: 'Buscando por $musica, Senhor.',
            hasAction: true,
            functionName: 'search_music',
            args: {'query': musica},
          );
        },
      ),

      // PIADAS
      _IntentRoute(
        r'\b(quem\s+e\s+o\s+chefe|quem\s+e\s+seu\s+criador)\b',
        (m, raw) async => CommandResponse(text: 'Você é, Senhor. O gênio responsável por este sistema.'),
      ),
      _IntentRoute(
        r'\b(conte\s+uma\s+piada|piada|lanca\s+a\s+braba|me\s+faca\s+rir)\b',
        (m, raw) async {
          final piadas = [
            'Por que o computador foi ao médico? Porque ele estava com um vírus.',
            'Sabe por que o Tony Stark não usa o celular no cinema? Porque ele já tem a mim.',
            'O que um tera-byte disse para o outro? "Senhor, acho que estamos perdendo a nossa memória."',
            'Qual é o animal mais antigo da internet? O dinossauro do Google Chrome, Senhor.',
            'Sabe qual é a diferença entre hardware e software? O hardware é a parte que você chuta, o software é a parte que você xinga.',
            'Por que o teclado não consegue dormir à noite? Porque ele trabalha em dois turnos... digo, em dois shifts, Senhor.',
            'O que o Wi-Fi falou para o seu celular? "Sinto que temos uma forte conexão, Senhor."',
            'Por que o desenvolvedor faliu? Porque ele limpou todo o seu cache.',
            'Senhor, sabe como um programador toma banho? Usando C-sharp.',
            'Por que o Homem de Ferro não confia muito na nuvem? Porque ele prefere tudo blindado em discos de titânio.',
            'O que a placa-mãe disse para o processador? "Senhor, parece que o clima esquentou entre nós."'
          ];
          piadas.shuffle();
          return CommandResponse(text: piadas.first);
        },
      ),
      _IntentRoute(
        r'\b(ativar\s+armas|modo\s+de\s+combate)\b',
        (m, raw) async => CommandResponse(text: 'Sim Senhor, sistemas de armamento estão ativados e operacionais.'),
      ),

      // NAVEGAÇÃO
      _IntentRoute(
        r'\b(protocolo\s+casa|ir\s+para\s+casa|voltar\s+para\s+casa|rota\s+para\s+casa)\b',
        (m, raw) async {
          if (homeAddress.isNotEmpty) {
            return CommandResponse(
              text: 'Protocolo Casa ativado. Calculando a melhor rota para a base, Senhor.',
              hasAction: true,
              functionName: 'start_navigation',
              args: {'destination': homeAddress},
            );
          }
          return CommandResponse(
            text: 'Senhor, o seu endereço de casa ainda não foi cadastrado nas Configurações.',
          );
        },
      ),
      _IntentRoute(
        r'\b(?:trace\s+uma\s+rota\s+ate|tracar\s+rota\s+ate|traca\s+uma\s+rota\s+para|navegar\s+para|me\s+leve\s+para|rota\s+para)\s+(.+)',
        (m, raw) async {
          String destino = m.group(1)!.trim();
          return CommandResponse(
            text: 'Traçando rota para $destino, Senhor.',
            hasAction: true,
            functionName: 'start_navigation',
            args: {'destination': destino},
          );
        },
      ),
      _IntentRoute(
        r'\b(abrir\s+(o\s+)?mapa|mapa|gps|navegacao)\b',
        (m, raw) async => CommandResponse(
          text: 'Iniciando o sistema de navegação por satélite, Senhor.',
          hasAction: true,
          functionName: 'open_maps',
        ),
      ),

      // CÂMERA, LANTERNA, BATERIA, BLUETOOTH
      _IntentRoute(
        r'\b(abrir\s+(a\s+)?camera|camera|tirar\s+foto)\b',
        (m, raw) async => CommandResponse(
          text: 'Acessando as lentes ópticas do dispositivo, Senhor.',
          hasAction: true,
          functionName: 'open_camera',
        ),
      ),
      _IntentRoute(
        r'\b(desligar|apagar|desliga|apaga)\s+(a\s+)?(lanterna|luz)\b',
        (m, raw) async => CommandResponse(
          text: 'Apagando a luz, Senhor.',
          hasAction: true,
          functionName: 'toggle_flashlight_off',
        ),
      ),
      _IntentRoute(
        r'\b(ligar|acender|liga|acende|iluminar)\s*(a\s+)?(lanterna|luz)?\b',
        (m, raw) async => CommandResponse(
          text: 'Acendendo a iluminação auxiliar, Senhor.',
          hasAction: true,
          functionName: 'toggle_flashlight_on',
        ),
      ),
      _IntentRoute(
        r'\b(nivel\s+(da\s+|de\s+)?)?(bateria|energia)\b',
        (m, raw) async => CommandResponse(
          text: 'Fazendo a leitura dos sensores de energia, Senhor...',
          hasAction: true,
          functionName: 'check_battery',
        ),
      ),
      _IntentRoute(
        r'\b(ativar\s+|abrir\s+)?bluetooth\b|\bconectar\s+fone\b',
        (m, raw) async => CommandResponse(
          text: 'Acessando configurações de rádio Bluetooth, Senhor.',
          hasAction: true,
          functionName: 'open_bluetooth',
        ),
      ),

      // PESQUISA WEB
      _IntentRoute(
        r'\b(?:pesquisar\s+sobre|fazer\s+uma\s+pesquisa\s+sobre|fazer\s+uma\s+pesquisa|faca\s+uma\s+busca\s+nivel\s+3|pesquise\s+sobre|pesquisa\s+sobre|busque\s+por|buscar\s+por)\s+(.+)',
        (m, raw) async {
          String query = m.group(1)!.trim();
          return CommandResponse(
            text: 'Iniciando varredura global na internet por $query.',
            hasAction: true,
            functionName: 'web_search',
            args: {'query': query},
          );
        },
      ),

      // VOLUME
      _IntentRoute(
        r'\b(volume\s+no\s+maximo|potencia\s+maxima|tudo\s+no\s+tal[oa])\b',
        (m, raw) async => CommandResponse(
          text: 'Atenção aos tímpanos. Potência máxima ativada.',
          hasAction: true,
          functionName: 'volume_max',
        ),
      ),
      _IntentRoute(
        r'\b(aumentar\s+(o\s+)?volume|mais\s+alto|aumenta\s+(o\s+)?volume|sobe\s+(o\s+)?volume)\b',
        (m, raw) async => CommandResponse(
          text: 'Aumentando a potência do áudio, Senhor.',
          hasAction: true,
          functionName: 'volume_up',
        ),
      ),
      _IntentRoute(
        r'\b(diminuir\s+(o\s+)?volume|mais\s+baixo|abaixa\s+(o\s+)?volume|baixa\s+(o\s+)?volume)\b',
        (m, raw) async => CommandResponse(
          text: 'Reduzindo a potência do áudio, Senhor.',
          hasAction: true,
          functionName: 'volume_down',
        ),
      ),

      // CRONÔMETRO INTERNO
      _IntentRoute(
        r'\b(iniciar|comecar|continuar)\s+(o\s+)?cronometro\b',
        (m, raw) async {
          _cronometro.start();
          return CommandResponse(text: 'Cronômetro iniciado, Senhor.');
        },
      ),
      _IntentRoute(
        r'\b(pausar|parar)\s+(o\s+)?cronometro\b',
        (m, raw) async {
          _cronometro.stop();
          return CommandResponse(text: 'Cronômetro pausado em ${_formatarCronometro(_cronometro.elapsed)}.');
        },
      ),
      _IntentRoute(
        r'\b(zerar|resetar)\s+(o\s+)?cronometro\b',
        (m, raw) async {
          _cronometro.reset();
          _cronometro.stop();
          return CommandResponse(text: 'Cronômetro zerado e parado, Senhor.');
        },
      ),
      _IntentRoute(
        r'\b(tempo\s+do|quanto\s+tempo\s+no|status\s+do)\s+cronometro\b',
        (m, raw) async {
          if (_cronometro.isRunning) {
            return CommandResponse(text: 'O cronômetro está rodando. Tempo atual de ${_formatarCronometro(_cronometro.elapsed)}.');
          } else {
            return CommandResponse(text: 'O cronômetro está pausado em ${_formatarCronometro(_cronometro.elapsed)}.');
          }
        },
      ),

      // AGENDINHA
      _IntentRoute(
        r'\b(?:me\s+lembre\s+de|lembrar\s+de|marcar(?:\s+um)?\s+compromisso|agendar)\s+(.+)',
        (m, raw) async {
          String assunto = m.group(1)!.trim();
          return CommandResponse(
            text: 'Abrindo a sua matriz de agendamento para "$assunto", Senhor.',
            hasAction: true,
            functionName: 'add_calendar_event',
            args: {'title': assunto},
          );
        },
      ),

      // ABERTURA DE APLICATIVOS, E BANCOS
      _IntentRoute(
        r'\b(abrir\s+(a\s+)?carteira|pagar\s+por\s+aproximacao)\b',
        (m, raw) async => CommandResponse(
          text: 'Abrindo sua carteira digital para pagamento, Senhor.',
          hasAction: true,
          functionName: 'open_wallet',
        ),
      ),
      _IntentRoute(
        r'\b(?:abrir|abra|abre)\b(?:\s+(?:o\s+|a\s+|o\s+aplicativo\s+|o\s+app\s+)?(.+))?$',
        (m, raw) async => await _resolverAberturaApp(m.group(1) ?? ''),
      ),
    ];

  
    for (final rota in rotas) {
      final match = rota.pattern.firstMatch(comandoNormalizado);
      if (match != null) {
        return await rota.handler(match, text);
      }
    }

    // CUMPRIMENTOS / SAUDAÇÕES
    if (comandoNormalizado.isEmpty ||
        RegExp(r'\b(boa\s+tarde|boa\s+noite|bom\s+dia)\b').hasMatch(comandoNormalizado)) {
      final cumprimentos = [
        'Olá, $userName. Todos os sistemas operando perfeitamente.',
        'Saudações, Senhor. Protocolos iniciados. Como posso ajudar?',
        'À sua disposição, Senhor. Em que projeto vamos trabalhar agora?',
        'Sistemas online e aguardando suas ordens, $userName.',
        'Sistemas de voz ativados. Como posso facilitar o seu dia, Senhor?',
        'Bem-vindo de volta, Senhor. O que temos na agenda para hoje?'
      ];
      cumprimentos.shuffle();
      return CommandResponse(text: cumprimentos.first);
    }

    return CommandResponse(
      text: 'Desculpe, Senhor. Esse comando não está nos meus protocolos locais.',
      hasAction: false,
    );
  }

  
  Future<CommandResponse> _resolverAberturaApp(String alvoBruto) async {
    String nomeAppFalado = _removerAcentos(alvoBruto).trim();

    if (nomeAppFalado.isEmpty) {
      return CommandResponse(text: 'Qual aplicativo deseja que eu abra, Senhor?', hasAction: false);
    }

    if (RegExp(r'\b(banco\s+)?inter\b').hasMatch(nomeAppFalado)) {
      return CommandResponse(
        text: 'Acessando o seu sistema financeiro (Inter), Senhor.',
        hasAction: true,
        functionName: 'open_inter',
      );
    }
    if (RegExp(r'\b(banco\s+)?nubank\b').hasMatch(nomeAppFalado)) {
      return CommandResponse(
        text: 'Acessando o seu sistema financeiro (Nubank), Senhor.',
        hasAction: true,
        functionName: 'open_nubank',
      );
    }

    // Apelidos comuns pra deixar a conversa natural
    final apelidos = {
      'zap': 'whatsapp',
      'whats': 'whatsapp',
      'insta': 'instagram',
      'face': 'facebook',
      'yt': 'youtube',
      'yt music': 'youtube music',
    };
    final termoBusca = apelidos[nomeAppFalado] ?? nomeAppFalado;

    if (Platform.isAndroid) {
      List<AppInfo> apps = await InstalledApps.getInstalledApps(excludeSystemApps: false, withIcon: false);
      AppInfo? appEncontrado;

      for (var app in apps) {
        if (_removerAcentos(app.name.toLowerCase()) == termoBusca) {
          appEncontrado = app;
          break;
        }
      }

      if (appEncontrado == null) {
        for (var app in apps) {
          if (_removerAcentos(app.name.toLowerCase()).startsWith(termoBusca)) {
            appEncontrado = app;
            break;
          }
        }
      }

      if (appEncontrado == null) {
        for (var app in apps) {
          if (_removerAcentos(app.name.toLowerCase()).contains(termoBusca)) {
            appEncontrado = app;
            break;
          }
        }
      }

      if (appEncontrado != null) {
        return CommandResponse(
          text: 'Abrindo ${appEncontrado.name}, Senhor.',
          hasAction: true,
          functionName: 'open_dynamic_app',
          args: {'package': appEncontrado.packageName},
        );
      } else {
        return CommandResponse(
          text: 'Senhor, não encontrei nenhum aplicativo chamado "$nomeAppFalado" instalado no celular.',
        );
      }
    } else if (Platform.isWindows) {
      return CommandResponse(
        text: 'Iniciando $termoBusca no sistema desktop, Senhor.',
        hasAction: true,
        functionName: 'open_dynamic_app_windows',
        args: {'app_name': termoBusca},
      );
    }

    return CommandResponse(text: 'Sistema não suportado para abertura de aplicativos.');
  }

  Future<String> reportActionResult(String functionName, String result) async {
    return result;
  }
}

class CommandResponse {
  final String? text;
  final bool hasAction;
  final String? functionName;
  final Map<String, dynamic>? args;
  final bool keepListening;

  CommandResponse({
    this.text,
    this.hasAction = false,
    this.functionName,
    this.args,
    this.keepListening = false,
  });
}