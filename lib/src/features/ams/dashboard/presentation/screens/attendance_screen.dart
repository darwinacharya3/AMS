import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:ems/services/secure_storage_service.dart';
import 'package:ems/src/features/ams/presentation/screens/home/dashboard_screen.dart';
import 'package:ems/src/features/ams/presentation/widgets/custom_widgets/dashboard_drawer.dart';
import 'package:ems/src/features/ams/presentation/widgets/custom_widgets/custom_app_bar.dart';
import 'package:ems/src/features/ams/presentation/widgets/custom_widgets/custom_navigation.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  late WebViewController controller;
  bool isLoading = true;

  Future<bool> _onWillPop() async {
    if (Get.previousRoute.isNotEmpty) {
      Get.to(() => DashboardScreen());
      return false;
    }
    return true;
  }

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  Future<void> _initializeWebView() async {
    try {
      // Get authentication data for API endpoint
      final uuid = await SecureStorageService.getUuid();
      final userId = await SecureStorageService.getUserId();
      final token = await SecureStorageService.getToken();
      
      // Use UUID if available, otherwise fall back to userId
      final identifier = uuid ?? userId;
      
      // Create WebViewController
      controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (String url) {
              setState(() {
                isLoading = true;
              });
            },
            onPageFinished: (String url) {
              // Hide navbar and other elements once the page is loaded
              _cleanupWebView();
              setState(() {
                isLoading = false;
              });
            },
          ),
        );

      // Choose the API endpoint URL with proper identifier
      final url = 'https://extratech.extratechweb.com/student/attendance/api/$identifier';
      
      // Load the URL with auth headers if token is available
      if (token != null) {
        await controller.loadRequest(
          Uri.parse(url),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        );
      } else {
        await controller.loadRequest(Uri.parse(url));
      }
    } catch (e) {
      debugPrint('Error initializing WebView: $e');
    }
  }

  Future<void> _cleanupWebView() async {
    await controller.runJavaScript('''
      (function() {
        try {
          // Add comprehensive styling to hide unwanted elements and format JSON
          const style = document.createElement('style');
          style.textContent = `
            /* Hide all navigation elements */
            nav, .navbar, .top-navbar, .sidebar, header, footer { 
              display: none !important; 
            }
            
            /* Hide profile and other unnecessary elements */
            .profile-top, .profile-top-flex-2 { 
              display: none !important; 
            }
            
            /* Adjust main content container */
            .main-panel, .content-wrapper { 
              width: 100% !important; 
              margin-left: 0 !important;
              padding-top: 10px !important; 
            }
            
            /* Make container take full width */
            .container-fluid { 
              padding-top: 10px !important;
              padding: 10px !important;
              width: 100% !important;
            }
            
            /* Style JSON if present */
            pre {
              background-color: white;
              padding: 16px;
              border: 1px solid #ddd;
              border-radius: 4px;
              overflow: auto;
              white-space: pre-wrap;
              font-family: monospace;
              font-size: 14px;
              line-height: 1.5;
            }
            
            /* Additional styling for the page */
            body {
              padding-top: 0 !important;
              margin-top: 0 !important;
              background-color: #f5f5f5;
              font-family: Arial, sans-serif;
            }
          `;
          document.head.appendChild(style);
          
          // Format JSON if it's in a pre tag
          const pre = document.querySelector("pre");
          if (pre) {
            try {
              const text = pre.textContent;
              const json = JSON.parse(text);
              pre.textContent = JSON.stringify(json, null, 2);
            } catch(e) {
              console.log("Not valid JSON or already formatted");
            }
          }
          
          // Remove all fixed-top elements
          document.querySelectorAll('.fixed-top').forEach(el => {
            el.style.display = 'none';
          });
          
          // Remove navigation bars
          document.querySelectorAll('nav').forEach(el => {
            el.style.display = 'none';
          });
          
          // Remove sidebar
          const sidebar = document.querySelector('.sidebar');
          if (sidebar) sidebar.style.display = 'none';
          
          // Adjust main panel
          const mainPanel = document.querySelector('.main-panel');
          if (mainPanel) {
            mainPanel.style.width = '100%';
            mainPanel.style.marginLeft = '0';
            mainPanel.style.paddingTop = '10px';
          }
        } catch (err) {
          console.error("Error cleaning up WebView:", err);
        }
      })();
    ''');
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: const CustomAppBar(
          title: 'Attendance',
          showBackButton: true,
        ),
        endDrawer: DashboardDrawer(
          selectedItem: 'Attendance',
          onItemSelected: (String item) {
            CustomNavigation.navigateToScreen(item, context);
          },
        ),
        body: Stack(
          children: [
            // WebView content
            Positioned.fill(
              child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : WebViewWidget(controller: controller),
            ),
            
            // Loading overlay
            if (isLoading)
              Container(
                color: Colors.white,
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Loading attendance data...'),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}


