import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CommandLog {
  final String id;
  final String command;
  final String response;
  final DateTime timestamp;
  final bool synced;

  CommandLog({
    required this.id,
    required this.command,
    required this.response,
    required this.timestamp,
    this.synced = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'command': command,
        'response': response,
        'timestamp': timestamp.toIso8601String(),
        'synced': synced,
      };

  factory CommandLog.fromMap(Map<String, dynamic> map) => CommandLog(
        id: map['id'] ?? '',
        command: map['command'] ?? '',
        response: map['response'] ?? '',
        timestamp: DateTime.tryParse(map['timestamp'] ?? '') ?? DateTime.now(),
        synced: map['synced'] ?? false,
      );

  CommandLog copyWith({bool? synced}) => CommandLog(
        id: id,
        command: command,
        response: response,
        timestamp: timestamp,
        synced: synced ?? this.synced,
      );
}

class HistoryService {
  static const String _cacheKey = 'friday_command_history_cache';
  static const int _maxLocalItems = 150;

  static User? get _currentUser {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  /// leitura do cache local
  static Future<List<CommandLog>> getCachedHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheKey);
    if (raw == null || raw.isEmpty) return [];

    final List decoded = jsonDecode(raw);
    return decoded.map((e) => CommandLog.fromMap(e)).toList();
  }

  /// salva no cache e dispara sincronização em segundo plano
  static Future<void> addEntry(String command, String response) async {
    final list = await getCachedHistory();
    final entry = CommandLog(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      command: command,
      response: response,
      timestamp: DateTime.now(),
      synced: false,
    );

    list.insert(0, entry);
    if (list.length > _maxLocalItems) {
      list.removeRange(_maxLocalItems, list.length);
    }

    await _saveCache(list);

    // envia para a nuvem em segundo plano
    syncPendingToCloud();
  }

  /// envia os itens ainda não sincronizados (se o usuário tiver logado claro)
  static Future<void> syncPendingToCloud() async {
    final user = _currentUser;
    if (user == null) return;

    final list = await getCachedHistory();
    final pending = list.where((item) => !item.synced).toList();
    if (pending.isEmpty) return;

    try {
      final firestore = FirebaseFirestore.instance;
      final batch = firestore.batch();
      final userLogsRef = firestore
          .collection('users')
          .doc(user.uid)
          .collection('command_history');

      for (final item in pending) {
        batch.set(userLogsRef.doc(item.id), {
          ...item.toMap(),
          'synced': true,
        });
      }

      await batch.commit();

      final updated = list
          .map((item) => item.synced ? item : item.copyWith(synced: true))
          .toList();
      await _saveCache(updated);
    } catch (_) {
      
    }
  }

  /// restaura backup da nuvem quando conecta a conta em um outro dispositivo
  static Future<void> restoreFromCloud() async {
    final user = _currentUser;
    if (user == null) return;

    try {
      await syncPendingToCloud();

      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('command_history')
          .orderBy('timestamp', descending: true)
          .limit(_maxLocalItems)
          .get();

      if (snapshot.docs.isEmpty) return;

      final localList = await getCachedHistory();
      final existingIds = localList.map((e) => e.id).toSet();

      for (final doc in snapshot.docs) {
        final item = CommandLog.fromMap(doc.data()).copyWith(synced: true);
        if (!existingIds.contains(item.id)) {
          localList.add(item);
        }
      }

      localList.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      await _saveCache(localList);
    } catch (_) {}
  }

  static Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cacheKey);

    final user = _currentUser;
    if (user != null) {
      try {
        final col = FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('command_history');
        final snap = await col.get();
        final batch = FirebaseFirestore.instance.batch();
        for (final doc in snap.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      } catch (_) {}
    }
  }

  static Future<void> _saveCache(List<CommandLog> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _cacheKey,
      jsonEncode(list.map((e) => e.toMap()).toList()),
    );
  }
}