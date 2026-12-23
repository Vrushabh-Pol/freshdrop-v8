import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'role_screen.dart';

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  static const _native = MethodChannel('com.freshdrop.app/native');

  final Map<Permission, bool> _granted = {
    Permission.locationWhenInUse: false,
    Permission.microphone: false,
    Permission.notification: false,
    Permission.ignoreBatteryOptimizations: false,
    Permission.camera: false,
    Permission.photos: false,
  };
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _checkAll();
  }

  Future<void> _checkAll() async {
    final next = <Permission, bool>{};
    for (final p in _granted.keys) {
      final st = await p.status;
      next[p] = st.isGranted || st.isLimited;
    }
    if (mounted) setState(() => _granted.addAll(next));
  }

  Future<void> _allowAll() async {
    setState(() => _busy = true);
    HapticFeedback.mediumImpact();
    await [
      Permission.locationWhenInUse,
      Permission.microphone,
      Permission.notification,
      Permission.camera,
      Permission.photos,
      Permission.storage,
    ].request();
    try {
      await _native.invokeMethod('requestIgnoreBattery');
    } catch (_) {
      await Permission.ignoreBatteryOptimizations.request();
    }
    await _checkAll();
    if (mounted) setState(() => _busy = false);
    await _continue();
  }

  Future<void> _requestOne(Permission p) async {
    HapticFeedback.lightImpact();
    if (p == Permission.ignoreBatteryOptimizations) {
      try {
        await _native.invokeMethod('requestIgnoreBattery');
      } catch (_) {
        await p.request();
      }
    } else {
      await p.request();
    }
    await _checkAll();
  }

  Future<void> _continue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('fd_perms_done', true);
    if (!mounted) return;
    HapticFeedback.selectionClick();
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const RoleScreen()));
  }

  Widget _tile(Permission p, IconData icon, String title, String subtitle, Color color) {
    final ok = _granted[p] ?? false;
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ok ? const Color(0xFF86EFAC) : const Color(0xFFE2E8F0), width: 1.5),
        boxShadow: [BoxShadow(color: const Color(0xFF002E6E).withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.14),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF002E6E))),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 11.8, color: Color(0xFF64748B))),
        trailing: ok
            ? const Icon(Icons.check_circle, color: Color(0xFF16A34A), size: 28)
            : TextButton(onPressed: () => _requestOne(p), child: const Text('Allow', style: TextStyle(fontWeight: FontWeight.w800))),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE6F2FF), Color(0xFFF8FBFF)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                const Text('Quick App Permissions', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: Color(0xFF002E6E))),
                const SizedBox(height: 5),
                const Text(
                  'Allow these so real-time notifications, background incoming masked calls, live GPS, and photos work smoothly.',
                  style: TextStyle(fontSize: 13, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView(
                    children: [
                      _tile(Permission.locationWhenInUse, Icons.my_location, 'Location (GPS)', 'Auto-detects your delivery address & live tracking.', const Color(0xFF007FFD)),
                      _tile(Permission.microphone, Icons.mic, 'Microphone (Masked Call)', 'Needed for HD clear-voice privacy-masked in-app calls.', const Color(0xFF10B981)),
                      _tile(Permission.notification, Icons.notifications_active, 'Notifications', 'Real OS alerts for orders, live chat & incoming calls.', const Color(0xFFF59E0B)),
                      _tile(Permission.ignoreBatteryOptimizations, Icons.bolt_rounded, 'Run in Background (Unrestricted)', 'Keeps calls, alerts & rider GPS working even when app is closed.', const Color(0xFF0EA5E9)),
                      _tile(Permission.camera, Icons.camera_alt, 'Camera', 'Capture profile photos & proof-of-delivery pictures.', const Color(0xFF8B5CF6)),
                      _tile(Permission.photos, Icons.photo_library, 'Storage / Photos', 'Pick profile photos & upload support screenshots.', const Color(0xFFEC4899)),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: _busy ? null : _allowAll,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007FFD),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 4,
                  ),
                  child: _busy
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                      : const Text('Allow All & Continue', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: _continue,
                  child: const Text('Skip for now', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
