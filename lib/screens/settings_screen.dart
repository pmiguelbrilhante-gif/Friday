import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameCtrl = TextEditingController();
  final _homeAddressCtrl = TextEditingController();
  String _appVersion = '1.1.3';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final packageInfo = await PackageInfo.fromPlatform();
    _nameCtrl.text = prefs.getString('user_name') ?? 'senhor';
    _homeAddressCtrl.text = prefs.getString('home_address') ?? '';
    _appVersion = '${packageInfo.version} (build ${packageInfo.buildNumber})';
    if (mounted) setState(() {});
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'user_name',
      _nameCtrl.text.trim().isEmpty ? 'senhor' : _nameCtrl.text.trim(),
    );
    await prefs.setString(
      'home_address',
      _homeAddressCtrl.text.trim(),
    );
    if (mounted) Navigator.pop(context, true);
  }

 @override
  Widget build(BuildContext context) {
    const cyan = Color(0xFF35E4E0);
    return Scaffold(
      backgroundColor: const Color(0xFF040A10),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Configurações'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            const Text(
              'Como a Sexta-Feira deve chamar você?',
              style: TextStyle(color: cyan, fontSize: 13),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                border: const OutlineInputBorder(),
                hintText: 'ex: senhor, chefe...',
                hintStyle: const TextStyle(color: Colors.white30),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Endereço de Casa (Protocolo Casa):',
              style: TextStyle(color: cyan, fontSize: 13),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _homeAddressCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                border: const OutlineInputBorder(),
                hintText: 'Rua Nº, Cidade/Estado',
                hintStyle: const TextStyle(color: Colors.white30),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: cyan.withValues(alpha: 0.15),
                  side: const BorderSide(color: cyan),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Salvar', style: TextStyle(color: cyan)),
              ),
            ), // Fim do botão Salvar
            
            
            const SizedBox(height: 32),
            const Divider(color: Colors.white24),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.menu_book, color: cyan),
              title: const Text('Manual de Protocolos', style: TextStyle(color: Colors.white)),
              subtitle: const Text('Lista de comandos suportados', style: TextStyle(color: Colors.white54)),
              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white38, size: 16),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: const Color(0xFF0B1620),
                    title: const Text('Protocolos Operacionais', style: TextStyle(color: cyan)),
                    content: const SingleChildScrollView(
                      child: Text(
                        'COMANDOS BÁSICOS:\n'
                        '- "Horas" / "Data"\n'
                        '- "Ligar/Desligar Lanterna"\n'
                        '- "Nível da bateria"\n'
                        '- "Ativar bluetooth"\n'
                        '- "Tirar foto"\n\n'
                        'NAVEGAÇÃO E AGENDA:\n'
                        '- "Trace uma rota até [Local]"\n'
                        '- "Protocolo Casa"\n'
                        '- "Me lembre de [Compromisso]"\n\n'
                        'MÚSICA E MÍDIA:\n'
                        '- "Tocar [Música/Artista]"\n'
                        '- "Protocolo festa/conforto"\n'
                        '- "Aumentar/Diminuir volume"\n'
                        '- "Volume no máximo"\n\n'
                        'APLICATIVOS E FERRAMENTAS:\n'
                        '- "Abrir [Nome do App]"\n'
                        '- "Abrir carteira"\n'
                        '- "Pesquisar sobre [Tema]"\n'
                        '- "Iniciar/Pausar/Zerar cronômetro"\n'
                        '- "Enviar mensagem" (WhatsApp)',
                        style: TextStyle(color: Colors.white70, height: 1.4),
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('FECHAR', style: TextStyle(color: cyan)),
                      )
                    ],
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined, color: cyan),
              title: const Text('Política de Privacidade', style: TextStyle(color: Colors.white)),
              subtitle: const Text('Como seus dados e permissões são tratados', style: TextStyle(color: Colors.white54)),
              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white38, size: 16),
              onTap: () => _showLegalDialog(
                context,
                cyan,
                'Política de Privacidade',
                '1. Coleta e Armazenamento Local\n'
                'A assistente SEXTA-FEIRA (FRIDAY) foi projetada com foco em privacidade. Preferências como seu nome de tratamento e endereço residencial (Protocolo Casa) ficam armazenados exclusivamente na memória local do seu dispositivo e nunca são enviados a servidores externos.\n\n'
                '2. Uso do Microfone e Reconhecimento de Voz\n'
                'A detecção da palavra de ativação ("Sexta-feira") ocorre localmente no aparelho. O áudio capturado para comandos de voz é processado apenas para interpretar sua solicitação e não é gravado nem armazenado.\n\n'
                '3. Acesso a Contatos, Câmera e Hardware\n'
                '• Contatos: Acessados apenas sob demanda quando você solicita o envio de mensagens via WhatsApp.\n'
                '• Câmera/Lanterna, Bluetooth e Volume: Utilizados estritamente para executar comandos físicos solicitados por você.\n\n'
                '4. Pesquisas na Web\n'
                'Quando você solicita uma pesquisa na web, o termo buscado é carregado diretamente no navegador embutido do aplicativo para exibição e leitura dos resultados.\n\n'
                '5. Contato\n'
                'Em caso de dúvidas sobre privacidade ou suporte, entre em contato com o desenvolvedor Paulo Miguel Leão Brilhante.',
              ),
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined, color: cyan),
              title: const Text('Termos de Uso', style: TextStyle(color: Colors.white)),
              subtitle: const Text('Condições de utilização da assistente', style: TextStyle(color: Colors.white54)),
              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white38, size: 16),
              onTap: () => _showLegalDialog(
                context,
                cyan,
                'Termos de Uso',
                '1. Aceitação dos Termos\n'
                'Ao utilizar o aplicativo SEXTA-FEIRA (FRIDAY), você concorda com estes Termos de Uso.\n\n'
                '2. Natureza do Serviço\n'
                'A SEXTA-FEIRA é uma assistente virtual de automação pessoal que executa comandos locais e aciona aplicativos instalados no dispositivo Android por meio de integrações nativas.\n\n'
                '3. Responsabilidade do Usuário\n'
                '• Você é responsável por revisar mensagens, rotas de navegação e compromissos antes de confirmar o envio ou execução em aplicativos de terceiros (como WhatsApp, Google Maps e Google Agenda).\n'
                '• Não utilize comandos de voz ou interação visual de forma que comprometa sua segurança no trânsito ou em atividades de risco.\n\n'
                '4. Serviços de Terceiros\n'
                'O aplicativo interage com plataformas externas instaladas no seu dispositivo. O funcionamento dessas integrações depende da disponibilidade e das políticas dos respectivos aplicativos.\n\n'
                '5. Atualizações\n'
                'Novos protocolos e melhorias podem ser adicionados periodicamente em versões futuras.',
              ),
            ),
            const SizedBox(height: 24),
            const Divider(color: Colors.white12),
            const SizedBox(height: 12),
            Center(
              child: Column(
                children: [
                  const Text(
                    'SEXTA-FEIRA (FRIDAY)',
                    style: TextStyle(
                      color: cyan,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Versão $_appVersion',
                    style: const TextStyle(
                      color: Colors.white38,
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showLegalDialog(
    BuildContext context,
    Color cyan,
    String title,
    String content,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0B1620),
        title: Text(title, style: TextStyle(color: cyan)),
        content: SingleChildScrollView(
          child: Text(
            content,
            style: const TextStyle(color: Colors.white70, fontSize: 13.5, height: 1.5),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('FECHAR', style: TextStyle(color: cyan)),
          ),
        ],
      ),
    );
  }
}