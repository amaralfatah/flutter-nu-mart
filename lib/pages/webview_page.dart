import 'package:flutter/material.dart';
import 'package:flutter_nu_mart_app/core/constants/colors.dart';
import 'package:flutter_nu_mart_app/core/constants/variables.dart';
import 'package:logger/logger.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'dart:io';

class WebviewPage extends StatefulWidget {
  const WebviewPage({super.key});

  @override
  State<WebviewPage> createState() => _WebviewPageState();
}

class _WebviewPageState extends State<WebviewPage> {
  InAppWebViewController? _webViewController;
  bool _isLoading = true;
  final logger = Logger(
    printer: PrettyPrinter(),
  );

  @override
  void initState() {
    super.initState();
    _initializeWebView();
    _requestPermissions();
  }

  void _initializeWebView() {
    if (Platform.isAndroid) {
      InAppWebViewController.setWebContentsDebuggingEnabled(true);
    }
  }

  Future<void> _requestPermissions() async {
    var status = await [
      Permission.storage,
      Permission.camera,
    ].request();

    if (status[Permission.camera]!.isDenied ||
        status[Permission.storage]!.isDenied) {
      if (await Permission.camera.isPermanentlyDenied ||
          await Permission.storage.isPermanentlyDenied) {
        // Jika pengguna telah menolak secara permanen, arahkan ke pengaturan
        openAppSettings();
      }
    }
  }

  void _setLoadingState(bool isLoading) {
    if (_isLoading != isLoading) {
      setState(() {
        _isLoading = isLoading;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (await _webViewController?.canGoBack() ?? false) {
          _webViewController?.goBack();
          return false;
        }
        return true;
      },
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              InAppWebView(
                initialUrlRequest: URLRequest(
                  url: WebUri(Variables.baseUrl),
                ),
                onWebViewCreated: (controller) {
                  _webViewController = controller;
                },
                onPermissionRequest: (controller, request) async {
                  return PermissionResponse(
                    resources: request.resources,
                    action: PermissionResponseAction.GRANT,
                  );
                },
                initialSettings: InAppWebViewSettings(
                  javaScriptEnabled: true,
                  cacheEnabled: true,
                  clearCache: false,
                  useHybridComposition: true,
                ),
                onLoadStart: (controller, url) {
                  logger.i('Memulai pemuatan: $url');
                  _setLoadingState(true);
                },
                onLoadStop: (controller, url) async {
                  logger.i('Pemuatan selesai: $url');
                  _setLoadingState(false);
                },
                shouldOverrideUrlLoading: (controller, navigationAction) async {
                  var uri = navigationAction.request.url;
                  logger.i('Menavigasi ke: ${uri.toString()}');
                  return NavigationActionPolicy.ALLOW;
                },
              ),
              if (_isLoading)
                const Center(
                  child: CircularProgressIndicator(
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _webViewController?.dispose();
    super.dispose();
  }
}
