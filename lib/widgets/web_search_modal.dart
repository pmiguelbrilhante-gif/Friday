import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebSearchModal extends StatefulWidget {
  final String query;
  final Future<void> Function(String text) onResultExtracted;
  final VoidCallback onCloseStopVoice;

  const WebSearchModal({
    super.key,
    required this.query,
    required this.onResultExtracted,
    required this.onCloseStopVoice,
  });

  @override
  State<WebSearchModal> createState() => _WebSearchModalState();
}

class _WebSearchModalState extends State<WebSearchModal> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _hasScanned = false;
  String _scanStatus = 'Acessando rede global...';

  @override
  void initState() {
    super.initState();
    final searchUrl =
        'https://www.google.com/search?q=${Uri.encodeComponent(widget.query)}&hl=pt-BR';

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF040A10))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) {
              setState(() {
                _isLoading = true;
                _scanStatus = 'Carregando dados...';
              });
            }
          },
          onPageFinished: (_) async {
            if (mounted) {
              setState(() {
                _isLoading = false;
                _scanStatus = 'Escaneando resposta...';
              });
            }
            if (!_hasScanned) {
              _hasScanned = true;

              await Future.delayed(const Duration(milliseconds: 2200));
              await _scanAndReadPage();
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(searchUrl));
  }

  Future<void> _scanAndReadPage() async {
    const jsExtractor = '''
      (function() {
        function limparTexto(txt) {
          return (txt || '')
            .replace(/Pergunte o que quiser/gi, '')
            .replace(/Wikipedia\\s*\\+?\\d*/gi, '')
            .replace(/Mostrar mais/gi, '')
            .replace(/Ouvir/gi, '')
            .replace(/\\s+/g, ' ')
            .trim();
        }

        // 1. Tenta capturar blocos principais de resposta / Visão Geral de IA / Destaque
        const blocosPrioritarios = [
          '[data-attrid="wa:/description"]',
          '.hgKElc',
          '.IZ6rdc',
          '.kno-rdesc span',
          '[data-md="61"]',
          '[data-tts="answers"]'
        ];

        for (let sel of blocosPrioritarios) {
          const el = document.querySelector(sel);
          if (el) {
            const texto = limparTexto(el.innerText);
            if (texto.length > 35) {
              return texto;
            }
          }
        }

        // 2. Fallback para Modo IA / Resultados principais: coleta parágrafos e itens de lista visíveis
        const containerPrincipal = document.querySelector('#rcnt, #center_col, main, body');
        if (containerPrincipal) {
          const blocos = containerPrincipal.querySelectorAll('p, li, .VwiC3b');
          const coletados = [];
          const vistos = new Set();

          for (let b of blocos) {
            if (b.closest('header, nav, footer, form, [role="navigation"]')) continue;
            const t = limparTexto(b.innerText);
            if (t.length > 35 && !vistos.has(t)) {
              vistos.add(t);
              coletados.push(t);
            }
            if (coletados.join(' ').length >= 1600) break;
          }

          if (coletados.length > 0) {
            return coletados.join(' ');
          }
        }

        return '';
      })();
    ''';

    try {
      final rawResult =
          await _controller.runJavaScriptReturningResult(jsExtractor);
      String extracted = rawResult.toString();

      if (extracted.startsWith('"') && extracted.endsWith('"')) {
        extracted = jsonDecode(extracted).toString();
      }

      extracted = extracted.replaceAll(RegExp(r'\s+'), ' ').trim();

      if (!mounted) return;

      if (extracted.isNotEmpty && extracted != 'null') {
        setState(() => _scanStatus = 'Leitura ativa');
        await widget.onResultExtracted(extracted);
      } else {
        setState(() => _scanStatus = 'Exibindo resultados na tela');
        await widget.onResultExtracted(
            'Exibindo os resultados encontrados na tela, Senhor.');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _scanStatus = 'Exibindo resultados');
      }
    }
  }

  @override
  void dispose() {
    widget.onCloseStopVoice();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const cyan = Color(0xFF35E4E0);

    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      decoration: BoxDecoration(
        color: const Color(0xFF040A10),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border.all(color: cyan.withValues(alpha: 0.5), width: 1.2),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF0B1620),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(19)),
              border: Border(
                bottom: BorderSide(color: cyan.withValues(alpha: 0.3)),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.travel_explore, color: cyan, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PESQUISA: ${widget.query.toUpperCase()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: cyan,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        _scanStatus,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontFamily: 'monospace',
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.volume_off,
                      color: Colors.orangeAccent, size: 20),
                  tooltip: 'Silenciar leitura',
                  onPressed: widget.onCloseStopVoice,
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white70),
                  tooltip: 'Fechar janela',
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          if (_isLoading)
            const LinearProgressIndicator(
              color: cyan,
              backgroundColor: Color(0xFF0B1620),
              minHeight: 2,
            ),
          Expanded(
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(19)),
              child: WebViewWidget(
                controller: _controller,
                gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                  Factory<VerticalDragGestureRecognizer>(
                    () => VerticalDragGestureRecognizer(),
                  ),
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
