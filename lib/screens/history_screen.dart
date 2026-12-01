import 'package:flutter/material.dart';
import '../services/history_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<CommandLog> _logs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFromCache();
  }

  Future<void> _loadFromCache() async {
    final cached = await HistoryService.getCachedHistory();
    if (mounted) {
      setState(() {
        _logs = cached;
        _loading = false;
      });
    }
  }

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} às $h:$min';
  }

  Future<void> _confirmClear() async {
    const cyan = Color(0xFF35E4E0);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0B1620),
        title: const Text('Limpar Histórico', style: TextStyle(color: cyan)),
        content: const Text(
          'Deseja apagar todos os registros de comandos salvos no dispositivo e na nuvem?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCELAR', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('APAGAR', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await HistoryService.clearHistory();
      await _loadFromCache();
    }
  }

  @override
  Widget build(BuildContext context) {
    const cyan = Color(0xFF35E4E0);

    return Scaffold(
      backgroundColor: const Color(0xFF040A10),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Histórico de Comandos'),
        actions: [
          if (_logs.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              tooltip: 'Limpar histórico',
              onPressed: _confirmClear,
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: cyan))
          : _logs.isEmpty
              ? const Center(
                  child: Text(
                    'Nenhum comando registrado no cache ainda.',
                    style: TextStyle(color: Colors.white38, fontFamily: 'monospace'),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _logs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = _logs[index];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: cyan.withValues(alpha: 0.25)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                _formatDate(item.timestamp),
                                style: const TextStyle(
                                  color: Colors.white38,
                                  fontSize: 11,
                                  fontFamily: 'monospace',
                                ),
                              ),
                              const Spacer(),
                              Icon(
                                item.synced ? Icons.cloud_done : Icons.storage,
                                size: 14,
                                color: item.synced ? cyan : Colors.white30,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '> ${item.command}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.response,
                            style: const TextStyle(
                              color: cyan,
                              fontFamily: 'monospace',
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}