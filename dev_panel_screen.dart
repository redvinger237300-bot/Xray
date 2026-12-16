import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/glass_button.dart';

class DevPanelScreen extends StatefulWidget {
  const DevPanelScreen({super.key});

  @override
  State<DevPanelScreen> createState() => _DevPanelScreenState();
}

class _DevPanelScreenState extends State<DevPanelScreen> {
  Map<String, dynamic>? _stats;
  List<dynamic> _logs = [];
  List<dynamic> _senders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    try {
      final statsRes = await ApiService.get('/dev/stats');
      final logsRes = await ApiService.get('/dev/all-logs');
      final senderRes = await ApiService.get('/sender/list');
      if (mounted) {
        setState(() {
          _stats = statsRes['stats'];
          _logs = logsRes['logs'] ?? [];
          _senders = senderRes['senders'] ?? [];
        });
      }
    } catch (_) {}
    setState(() => _loading = false);
  }

  Future<void> _clearLogs() async {
    final res = await ApiService.delete('/dev/clear-logs');
    if (res['success'] == true) {
      _loadAll();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Log dihapus', style: TextStyle(fontFamily: 'Orbitron', fontSize: 11)),
          backgroundColor: Color(0xFF006622)),
        );
      }
    }
  }

  Future<void> _toggleMaintenance() async {
    final current = _stats?['appConfig']?['maintenanceMode'] ?? false;
    await ApiService.patch('/dev/config', {'maintenanceMode': !current});
    _loadAll();
  }

  Future<void> _toggleSender(String id) async {
    await ApiService.patch('/sender/toggle/$id', {});
    _loadAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFFCC0000), size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('DEV PANEL',
          style: TextStyle(fontFamily: 'Orbitron', color: Color(0xFFCC0000), fontSize: 14, letterSpacing: 2)),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.refresh, color: Colors.white38, size: 18), onPressed: _loadAll),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0x44CC0000)),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFCC0000), strokeWidth: 2))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats grid
                  if (_stats != null) ...[
                    const Text('STATISTIK', style: TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 2)),
                    const SizedBox(height: 10),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 2.2,
                      children: [
                        _statCard('TOTAL USER', '${_stats!['totalUsers']}'),
                        _statCard('ACTIVE USER', '${_stats!['activeUsers']}'),
                        _statCard('TOTAL SENDER', '${_stats!['totalSenders']}'),
                        _statCard('ACTIVE SENDER', '${_stats!['activeSenders']}'),
                        _statCard('TOTAL LOGS', '${_stats!['totalLogs']}'),
                        _statCard('MAINTENANCE', _stats!['appConfig']?['maintenanceMode'] == true ? 'ON' : 'OFF'),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                  // Controls
                  const Text('KONTROL', style: TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 2)),
                  const SizedBox(height: 10),
                  GlassButton(
                    label: _stats?['appConfig']?['maintenanceMode'] == true ? 'MATIKAN MAINTENANCE' : 'AKTIFKAN MAINTENANCE',
                    icon: Icons.build,
                    onTap: _toggleMaintenance,
                    color: const Color(0xFF8B4500),
                  ),
                  const SizedBox(height: 10),
                  GlassButton(
                    label: 'HAPUS SEMUA LOG',
                    icon: Icons.delete_sweep,
                    onTap: _clearLogs,
                    color: const Color(0xFF8B0000),
                  ),
                  const SizedBox(height: 20),
                  // Sender management
                  const Text('SENDER GLOBAL', style: TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 2)),
                  const SizedBox(height: 10),
                  ..._senders.map((s) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0x44CC0000)),
                      color: const Color(0x1AFFFFFF),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8, height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: s['isActive'] == true ? const Color(0xFF00CC44) : Colors.red,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            s['number']?.toString() ?? '-',
                            style: const TextStyle(color: Colors.white, fontFamily: 'Orbitron', fontSize: 11),
                          ),
                        ),
                        Text(
                          'Used: ${s['usageCount'] ?? 0}×',
                          style: const TextStyle(color: Colors.white38, fontSize: 10),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _toggleSender(s['id'].toString()),
                          child: Icon(
                            s['isActive'] == true ? Icons.toggle_on : Icons.toggle_off,
                            color: s['isActive'] == true ? const Color(0xFF00CC44) : Colors.white38,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                  )),
                  const SizedBox(height: 20),
                  // Recent logs
                  const Text('LOG TERBARU', style: TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 2)),
                  const SizedBox(height: 10),
                  ..._logs.reversed.take(10).map((l) => Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0x22CC0000)),
                      color: const Color(0x0AFFFFFF),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.flash_on, color: Color(0xFFCC0000), size: 12),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '→ ${l['targetNumber'] ?? '-'} by ${l['executedByName'] ?? '-'}',
                            style: const TextStyle(color: Colors.white54, fontSize: 10),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: l['status'] == 'delivered'
                                ? const Color(0x2200CC44)
                                : const Color(0x22FF8800),
                          ),
                          child: Text(
                            l['status']?.toString() ?? '-',
                            style: TextStyle(
                              color: l['status'] == 'delivered' ? const Color(0xFF00CC44) : const Color(0xFFFF8800),
                              fontSize: 9,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
                ],
              ),
            ),
    );
  }

  Widget _statCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0x44CC0000)),
        color: const Color(0x1AFFFFFF),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: const TextStyle(color: Color(0xFFCC0000), fontFamily: 'Orbitron', fontSize: 16, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Colors.white38, fontSize: 9, letterSpacing: 1)),
        ],
      ),
    );
  }
}
