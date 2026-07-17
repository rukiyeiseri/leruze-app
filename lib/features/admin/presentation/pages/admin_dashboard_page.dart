import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/admin_service.dart';
import '../../data/models/admin_user_summary.dart';
import 'user_log_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  static const Color primary = Color(0xFF6F6DE8);

  late Future<List<AdminUserSummary>> _future;

  @override
  void initState() {
    super.initState();
    _future = AdminService.fetchAllUsersSummary();
  }

  Future<void> _refresh() async {
    setState(() => _future = AdminService.fetchAllUsersSummary());
    await _future;
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Bilinmiyor';
    return DateFormat('dd.MM.yyyy HH:mm').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        title: const Text('Yönetici Paneli'),
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<AdminUserSummary>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Kullanıcı verileri yüklenemedi:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final users = snapshot.data ?? [];
          if (users.isEmpty) {
            return const Center(child: Text('Henüz kayıtlı kullanıcı yok.'));
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: users.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) => _UserCard(
                user: users[index],
                formatDate: _formatDate,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => UserLogPage(user: users[index]),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard(
      {required this.user, required this.formatDate, required this.onTap});

  final AdminUserSummary user;
  final String Function(DateTime?) formatDate;
  final VoidCallback onTap;

  static const Color primary = Color(0xFF6F6DE8);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              blurRadius: 10,
              color: Colors.black.withOpacity(0.04),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.person_rounded, color: primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.adSoyad,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(user.email,
                          style: const TextStyle(
                              color: Colors.black54, fontSize: 13)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.black26),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                    child: _StatChip(label: 'Hedef', value: user.goalCount)),
                const SizedBox(width: 8),
                Expanded(
                    child: _StatChip(
                        label: 'Harcama', value: user.expenseCount)),
                const SizedBox(width: 8),
                Expanded(
                    child: _StatChip(label: 'Söz', value: user.promiseCount)),
              ],
            ),
            const SizedBox(height: 12),
            _InfoRow(
                icon: Icons.calendar_today_rounded,
                label: 'Kayıt: ${formatDate(user.createdAt)}'),
            const SizedBox(height: 4),
            _InfoRow(
                icon: Icons.access_time_rounded,
                label: 'Son aktif: ${formatDate(user.lastActiveAt)}'),
            const SizedBox(height: 4),
            _InfoRow(
                icon: Icons.smartphone_rounded,
                label:
                    '${user.deviceModel} • ${user.osVersion} • v${user.appVersion}'),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F0FC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text('$value',
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF6F6DE8))),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.black45),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 13, color: Colors.black54)),
      ],
    );
  }
}
