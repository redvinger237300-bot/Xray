import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/glass_button.dart';

class SenderScreen extends StatefulWidget {
  const SenderScreen({super.key});

  @override
  State<SenderScreen> createState() => _SenderScreenState();
}

class _SenderScreenState extends State<SenderScreen> {
  List<dynamic> _senders = [];
  Map<String, dynamic>? _status;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/sender/list');
      final statusRes = await ApiService.get('/sender/status');
      if (mounted) {
        setState(() {
          _senders = res['senders'] ?? [];
          _status = statusRes;
        });
      }
    } catch (_) {}
    setState(() => _loading = false);
  }

  Future<void> _removeSender(String id) async {
    final res = await ApiService.delete('/sender/remove/$id');
    if (res['success'] == true) {
      _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sender dihapus', style: TextStyle(fontFamily: 'Orbitron', fontSize: 11)),
            backgroundColor: Color(0xFF8B0000),
          ),
        );
      }
    }
  }

  void _showAddSenderDialog() {
    final numberCtrl = TextEditingController();
    final sessionCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'TAMBAH SENDER PRIVATE',
          style: TextStyle(fontFamily: 'Orbitron', color: Color(0xFFCC0000), fontSize: 13, letterSpacing: 1),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Pasang nomor WA kamu sebagai sender. Nomor akan masuk ke pool global.',
              style: TextStyle(color: Colors.white54, fontSize: 11),
            ),
            const SizedBox(height: 16),
            _dialogField(controller: numberCtrl, hint: '62xxxxxxxxxx', label: 'Nomor WA'),
            const SizedBox(height: 10),
            _dialogField(controller: sessionCtrl, hint: 'Session JSON / creds...', label: 'Session Data', maxLines: 3),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('BATAL', style: TextStyle(color: Colors.white38)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final res = await ApiService.post('/sender/add-private', {
                'number': numberCtrl.text.trim(),
                'sessionData': sessionCtrl.text.trim(),
              });
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(
                    res['message'] ?? '',
                    style: const TextStyle(fontFamily: 'Orbitron', fontSize: 11),
                  ),
                  backgroundColor: res['success'] == true ? const Color(0xFF006622) : const Color(0xFF8B0000),
                ));
              }
              _load();
            },
            child: const Text('TAMBAH', style: TextStyle(color: Color(0xFFCC0000), fontFamily: 'Orbitron')),
          ),
        ],
      ),
    );
  }

  Widget _dialogField({
    required TextEditingController controller,
    required String hint,
    required String label,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white, fontSize: 12),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white38, fontSize: 11),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24, fontSize: 11),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0x44CC0000)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFCC0000)),
        ),
        filled: true,
        fillColor: const Color(0x1AFFFFFF),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final remaining = _status?['mySenderRemaining'] ?? 0;
    final limit = _status?['mySenderLimit'] ?? 2;
    final globalCount = _status?['globalSenderCount'] ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFFCC0000), size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'SENDER',
          style: TextStyle(fontFamily: 'Orbitron', color: Color(0xFFCC0000), fontSize: 14, letterSpacing: 2),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0x44CC0000)),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFCC0000), strokeWidth: 2))
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0x44CC0000)),
                      color: const Color(0x1AFF0000),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _statItem('GLOBAL', '$globalCount', Icons.public),
                        _statItem('JATAH', '$remaining/$limit', Icons.send),
                        _statItem('TOTAL', '${_senders.length}', Icons.list),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlassButton(
                    label: 'TAMBAH SENDER PRIVATE',
                    icon: Icons.add,
                    onTap: _showAddSenderDialog,
                  ),
                  const SizedBox(height: 20),
                  const Text('SENDER LIST', style: TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 2)),
                  const SizedBox(height: 10),
                  Expanded(
                    child: _senders.isEmpty
                        ? const Center(
                            child: Text('Belum ada sender', style: TextStyle(color: Colors.white38, fontSize: 12)),
                          )
                        : ListView.separated(
                            itemCount: _senders.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (_, i) {
                              final s = _senders[i];
                              final isActive = s['isActive'] == true;
                              return Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0x44CC0000)),
                                  color: const Color(0x1AFFFFFF),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isActive ? const Color(0xFF00CC44) : Colors.red,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            s['number']?.toString() ?? '-',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontFamily: 'Orbitron',
                                              fontSize: 12,
                                            ),
                                          ),
                                          Text(
                                            'Owner: ${s['ownerName'] ?? '-'} • Used: ${s['usageCount'] ?? 0}×',
                                            style: const TextStyle(color: Colors.white38, fontSize: 10),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Color(0xFFCC0000), size: 18),
                                      onPressed: () => _removeSender(s['id'].toString()),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _statItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFFCC0000), size: 18),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontFamily: 'Orbitron', fontSize: 14, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 9, letterSpacing: 1)),
      ],
    );
  }
}
