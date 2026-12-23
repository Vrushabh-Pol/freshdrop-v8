import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'permissions_screen.dart';
import 'role_screen.dart';
import 'app_shell.dart';

const String kDefaultServerUrl = 'https://freshdrop.zya.me';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _ctl;
  late final Animation<double> _pulse;

  String _storeName = 'FreshDrop';
  String _storeTagline = 'Pure Water, Healthy Life';
  String? _iconUrl;
  String? _splashUrl;

  @override
  void initState() {
    super.initState();
    _ctl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.94, end: 1.07).animate(CurvedAnimation(parent: _ctl, curve: Curves.easeInOut));
    HapticFeedback.lightImpact();
    _loadCachedBranding();
    _boot();
  }

  Future<void> _loadCachedBranding() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _storeName = prefs.getString('fd_brand_name') ?? 'FreshDrop';
      _storeTagline = prefs.getString('fd_brand_tag') ?? 'Pure Water, Healthy Life';
      _iconUrl = prefs.getString('fd_brand_icon');
      _splashUrl = prefs.getString('fd_brand_splash');
    });
  }

  Future<void> _refreshBranding(String serverUrl) async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(milliseconds: 1800);
      final req = await client.getUrl(Uri.parse('$serverUrl/api/branding.php'));
      req.headers.set('Accept', 'application/json');
      final res = await req.close().timeout(const Duration(milliseconds: 1800));
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        if (body.trimLeft().startsWith('{')) {
          final json = jsonDecode(body) as Map<String, dynamic>;
          if (json['ok'] == true) {
            final name = (json['store_name'] ?? 'FreshDrop').toString();
            final tag = (json['store_tagline'] ?? 'Pure Water, Healthy Life').toString();
            final br = json['branding'] as Map<String, dynamic>?;
            final icon = br?['app_icon_url']?.toString();
            final splash = br?['splash_image_url']?.toString();
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('fd_brand_name', name);
            await prefs.setString('fd_brand_tag', tag);
            final validIcon = icon != null && icon.startsWith('http') && !icon.toLowerCase().endsWith('.svg');
            final validSplash = splash != null && splash.startsWith('http') && !splash.toLowerCase().endsWith('.svg');
            if (validIcon) { await prefs.setString('fd_brand_icon', icon); } else { await prefs.remove('fd_brand_icon'); }
            if (validSplash) { await prefs.setString('fd_brand_splash', splash); } else { await prefs.remove('fd_brand_splash'); }
            if (mounted) {
              setState(() {
                _storeName = name;
                _storeTagline = tag;
                _iconUrl = validIcon ? icon : null;
                _splashUrl = validSplash ? splash : null;
              });
            }
          }
        }
      }
      client.close(force: true);
    } catch (_) {}
  }

  Future<void> _boot() async {
    final prefs = await SharedPreferences.getInstance();
    final serverUrl = (prefs.getString('fd_server_url') ?? kDefaultServerUrl).replaceAll(RegExp(r'/+$'), '');
    await Future.wait([
      Future.delayed(const Duration(milliseconds: 2000)),
      _refreshBranding(serverUrl),
    ]);
    final permsDone = prefs.getBool('fd_perms_done') ?? false;
    final role = prefs.getString('fd_role');
    if (!mounted) return;
    HapticFeedback.selectionClick();
    Widget next;
    if (!permsDone) {
      next = const PermissionsScreen();
    } else if (role == null || role.isEmpty) {
      next = const RoleScreen();
    } else {
      next = AppShell(role: role, serverUrl: serverUrl);
    }
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, __, ___) => next,
      transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
      transitionDuration: const Duration(milliseconds: 380),
    ));
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-screen HD image background (admin-editable live via /api/branding.php)
          (_splashUrl != null && _splashUrl!.isNotEmpty)
              ? Image.network(
                  _splashUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Image.asset('assets/images/splash_bg.jpg', fit: BoxFit.cover),
                )
              : Image.asset('assets/images/splash_bg.jpg', fit: BoxFit.cover),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF011B44).withValues(alpha: 0.42),
                  const Color(0xFF0047AB).withValues(alpha: 0.56),
                  const Color(0xFF011638).withValues(alpha: 0.88),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ScaleTransition(
                  scale: _pulse,
                  child: Container(
                    width: 126,
                    height: 126,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(36),
                      color: Colors.white.withValues(alpha: 0.16),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2.2),
                      boxShadow: [
                        BoxShadow(color: const Color(0xFF06ABFF).withValues(alpha: 0.48), blurRadius: 38, spreadRadius: 6),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: (_iconUrl != null && _iconUrl!.isNotEmpty)
                          ? Image.network(
                              _iconUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Image.asset('assets/images/logo.png', fit: BoxFit.contain),
                            )
                          : Image.asset('assets/images/logo.png', fit: BoxFit.contain),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  _storeName,
                  style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w800, letterSpacing: -0.6, shadows: [Shadow(color: Colors.black38, blurRadius: 14, offset: Offset(0, 4))]),
                ),
                const SizedBox(height: 6),
                Text(
                  _storeTagline,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.94), fontSize: 15.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 44),
                SizedBox(
                  width: 154,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: const LinearProgressIndicator(
                      minHeight: 5,
                      backgroundColor: Colors.white24,
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFFD417)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
