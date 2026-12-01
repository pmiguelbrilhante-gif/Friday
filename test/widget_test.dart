import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sextafeira/services/history_service.dart';
import 'package:sextafeira/services/local_brain_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Testes de Integridade - SEXTA-FEIRA (FRIDAY)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Cache local grava, recupera e ordena comandos corretamente', () async {
      await HistoryService.addEntry('horas', 'Agora são 22:30, senhor.');
      await HistoryService.addEntry('protocolo casa', 'Iniciando rota para casa.');

      final history = await HistoryService.getCachedHistory();

      expect(history.length, 2);
      expect(history.first.command, 'protocolo casa');
      expect(history.first.synced, false);
      expect(history.last.command, 'horas');
    });

    test('Limpeza de histórico apaga todos os registros locais', () async {
      await HistoryService.addEntry('teste', 'resposta teste');
      expect((await HistoryService.getCachedHistory()).isNotEmpty, true);

      await HistoryService.clearHistory();
      final historyAfterClear = await HistoryService.getCachedHistory();

      expect(historyAfterClear.isEmpty, true);
    });

    test('Preferências do usuário (nome e endereço) persistem no cache', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', 'Paulo');
      await prefs.setString('home_address', 'Rua Teste, 123');

      expect(prefs.getString('user_name'), 'Paulo');
      expect(prefs.getString('home_address'), 'Rua Teste, 123');
    });
  });

  group('Testes do Cérebro Local (RegExp & Linguagem Natural)', () {
    late LocalBrainService brain;

    setUp(() {
      brain = LocalBrainService(
        userName: 'Paulo',
        homeAddress: 'Av. Constantino Nery, 1000',
      );
    });

    test('Ignora vocativos e gírias para tocar músicas e protocolos especiais', () async {
      final resMusica = await brain.processCommand('Ei sexta-feira, bota Arctic Monkeys aí pra mim por favor');
      expect(resMusica.functionName, 'search_music');
      expect(resMusica.args?['query'], 'arctic monkeys');

      final resLouvor = await brain.processCommand('Sexta, toca o louvor top');
      expect(resLouvor.functionName, 'play_worship');

      final resFesta = await brain.processCommand('Mano, ativa o modo festa aí');
      expect(resFesta.functionName, 'play_party_music');
    });

    test('Extrai destino dinâmico e reconhece Protocolo Casa com gírias', () async {
      final resCasa = await brain.processCommand('Oi sexta-feira, quero ir para casa por favor');
      expect(resCasa.functionName, 'start_navigation');
      expect(resCasa.args?['destination'], 'Av. Constantino Nery, 1000');

      final resDestino = await brain.processCommand('Sexta, me leve para o Amazonas Shopping');
      expect(resDestino.functionName, 'start_navigation');
      expect(resDestino.args?['destination'], 'o amazonas shopping');
    });

    test('Extrai assunto da agenda e termo de pesquisa web', () async {
      final resAgenda = await brain.processCommand('Sexta-feira, me lembre de estudar Flutter amanhã');
      expect(resAgenda.functionName, 'add_calendar_event');
      expect(resAgenda.args?['title'], 'estudar flutter amanha');

      final resBusca = await brain.processCommand('Por favor, pesquise sobre arquitetura limpa em Dart');
      expect(resBusca.functionName, 'web_search');
      expect(resBusca.args?['query'], 'arquitetura limpa em dart');
    });

    test('Controla o cronômetro interno e inicia fluxo do WhatsApp', () async {
      final resStart = await brain.processCommand('Sexta, iniciar cronômetro');
      expect(resStart.text, 'Cronômetro iniciado, Senhor.');

      final resStop = await brain.processCommand('pausar cronômetro');
      expect(resStop.text!.startsWith('Cronômetro pausado em'), true);

      final resZap = await brain.processCommand('Ei sexta-feira, manda uma mensagem no zap');
      expect(resZap.keepListening, true);
      expect(resZap.text, 'Para quem deseja enviar a mensagem, Senhor?');
    });

    test('Reconhece atalhos financeiros sem depender de plugins nativos', () async {
      final resNubank = await brain.processCommand('Sexta, abre o Nubank aí');
      expect(resNubank.functionName, 'open_nubank');

      final resInter = await brain.processCommand('Por favor, abrir o banco Inter');
      expect(resInter.functionName, 'open_inter');
    });
  });
}