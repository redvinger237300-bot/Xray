import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/glass_button.dart';

class CrashScreen extends StatefulWidget {
  const CrashScreen({super.key});

  @override
  State<CrashScreen> createState() => _CrashScreenState();
}

class _CrashScreenState extends State<CrashScreen> {
  final _targetCtrl = TextEditingController();
  List<dynamic> _senders = [];
  String? _selectedSenderId;
  int _repeatCount = 5;
  bool _loading = false;
  bool _loadingSenders = true;
  String? _resultMsg;
  bool _resultSuccess = false;

  @override
  void initState() {
    super.initState();
    _loadSenders();
  }

  Future<void> _loadSenders() async {
    setState(() => _loadingSenders = true);
    try {
      final res = await ApiService.get('/sender/list');
      if (res['success'] == true) {
        setState(() {
          _senders = (res['senders'] as List).where((s) => s['isActive'] == true).toList();
        });
      }
    } catch (_) {}
    setState(() => _loadingSenders = false);
  }

  Future<void> _sendCrash() async {
    if (_targetCtrl.text.isEmpty) {
      _showSnack('Masukkan nomor target');
      return;
    }
    if (_selectedSenderId == null) {
      _showSnack('Pilih sender dulu');
      return;
    }

    setState(() {
      _loading = true;
      _resultMsg = null;
    });

    try {
      final res = await ApiService.post('/crash/send', {
        'targetNumber': _targetCtrl.text.trim(),
        'senderId': _selectedSenderId,
        'repeatCount': _repeatCount,
      });

      setState(() {
        _resultSuccess = res['success'] == true;
        _resultMsg = res['message'];
      });
    } catch (e) {
      setState(() {
        _resultSuccess = false;
        _resultMsg = 'Error: $e';
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontFamily: 'Orbitron', fontSize: 11)),
      backgroundColor: const Color(0xFF8B0000),
    ));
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
        title: const Text(
          'CRASH TOOL',
          style: TextStyle(fontFamily: 'Orbitron', color: Color(0xFFCC0000), fontSize: 14, letterSpacing: 2),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0x44CC0000)),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            // Target number input
            _buildLabel('TARGET NUMBER'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _targetCtrl,
              hint: '62xxxxxxxxxx',
              icon: Icons.phone_android,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 20),
            // Sender picker
            _buildLabel('PILIH SENDER'),
            const SizedBox(height: 8),
            _loadingSenders
                ? const Center(child: CircularProgressIndicator(color: Color(0xFFCC0000), strokeWidth: 2))
                : _senders.isEmpty
                    ? const Text('Belum ada sender aktif', style: TextStyle(color: Colors.white38, fontSize: 12))
                    : Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0x44CC0000)),
                          color: const Color(0x1AFFFFFF),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            dropdownColor: const Color(0xFF1A1A1A),
                            value: _selectedSenderId,
                            hint: const Text('Pilih sender...', style: TextStyle(color: Colors.white38, fontSize: 12)),
                            items: _senders.map<DropdownMenuItem<String>>((s) {
                              return DropdownMenuItem<String>(
                                value: s['id'].toString(),
                                child: Text(
                                  s['number'].toString(),
                                  style: const TextStyle(color: Colors.white, fontFamily: 'Orbitron', fontSize: 12),
                                ),
                              );
                            }).toList(),
                            onChanged: (v) => setState(() => _selectedSenderId = v),
                          ),
                        ),
                      ),
            const SizedBox(height: 20),
            // Repeat count
            _buildLabel('REPEAT COUNT: $_repeatCount×'),
            Slider(
              value: _repeatCount.toDouble(),
              min: 1,
              max: 20,
              divisions: 19,
              activeColor: const Color(0xFFCC0000),
              inactiveColor: const Color(0x44CC0000),
              onChanged: (v) => setState(() => _repeatCount = v.toInt()),
            ),
            const SizedBox(height: 30),
            // Send button
            GlassButton(
              label: _loading ? 'SENDING...' : 'SEND CRASH',
              icon: Icons.flash_on,
              onTap: _loading ? null : _sendCrash,
              isLoading: _loading,
            ),
            const SizedBox(height: 20),
            // Result
            if (_resultMsg != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: _resultSuccess
                      ? const Color(0x2200CC44)
                      : const Color(0x22CC0000),
                  border: Border.all(
                    color: _resultSuccess
                        ? const Color(0x8800CC44)
                        : const Color(0x88CC0000),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _resultSuccess ? Icons.check_circle_outline : Icons.error_outline,
                      color: _resultSuccess ? const Color(0xFF00CC44) : const Color(0xFFCC0000),
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _resultMsg!,
                        style: TextStyle(
                          color: _resultSuccess ? const Color(0xFF00CC44) : const Color(0xFFCC0000),
                          fontSize: 11,
                          fontFamily: 'Orbitron',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(
        text,
        style: const TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 2),
      );

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x44CC0000)),
        color: const Color(0x1AFFFFFF),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white, fontFamily: 'Orbitron', fontSize: 13),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white24, fontSize: 12),
          prefixIcon: Icon(icon, color: const Color(0xFFCC0000), size: 18),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}
