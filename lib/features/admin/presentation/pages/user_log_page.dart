import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/admin_service.dart';
import '../../data/models/admin_user_summary.dart';

class UserLogPage extends StatefulWidget {
  const UserLogPage({super.key, required this.user});

  final AdminUserSummary user;

  @override
  State<UserLogPage> createState() => _UserLogPageState();
}

class _UserLogPageState extends State<UserLogPage> {
  static const Color primary = Color(0xFF6F6DE8);

  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = AdminService.fetchLoginLog(widget.user.uid);
  }

  String _formatTimestamp(dynamic value) {
    if (value is! Timestamp) return 'Bilinmiyor';
    return DateFormat('dd.MM.yyyy HH:mm:ss').format(value.toDate());
  }

  String _typeLabel(String? type) {
    switch (type) {
      case 'sign_up':
        return 'Kayıt oldu';
      case 'active':
        return 'Uygulamayı açtı / giriş yaptı';
      default:
        return type ?? 'Bilinmiyor';
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        title: Text(user.adSoyad),
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailRow(label: 'E-posta', value: user.email),
                _DetailRow(label: 'UID', value: user.uid),
                _DetailRow(label: 'Platform', value: user.platform),
                _DetailRow(label: 'Cihaz', value: user.deviceModel),
                _DetailRow(label: 'İşletim Sistemi', value: user.osVersion),
                _DetailRow(label: 'Uygulama Sürümü', value: user.appVersion),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('Giriş / Aktivite Geçmişi',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return Text('Yüklenemedi: ${snapshot.error}');
              }
              final logs = snapshot.data ?? [];
              if (logs.isEmpty) {
                return const Text('Kayıtlı bir aktivite yok.');
              }
              return Column(
                children: logs.map((log) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.history_rounded,
                            size: 18, color: primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_typeLabel(log['type'] as String?),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13)),
                              Text(_formatTimestamp(log['timestamp']),
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.black54)),
                              if (log['deviceModel'] != null)
                                Text(
                                  '${log['deviceModel']} • ${log['osVersion'] ?? ''} • v${log['appVersion'] ?? ''}',
                                  style: const TextStyle(
                                      fontSize: 11, color: Colors.black38),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label,
                style:
                    const TextStyle(color: Colors.black54, fontSize: 13)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
