import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'role_screen.dart';

class AppShell extends StatefulWidget {
  final String role;
  final String serverUrl;
  const AppShell({super.key, required this.role, required this.serverUrl});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  InAppWebViewController? _web;
  PullToRefreshController? _pullCtl;
  StreamSubscription<List<ConnectivityResult>>? _connSub;
  double _progress = 0;
  bool _offline = false;
  bool _loadErr = false;
  Position? _pos;

  String get _entryUrl => '${widget.serverUrl}/${widget.role == 'rider' ? 'rider' : 'customer'}/';

  @override
  void initState() {
    super.initState();
    _pullCtl = PullToRefreshController(
      settings: PullToRefreshSettings(color: const Color(0xFF007FFD)),
      onRefresh: () async {
        HapticFeedback.lightImpact();
        await _web?.reload();
      },
    );
    if (widget.role == 'rider') {
      WakelockPlus.enable().catchError((_) {});
    }
    _connSub = Connectivity().onConnectivityChanged.listen((res) {
      final isOff = res.every((r) => r == ConnectivityResult.none);
      if (mounted && isOff != _offline) {
        setState(() => _offline = isOff);
        if (!isOff && _loadErr) _web?.reload();
      }
    });
    _autoDetectGps();
  }

  Future<void> _autoDetectGps() async {
    try {
      final ok = await Geolocator.isLocationServiceEnabled();
      if (!ok) return;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return;
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 10)),
      );
      _pos = p;
      await _injectGps(p);
    } catch (_) {}
  }

  Future<void> _injectGps(Position p) async {
    try {
      await _web?.evaluateJavascript(source: '''
        window.__FD_NATIVE_GPS = { lat: ${p.latitude}, lng: ${p.longitude} };
        if (typeof window.FDApplyNativeGps === 'function') {
          window.FDApplyNativeGps(${p.latitude}, ${p.longitude});
        }
      ''');
    } catch (_) {}
  }

  Future<void> _vibrate(String kind) async {
    switch (kind) {
      case 'heavy':
      case 'ring':
        await HapticFeedback.heavyImpact();
        break;
      case 'medium':
        await HapticFeedback.mediumImpact();
        break;
      default:
        await HapticFeedback.lightImpact();
    }
  }

  Future<void> _switchRole() async {
    HapticFeedback.mediumImpact();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('fd_role');
    await WakelockPlus.disable().catchError((_) {});
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const RoleScreen()));
  }

  Future<bool> _openExternal(String rawUrl) async {
    try {
      final uri = Uri.parse(rawUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return true;
      }
    } catch (_) {}
    return false;
  }

  void _openQuickMenu() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(9))),
              const SizedBox(height: 14),
              Text(
                widget.role == 'rider' ? 'Driver Partner Controls' : 'FreshDrop Controls',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF002E6E)),
              ),
              const SizedBox(height: 10),
              ListTile(
                leading: const Icon(Icons.my_location, color: Color(0xFF007FFD)),
                title: const Text('Re-detect Current GPS Location', style: TextStyle(fontWeight: FontWeight.w700)),
                onTap: () { Navigator.pop(ctx); _autoDetectGps(); },
              ),
              ListTile(
                leading: const Icon(Icons.swap_horiz_rounded, color: Color(0xFF10B981)),
                title: Text(widget.role == 'rider' ? 'Switch to Customer App' : 'Switch to Driver / Rider App', style: const TextStyle(fontWeight: FontWeight.w700)),
                onTap: () { Navigator.pop(ctx); _switchRole(); },
              ),
              ListTile(
                leading: const Icon(Icons.refresh, color: Color(0xFFF59E0B)),
                title: const Text('Reload App', style: TextStyle(fontWeight: FontWeight.w700)),
                onTap: () { Navigator.pop(ctx); setState(() => _loadErr = false); _web?.reload(); },
              ),
              ListTile(
                leading: const Icon(Icons.home_outlined, color: Color(0xFF64748B)),
                title: const Text('Go to Home Screen', style: TextStyle(fontWeight: FontWeight.w700)),
                onTap: () { Navigator.pop(ctx); _web?.loadUrl(urlRequest: URLRequest(url: WebUri(_entryUrl))); },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _injectBridge(InAppWebViewController c) async {
    await c.evaluateJavascript(source: '''
      window.FDNative = {
        platform: 'flutter',
        role: '${widget.role}',
        vibrate: function(kind) { window.flutter_inappwebview?.callHandler('vibrate', kind || 'light'); },
        keepAwake: function(on) { window.flutter_inappwebview?.callHandler('keepAwake', !!on); },
        switchRole: function() { window.flutter_inappwebview?.callHandler('switchRole'); },
        requestCallPermissions: function() { window.flutter_inappwebview?.callHandler('requestCallPerms'); },
        openExternal: function(url) { window.flutter_inappwebview?.callHandler('openExternal', String(url || '')); },
        getLocation: function() { return window.flutter_inappwebview?.callHandler('getLocation'); }
      };
    ''');
    if (_pos != null) await _injectGps(_pos!);
  }

  @override
  void dispose() {
    _connSub?.cancel();
    WakelockPlus.disable().catchError((_) {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (_web != null && await _web!.canGoBack()) {
          await _web!.goBack();
        } else {
          if (!mounted) return;
          final exit = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Exit FreshDrop?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Stay')),
                ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Exit')),
              ],
            ),
          );
          if (exit == true) SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              if (!_offline && !_loadErr)
                InAppWebView(
                  initialUrlRequest: URLRequest(url: WebUri(_entryUrl)),
                  pullToRefreshController: _pullCtl,
                  initialSettings: InAppWebViewSettings(
                    javaScriptEnabled: true,
                    domStorageEnabled: true,
                    databaseEnabled: true,
                    mediaPlaybackRequiresUserGesture: false,
                    allowsInlineMediaPlayback: true,
                    geolocationEnabled: true,
                    useShouldOverrideUrlLoading: true,
                    supportMultipleWindows: true,
                    mixedContentMode: MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW,
                    thirdPartyCookiesEnabled: true,
                    allowFileAccessFromFileURLs: true,
                    allowUniversalAccessFromFileURLs: true,
                    transparentBackground: false,
                    userAgent: 'FreshDropFlutter/8.0',
                  ),
                  onWebViewCreated: (c) {
                    _web = c;
                    c.addJavaScriptHandler(handlerName: 'vibrate', callback: (args) {
                      _vibrate(args.isNotEmpty ? args[0].toString() : 'light');
                      return true;
                    });
                    c.addJavaScriptHandler(handlerName: 'keepAwake', callback: (args) {
                      final on = args.isNotEmpty && args[0] == true;
                      if (on) { WakelockPlus.enable().catchError((_) {}); }
                      else if (widget.role != 'rider') { WakelockPlus.disable().catchError((_) {}); }
                      return true;
                    });
                    c.addJavaScriptHandler(handlerName: 'switchRole', callback: (_) {
                      _switchRole();
                      return true;
                    });
                    c.addJavaScriptHandler(handlerName: 'requestCallPerms', callback: (_) async {
                      await [Permission.microphone, Permission.notification].request();
                      return true;
                    });
                    c.addJavaScriptHandler(handlerName: 'openExternal', callback: (args) async {
                      if (args.isNotEmpty) return _openExternal(args[0].toString());
                      return false;
                    });
                    c.addJavaScriptHandler(handlerName: 'getLocation', callback: (_) async {
                      await _autoDetectGps();
                      return _pos == null ? null : {'lat': _pos!.latitude, 'lng': _pos!.longitude};
                    });
                  },
                  onLoadStart: (_, __) {
                    if (mounted) setState(() { _loadErr = false; _progress = 0.1; });
                  },
                  onLoadStop: (c, _) async {
                    _pullCtl?.endRefreshing();
                    await _injectBridge(c);
                    if (mounted) setState(() => _progress = 1.0);
                  },
                  onProgressChanged: (_, p) {
                    if (mounted) setState(() => _progress = p / 100);
                  },
                  onReceivedError: (_, req, err) {
                    _pullCtl?.endRefreshing();
                    if (req.isForMainFrame == true && mounted) {
                      setState(() => _loadErr = true);
                    }
                  },
                  onGeolocationPermissionsShowPrompt: (_, origin) async {
                    await Permission.locationWhenInUse.request();
                    return GeolocationPermissionShowPromptResponse(origin: origin, allow: true, retain: true);
                  },
                  onPermissionRequest: (_, req) async {
                    await [Permission.microphone, Permission.camera].request();
                    return PermissionResponse(resources: req.resources, action: PermissionResponseAction.GRANT);
                  },
                  shouldOverrideUrlLoading: (_, nav) async {
                    final uri = nav.request.url;
                    if (uri == null) return NavigationActionPolicy.ALLOW;
                    final s = uri.toString();
                    final scheme = uri.scheme.toLowerCase();
                    if (['tel', 'mailto', 'sms', 'upi', 'tez', 'phonepe', 'paytmmp', 'whatsapp', 'geo', 'intent'].contains(scheme) ||
                        s.contains('wa.me/') ||
                        s.contains('api.whatsapp.com') ||
                        s.contains('google.com/maps/dir')) {
                      await _openExternal(s);
                      return NavigationActionPolicy.CANCEL;
                    }
                    return NavigationActionPolicy.ALLOW;
                  },
                ),

              if (_progress < 1.0 && !_offline && !_loadErr)
                Positioned(
                  top: 0, left: 0, right: 0,
                  child: LinearProgressIndicator(
                    value: _progress > 0 ? _progress : null,
                    minHeight: 3,
                    backgroundColor: Colors.transparent,
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF007FFD)),
                  ),
                ),

              if (_offline || _loadErr)
                Container(
                  color: const Color(0xFFF3F8FF),
                  width: double.infinity,
                  height: double.infinity,
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.wifi_off_rounded, size: 74, color: Color(0xFF007FFD)),
                      const SizedBox(height: 16),
                      Text(
                        _offline ? 'No Internet Connection' : 'Could Not Reach FreshDrop Server',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF002E6E)),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _offline
                            ? 'Please turn on mobile data or Wi-Fi and tap Retry.'
                            : 'Check server URL ($_entryUrl) or tap Retry.',
                        style: const TextStyle(fontSize: 13.5, color: Color(0xFF64748B)),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 22),
                      ElevatedButton.icon(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          setState(() { _loadErr = false; _offline = false; });
                          _web?.loadUrl(urlRequest: URLRequest(url: WebUri(_entryUrl)));
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry Now', style: TextStyle(fontWeight: FontWeight.w800)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF007FFD),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextButton(onPressed: _switchRole, child: const Text('Change Role / Server URL')),
                    ],
                  ),
                ),

              // Subtle floating control pill (switch Customer <-> Driver, re-detect GPS, reload)
              Positioned(
                right: 12,
                top: 84,
                child: Material(
                  color: const Color(0xFF002E6E).withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(99),
                  elevation: 4,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(99),
                    onTap: _openQuickMenu,
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.tune_rounded, color: Colors.white, size: 18),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
