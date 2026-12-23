import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'splash_screen.dart';
import 'app_shell.dart';

class RoleScreen extends StatefulWidget {
  const RoleScreen({super.key});

  @override
  State<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends State<RoleScreen> {
  String _serverUrl = kDefaultServerUrl;

  @override
  void initState() {
    super.initState();
    _loadUrl();
  }

  Future<void> _loadUrl() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _serverUrl = prefs.getString('fd_server_url') ?? kDefaultServerUrl);
    }
  }

  Future<void> _pickRole(String role) async {
    HapticFeedback.mediumImpact();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fd_role', role);
    await prefs.setString('fd_server_url', _serverUrl);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => AppShell(role: role, serverUrl: _serverUrl),
    ));
  }

  Future<void> _editServer() async {
    HapticFeedback.lightImpact();
    final ctl = TextEditingController(text: _serverUrl);
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Server URL Settings', style: TextStyle(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Enter your live FreshDrop PHP/MySQL domain (no trailing slash):', style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
            const SizedBox(height: 10),
            TextField(
              controller: ctl,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                hintText: 'https://freshdrop.zya.me',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctl.text.trim().replaceAll(RegExp(r'/+$'), '')),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF007FFD), foregroundColor: Colors.white),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (res != null && res.startsWith('http')) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('fd_server_url', res);
      if (mounted) setState(() => _serverUrl = res);
    }
  }

  Widget _roleCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> gradient,
    required VoidCallback onTap,
    required String badge,
    String? bgImage,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: gradient),
            boxShadow: [BoxShadow(color: gradient.last.withValues(alpha: 0.35), blurRadius: 20, offset: const Offset(0, 10))],
          ),
          child: Stack(
            children: [
              if (bgImage != null)
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.22,
                    child: Image.asset(bgImage, fit: BoxFit.cover),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(18)),
                      child: Icon(icon, color: Colors.white, size: 32),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(99)),
                            child: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                          ),
                          const SizedBox(height: 6),
                          Text(title, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 3),
                          Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.92), fontSize: 12.5)),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEAF4FF), Color(0xFFFFFFFF)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Image.asset('assets/images/logo.png', width: 38, height: 38),
                        const SizedBox(width: 10),
                        const Text('FreshDrop', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF002E6E))),
                      ],
                    ),
                    IconButton(
                      onPressed: _editServer,
                      tooltip: 'Server URL Settings',
                      icon: const Icon(Icons.settings_outlined, color: Color(0xFF002E6E)),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Stack(
                    alignment: Alignment.bottomLeft,
                    children: [
                      Image.asset('assets/images/hero.jpg', height: 155, width: double.infinity, fit: BoxFit.cover),
                      Container(
                        height: 155,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, const Color(0xFF002E6E).withValues(alpha: 0.78)],
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Choose How to Continue', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800)),
                            Text('20L Jars • Bottles • Tankers • Live Map & Masked Calls', style: TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _roleCard(
                  badge: 'ORDER WATER',
                  title: 'Login as Customer',
                  subtitle: 'Order 20L jars, bottles, tankers, Lucky Draw, live chat & track deliveries.',
                  icon: Icons.water_drop_rounded,
                  gradient: const [Color(0xFF06ABFF), Color(0xFF005BD1)],
                  onTap: () => _pickRole('customer'),
                  bgImage: 'assets/images/hero.jpg',
                ),
                const SizedBox(height: 16),
                _roleCard(
                  badge: 'DELIVERY PARTNER',
                  title: 'Use as Driver / Rider',
                  subtitle: 'View pending orders, navigate maps, attendance calendar & collect OTP.',
                  icon: Icons.delivery_dining_rounded,
                  gradient: const [Color(0xFF10B981), Color(0xFF047857)],
                  onTap: () => _pickRole('rider'),
                  bgImage: 'assets/images/rider_banner.jpg',
                ),
                const Spacer(),
                Text(
                  'Server: $_serverUrl',
                  style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Switch roles anytime from Profile / Settings inside the app.',
                  style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
