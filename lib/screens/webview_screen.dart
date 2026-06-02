import 'package:flutter/material';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'url_setup_screen.dart';

class WebViewScreen extends StatefulWidget {
  final String serverUrl;

  const WebViewScreen({super.key, required this.serverUrl});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  InAppWebViewController? _webViewController;
  double _progress = 0;
  bool _isLoading = true;

  // خيارات تهيئة الـ WebView المتقدمة لدعم كافة الميزات
  final InAppWebViewSettings _settings = InAppWebViewSettings(
    javaScriptEnabled: true,
    domStorageEnabled: true, // ضروري لحفظ الـ Token في LocalStorage
    databaseEnabled: true,
    allowFileAccessFromFileURLs: true,
    allowUniversalAccessFromFileURLs: true,
    useOnDownloadStart: true, // ضروري لدعم تحميل الملفات
    useShouldOverrideUrlLoading: true,
    mediaPlaybackRequiresUserGesture: false,
    mixedContentMode: MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW, // لدعم الاتصالات المختلطة HTTP/HTTPS
    verticalScrollBarEnabled: true,
    horizontalScrollBarEnabled: true,
  );

  Future<void> _logoutAndChangeServer() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF150E28),
        title: const Text('تغيير الخادم', style: TextStyle(color: Colors.white)),
        content: const Text(
          'هل أنت متأكد من رغبتك في قطع الاتصال بالخادم الحالي وتغيير العنوان؟',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('نعم، تغيير', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('server_url');

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const UrlSetupScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // إذا كان المتصفح يحتوي على تاريخ سابق، نرجع للخلف داخل الموقع بدلاً من إغلاق التطبيق
        if (_webViewController != null && await _webViewController!.canGoBack()) {
          _webViewController!.goBack();
          return false;
        }
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF0B0616),
          title: Text(
            widget.serverUrl.replaceAll(RegExp(r'https?://'), ''),
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
              fontWeight: FontWeight.w400,
            ),
          ),
          centerTitle: true,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.settings_ethernet, color: Color(0xFF8B5CF6)),
            tooltip: 'تغيير الخادم',
            onPressed: _logoutAndChangeServer,
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
              onPressed: () {
                _webViewController?.reload();
              },
            ),
          ],
        ),
        body: Column(
          children: [
            // شريط تقدم تحميل الصفحة
            if (_progress < 1.0)
              LinearProgressIndicator(
                value: _progress,
                backgroundColor: const Color(0xFF0B0616),
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF8B5CF6)),
                minHeight: 3.0,
              ),
            Expanded(
              child: Stack(
                children: [
                  InAppWebView(
                    initialUrlRequest: URLRequest(url: WebUri(widget.serverUrl)),
                    initialSettings: _settings,
                    onWebViewCreated: (controller) {
                      _webViewController = controller;
                    },
                    onLoadStart: (controller, url) {
                      setState(() {
                        _isLoading = true;
                      });
                    },
                    onLoadStop: (controller, url) {
                      setState(() {
                        _isLoading = false;
                      });
                    },
                    onProgressChanged: (controller, progress) {
                      setState(() {
                        _progress = progress / 100;
                      });
                    },
                    onDownloadStartRequest: (controller, downloadStartRequest) async {
                      // هنا يتم التعامل مع تحميل الملفات من الخادم
                      final url = downloadStartRequest.url.toString();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('بدء تحميل الملف: ${downloadStartRequest.suggestedFilename ?? "ملف"}'),
                          backgroundColor: const Color(0xFF8B5CF6),
                        ),
                      );
                      // ملاحظة: InAppWebView يقوم بفتح الرابط افتراضياً للتحميل أو التنزيل
                    },
                    onReceivedError: (controller, request, error) {
                      // معالجة أخطاء الشبكة والاتصال
                      if (request.isForMainFrame) {
                        setState(() {
                          _isLoading = false;
                        });
                      }
                    },
                  ),
                  // واجهة تحميل شفافة جميلة تظهر أثناء فتح الصفحة
                  if (_isLoading)
                    Container(
                      color: const Color(0xFF0B0616),
                      child: const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B5CF6)),
                            ),
                            SizedBox(height: 16),
                            Text(
                              'جاري الاتصال بخادم التحكم...',
                              style: TextStyle(color: Colors.white70, fontSize: 14),
                            )
                          ],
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
}
