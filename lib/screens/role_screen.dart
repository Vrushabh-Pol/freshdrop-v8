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
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: gradient),
            boxShadow: [BoxShadow(color: gradient.last.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 8))],
          ),
          child: Stack(
            children: [
              if (bgImage != null)
                Positioned.fill(
                  child: Opacity(opacity: 0.24, child: Image.asset(bgImage, fit: BoxFit.cover)),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                child: Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(16)),
                      child: Icon(icon, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(99)),
                            child: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w800)),
                          ),
                          const SizedBox(height: 5),
                          Text(title, style: const TextStyle(color: Colors.white, fontSize: 17.5, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 2),
                          Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.92), fontSize: 12)),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 18),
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
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/splash_bg.jpg', fit: BoxFit.cover),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF011B44).withValues(alpha: 0.62),
                  const Color(0xFF011638).withValues(alpha: 0.92),
                ],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height - 90),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset('assets/images/logo.png', width: 38, height: 38)),
                            const SizedBox(width: 10),
                            const Text('FreshDrop', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: Colors.white)),
                          ],
                        ),
                        IconButton(
                          onPressed: _editServer,
                          tooltip: 'Server URL Settings',
                          icon: const Icon(Icons.settings_outlined, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text('Choose Your Workspace', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800), textAlign: TextAlign.center),
                    const SizedBox(height: 4),
                    Text('Customer App • Delivery Partner • Admin Control Panel', style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12.5), textAlign: TextAlign.center),
                    const SizedBox(height: 22),
                    _roleCard(
                      badge: 'ORDER WATER',
                      title: 'Customer App',
                      subtitle: 'Order jars, bottles, tankers, live map & P2P masked calls.',
                      icon: Icons.water_drop_rounded,
                      gradient: const [Color(0xFF06ABFF), Color(0xFF005BD1)],
                      onTap: () => _pickRole('customer'),
                      bgImage: 'assets/images/hero.jpg',
                    ),
                    const SizedBox(height: 14),
                    _roleCard(
                      badge: 'DELIVERY PARTNER',
                      title: 'Driver / Rider App',
                      subtitle: 'Orders, full-screen route map, attendance, OTP & masked call.',
                      icon: Icons.delivery_dining_rounded,
                      gradient: const [Color(0xFF10B981), Color(0xFF047857)],
                      onTap: () => _pickRole('rider'),
                      bgImage: 'assets/images/rider_banner.jpg',
                    ),
                    const SizedBox(height: 14),
                    _roleCard(
                      badge: 'DESKTOP & MOBILE',
                      title: 'Admin Management Panel',
                      subtitle: 'Live fleet map, GST invoices, branding, riders & analytics.',
                      icon: Icons.admin_panel_settings_rounded,
                      gradient: const [Color(0xFF6366F1), Color(0xFF312E81)],
                      onTap: () => _pickRole('admin'),
                      bgImage: 'assets/images/splash_bg.jpg',
                    ),
                    const SizedBox(height: 22),
                    Text('Server: $_serverUrl', style: const TextStyle(fontSize: 11.5, color: Colors.white70), overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    const Text('Switch workspaces anytime from Profile / Settings.', style: TextStyle(fontSize: 11, color: Colors.white54), textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
