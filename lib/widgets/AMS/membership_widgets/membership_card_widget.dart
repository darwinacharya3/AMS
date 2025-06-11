import 'dart:convert';
import 'dart:io';
// import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';

// Local providers for the card widget
final cardSvgContentProvider = StateProvider.autoDispose<String?>((ref) => null);
final cardMembershipTypeProvider = StateProvider.autoDispose<String?>((ref) => 'Member');
final cardLogoImageBytesProvider = StateProvider.autoDispose<Uint8List?>((ref) => null);
final memberIconBytesProvider = StateProvider.autoDispose<Uint8List?>((ref) => null);
final emailIconBytesProvider = StateProvider.autoDispose<Uint8List?>((ref) => null);
final isDownloadingProvider = StateProvider.autoDispose<bool>((ref) => false);
final signatureImageProvider = StateProvider.autoDispose<String?>((ref) => null);
final downloadProgressProvider = StateProvider.autoDispose<double>((ref) => 0.0);

class MembershipCardDisplay extends ConsumerStatefulWidget {
  final Map<String, dynamic> cardData;
  final List<Map<String, dynamic>>? membershipTypes;

  const MembershipCardDisplay({
    super.key, 
    required this.cardData, 
    this.membershipTypes,
  });
  
  @override
  ConsumerState<MembershipCardDisplay> createState() => _MembershipCardDisplayState();
}

class _MembershipCardDisplayState extends ConsumerState<MembershipCardDisplay> with SingleTickerProviderStateMixin {
  // Colors from design - exactly as specified in your CSS
  final Color primaryBlue = const Color.fromRGBO(39, 94, 174, 1);    // rgb(39 94 174)
  final Color secondaryBlue = const Color.fromRGBO(47, 100, 170, 1); // rgb(47 100 170) 
  final Color pinkColor = const Color.fromRGBO(220, 47, 160, 1);     // rgba(220, 47, 160, 1)
  final Color textColor = Colors.white;
  final Color pinkBackground = const Color(0xD6FFA3E6); // rgba(255, 163, 230, 0.84)
  final Color sloganTextColor = const Color(0xFF1e4c84);

  // Dio instance for downloads
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
      responseType: ResponseType.bytes, 
      followRedirects: true,
    )
  );
  
  // Card key for screenshots
  final GlobalKey _cardKey = GlobalKey();
  
  // Animation controller
  AnimationController? _animationController;
  Animation<double>? _fadeAnimation;
  
  @override
  void initState() {
    super.initState();
    
    // Initialize the animation controller
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    // Initialize the fade animation
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController!,
        curve: Curves.easeIn,
      ),
    );
    
    // Start the animation
    _animationController!.forward();
    
    // Use postFrameCallback to update providers AFTER build is complete
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _processQrCode();
      _getMembershipTypeName();
      _loadAssets();
      _fetchSignatureImage();
    });
    
    // Explicitly allow screenshots
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    
    // Disable secure display flags
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      systemStatusBarContrastEnforced: false,
    ));
  }
  
  @override
  void dispose() {
    _animationController?.dispose();
    _dio.close();
    super.dispose();
  }

  // Fetch signature image from API
  Future<void> _fetchSignatureImage() async {
    try {
      final response = await http.get(
        Uri.parse('https://extratech.extratechweb.com/api/settings-data')
      );
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> settings = data['settings'];
        
        for (final setting in settings) {
          if (setting['slug'] == 'membership-signature') {
            final signatureUrl = 'https://extratech.extratechweb.com/${setting['file_path']}';
            if (mounted) {
              ref.read(signatureImageProvider.notifier).state = signatureUrl;
            }
            break;
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching signature: $e');
    }
  }
  
  Future<void> _loadAssets() async {
    try {
      // Load watermark logo
      final ByteData logoData = await rootBundle.load('assets/card/oval.png');
      if (mounted) {
        ref.read(cardLogoImageBytesProvider.notifier).state = logoData.buffer.asUint8List();
      }
      
      // Load member icon
      final ByteData memberIconData = await rootBundle.load('assets/card/member_icon.png');
      if (mounted) {
        ref.read(memberIconBytesProvider.notifier).state = memberIconData.buffer.asUint8List();
      }
      
      // Load email icon
      final ByteData emailIconData = await rootBundle.load('assets/card/email_icon.png');
      if (mounted) {
        ref.read(emailIconBytesProvider.notifier).state = emailIconData.buffer.asUint8List();
      }
      
    } catch (e) {
      debugPrint('Error loading assets: $e');
      
      // Try alternate paths if main paths fail
      _tryAlternativeAssetPaths();
    }
  }
  
  Future<void> _tryAlternativeAssetPaths() async {
    try {
      final List<String> possiblePaths = [
        'assets/Oval Logo.png',
        'assets/images/Oval Logo.png',
        'assets/extratech-oval-logo.png',
      ];
      
      for (final path in possiblePaths) {
        try {
          final ByteData data = await rootBundle.load(path);
          if (mounted) {
            ref.read(cardLogoImageBytesProvider.notifier).state = data.buffer.asUint8List();
            break;
          }
        } catch (e) {
          // Continue to next path
        }
      }
    } catch (e) {
      debugPrint('Error loading alternative assets: $e');
    }
  }
  
  void _getMembershipTypeName() {
    final cardTypeId = widget.cardData['card_type_id'];
    String? typeName;
    
    if (cardTypeId != null && widget.membershipTypes != null) {
      for (final type in widget.membershipTypes!) {
        if (type['id'] == cardTypeId) {
          typeName = type['type'];
          break;
        }
      }
    }
    
    if (mounted) {
      ref.read(cardMembershipTypeProvider.notifier).state = 
        typeName ?? widget.cardData['card_type'] ?? 'Member';
    }
  }
  
  void _processQrCode() {
    if (!mounted) return;
    
    if (widget.cardData.containsKey('qr_code')) {
      try {
        final qrCodeData = widget.cardData['qr_code'].toString();
        
        if (qrCodeData.startsWith('data:image/svg+xml;base64,')) {
          final base64String = qrCodeData.split('base64,')[1];
          final bytes = base64Decode(base64String);
          final svgString = utf8.decode(bytes);
          
          ref.read(cardSvgContentProvider.notifier).state = svgString;
        }
      } catch (e) {
        debugPrint('Error processing QR: $e');
      }
    }
  }

  // UNIVERSAL DOWNLOAD METHOD - Works on ALL Android devices
  Future<void> _downloadCard() async {
    if (!mounted) return;
    
    ref.read(isDownloadingProvider.notifier).state = true;
    ref.read(downloadProgressProvider.notifier).state = 0.0;
    
    try {
      // Prepare download URL and filename
      final String? memcardPath = widget.cardData['memcard_path'];
      String fileName;
      String downloadUrl;
      
      if (memcardPath == null || memcardPath.isEmpty) {
        final String cardId = widget.cardData['uuid'] ?? 
                            widget.cardData['qr_code_no']?.toString() ?? 
                            DateTime.now().millisecondsSinceEpoch.toString();
        
        fileName = 'ExtraTech_MembershipCard_$cardId.pdf';
        
        if (widget.cardData['qrcode_path'] != null) {
          final String qrPath = widget.cardData['qrcode_path'].toString();
          downloadUrl = 'https://extratech.extratechweb.com/${qrPath.replaceAll('.svg', '.pdf')}';
        } else {
          downloadUrl = 'https://extratech.extratechweb.com/memcard/$cardId.pdf';
        }
      } else {
        fileName = 'ExtraTech_${memcardPath.split('/').last}';
        downloadUrl = 'https://extratech.extratechweb.com/$memcardPath';
      }
      
      debugPrint('Starting download from: $downloadUrl');
      debugPrint('Target filename: $fileName');
      
      // Platform-specific download
      if (Platform.isAndroid) {
        await _universalAndroidDownload(downloadUrl, fileName);
      } else if (Platform.isIOS) {
        await _iOSDownload(downloadUrl, fileName);
      }
      
    } catch (e) {
      debugPrint('Download error: $e');
      _showDownloadMessage('Download failed. Please check your internet connection and try again.');
    } finally {
      if (mounted) {
        ref.read(isDownloadingProvider.notifier).state = false;
        ref.read(downloadProgressProvider.notifier).state = 0.0;
      }
    }
  }

  // UNIVERSAL ANDROID DOWNLOAD - Works on ALL Android versions and devices
  Future<void> _universalAndroidDownload(String downloadUrl, String fileName) async {
    try {
      // Step 1: Try multiple download locations in order of preference
      List<Directory> downloadLocations = [];
      
      // Location 1: Public Downloads folder (if accessible)
      try {
        final publicDownloads = Directory('/storage/emulated/0/Download');
        if (await publicDownloads.exists()) {
          downloadLocations.add(publicDownloads);
        }
      } catch (e) {
        debugPrint('Public Downloads not accessible: $e');
      }
      
      // Location 2: External storage Downloads
      try {
        final externalStorage = await getExternalStorageDirectory();
        if (externalStorage != null) {
          final externalDownloads = Directory('${externalStorage.path}/Download');
          await externalDownloads.create(recursive: true);
          downloadLocations.add(externalDownloads);
        }
      } catch (e) {
        debugPrint('External storage not accessible: $e');
      }
      
      // Location 3: App documents (always works)
      try {
        final appDocs = await getApplicationDocumentsDirectory();
        final appDownloads = Directory('${appDocs.path}/Downloads');
        await appDownloads.create(recursive: true);
        downloadLocations.add(appDownloads);
      } catch (e) {
        debugPrint('App documents not accessible: $e');
      }
      
      // Step 2: Try downloading to each location until one works
      String? successfulPath;
      String? downloadLocation;
      
      for (Directory location in downloadLocations) {
        try {
          final String filePath = '${location.path}/$fileName';
          debugPrint('Attempting download to: $filePath');
          
          // Delete existing file if present
          final File targetFile = File(filePath);
          if (await targetFile.exists()) {
            await targetFile.delete();
          }
          
          // Download the file
          await _dio.download(
            downloadUrl,
            filePath,
            onReceiveProgress: (received, total) {
              if (total != -1 && mounted) {
                final progress = received / total;
                ref.read(downloadProgressProvider.notifier).state = progress;
              }
            },
          );
          
          // Verify download success
          if (await targetFile.exists() && await targetFile.length() > 0) {
            successfulPath = filePath;
            downloadLocation = location.path.contains('/storage/emulated/0/Download') 
                ? 'Downloads folder' 
                : location.path.contains('Android/data') 
                    ? 'app storage'
                    : 'device storage';
            break;
          }
        } catch (e) {
          debugPrint('Download failed to ${location.path}: $e');
          continue;
        }
      }
      
      // Step 3: Handle download result
      if (successfulPath != null) {
        debugPrint('Download successful to: $successfulPath');
        _showDownloadMessage('✅ Card downloaded to $downloadLocation!');
        
        // Try to open the file
        await _attemptFileOpen(successfulPath);
      } else {
        throw Exception('Failed to download to any location');
      }
      
    } catch (e) {
      debugPrint('Universal Android download failed: $e');
      // Fallback to share method
      await _fallbackShareDownload(downloadUrl, fileName);
    }
  }

  // iOS Download method
  Future<void> _iOSDownload(String downloadUrl, String fileName) async {
    try {
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String filePath = '${appDir.path}/$fileName';
      
      // Delete existing file
      final File targetFile = File(filePath);
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      
      // Download
      await _dio.download(
        downloadUrl,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1 && mounted) {
            final progress = received / total;
            ref.read(downloadProgressProvider.notifier).state = progress;
          }
        },
      );
      
      // Verify and share (iOS requirement)
      if (await targetFile.exists()) {
        await Share.shareXFiles(
          [XFile(filePath)],
          text: 'Your ExtraTech Membership Card',
          subject: 'ExtraTech Membership Card PDF',
        );
        _showDownloadMessage('📱 Please select where to save your membership card');
      } else {
        throw Exception('iOS download verification failed');
      }
      
    } catch (e) {
      debugPrint('iOS download error: $e');
      _showDownloadMessage('iOS download failed. Please try again.');
    }
  }

  // Attempt to open the downloaded file
  Future<void> _attemptFileOpen(String filePath) async {
    try {
      debugPrint('Attempting to open: $filePath');
      
      final OpenResult result = await OpenFile.open(filePath);
      
      switch (result.type) {
        case ResultType.done:
          debugPrint('✅ File opened successfully');
          break;
        case ResultType.noAppToOpen:
          debugPrint('⚠️ No app to open PDF');
          _showDownloadMessage('💡 Install a PDF reader app to view your card');
          await _offerAlternativeAccess(filePath);
          break;
        case ResultType.permissionDenied:
          debugPrint('❌ Permission denied to open file');
          await _offerAlternativeAccess(filePath);
          break;
        case ResultType.fileNotFound:
          debugPrint('❌ File not found after download');
          _showDownloadMessage('❌ File not found. Please try downloading again.');
          break;
        case ResultType.error:
          debugPrint('❌ Error opening file: ${result.message}');
          await _offerAlternativeAccess(filePath);
          break;
      }
    } catch (e) {
      debugPrint('File open attempt failed: $e');
      await _offerAlternativeAccess(filePath);
    }
  }

  // Offer alternative ways to access the file
  Future<void> _offerAlternativeAccess(String filePath) async {
    try {
      // Show dialog with options
      if (mounted) {
        showDialog(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            title: const Text('📄 PDF Downloaded'),
            content: const Text('Your membership card has been downloaded! Choose how you\'d like to access it:'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _shareFile(filePath);
                },
                child: const Text('📤 Share'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _tryOpenAgain(filePath);
                },
                child: const Text('🔄 Try Again'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('✅ OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      debugPrint('Alternative access dialog failed: $e');
    }
  }

  // Share the file
  Future<void> _shareFile(String filePath) async {
    try {
      await Share.shareXFiles(
        [XFile(filePath)],
        text: 'ExtraTech Membership Card - Save this PDF to your preferred location',
        subject: 'ExtraTech Membership Card',
      );
    } catch (e) {
      debugPrint('Share failed: $e');
    }
  }

  // Try to open file again
  Future<void> _tryOpenAgain(String filePath) async {
    await _attemptFileOpen(filePath);
  }

  // Fallback share download method
  Future<void> _fallbackShareDownload(String downloadUrl, String fileName) async {
    try {
      debugPrint('Using fallback share download method');
      
      final Directory tempDir = await getTemporaryDirectory();
      final String tempPath = '${tempDir.path}/$fileName';
      
      // Download to temp directory
      await _dio.download(
        downloadUrl,
        tempPath,
        onReceiveProgress: (received, total) {
          if (total != -1 && mounted) {
            final progress = received / total;
            ref.read(downloadProgressProvider.notifier).state = progress;
          }
        },
      );
      
      // Verify temp download
      final File tempFile = File(tempPath);
      if (await tempFile.exists()) {
        // Share the file
        await Share.shareXFiles(
          [XFile(tempPath)],
          text: 'Your ExtraTech Membership Card - Please save this PDF to your Downloads folder',
          subject: 'ExtraTech Membership Card',
        );
        _showDownloadMessage('📤 Please select "Save to Downloads" or your preferred location');
      } else {
        throw Exception('Temp download failed');
      }
      
    } catch (e) {
      debugPrint('Fallback share download failed: $e');
      _showDownloadMessage('❌ Download failed completely. Please check your internet connection.');
    }
  }
  
  void _showDownloadMessage(String message) {
    if (!mounted) return;
    
    final bool isSuccess = message.contains('✅') || message.contains('downloaded');
    final bool isError = message.contains('❌') || message.contains('failed');
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontSize: 14),
        ),
        duration: Duration(seconds: isSuccess ? 4 : 6),
        backgroundColor: isSuccess 
            ? Colors.green.shade700
            : isError 
                ? Colors.red.shade700
                : Colors.blue.shade700,
        behavior: SnackBarBehavior.floating,
        action: isError 
          ? SnackBarAction(
              label: '🔄 Retry',
              textColor: Colors.white,
              onPressed: _downloadCard,
            )
          : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get state from providers
    final svgContent = ref.watch(cardSvgContentProvider);
    final membershipTypeName = ref.watch(cardMembershipTypeProvider);
    final logoImageBytes = ref.watch(cardLogoImageBytesProvider);
    final memberIconBytes = ref.watch(memberIconBytesProvider);
    final emailIconBytes = ref.watch(emailIconBytesProvider);
    final isDownloading = ref.watch(isDownloadingProvider);
    final signatureUrl = ref.watch(signatureImageProvider);
    final downloadProgress = ref.watch(downloadProgressProvider);
    
    final bool isApproved = widget.cardData['status'] == 1 || widget.cardData['status'] == 4;
    final bool isActive = widget.cardData['is_active'] == 1;
    
    if (!isApproved) {
      return _buildPendingApplicationView();
    }
    
    final screenWidth = MediaQuery.of(context).size.width;
    final double titleSize = screenWidth * 0.05;
    final double subtitleSize = screenWidth * 0.032;
    
    Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header section
        Text(
          'Digital Membership Card',
          style: GoogleFonts.poppins(
            fontSize: titleSize,
            fontWeight: FontWeight.w600,
            color: primaryBlue,
          ),
        ),
        
        const SizedBox(height: 8),
        
        // Single row with inline badge
        RichText(
          text: TextSpan(
            style: GoogleFonts.poppins(
              fontSize: subtitleSize,
              color: Colors.black87,
            ),
            children: [
              const TextSpan(text: 'Your Digital Membership Card is '),
              
              // Inline badge for Active/Inactive status
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isActive ? Colors.green.shade100 : Colors.red.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isActive ? Colors.green.shade300 : Colors.red.shade300,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    isActive ? 'Active' : 'Inactive',
                    style: GoogleFonts.poppins(
                      fontSize: subtitleSize * 0.9,
                      fontWeight: FontWeight.w600,
                      color: isActive ? Colors.green.shade800 : Colors.red.shade800,
                    ),
                  ),
                ),
              ),
              
              const TextSpan(text: '. Now, you are eligible to get all the membership benefits of Extratech Oval International Cricket Stadium'),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Membership Card
        RepaintBoundary(
          key: _cardKey,
          child: Card(
            elevation: 8.0,
            margin: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.0),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Main card body with gradient background
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      transform: GradientRotation(157 * 3.14159 / 180), // Convert 157deg to radians
                      begin: Alignment.bottomLeft,
                      end: Alignment.topLeft,
                      stops: const [0.0, 0.37, 1.0], // Exact stops from CSS
                      colors: [
                        primaryBlue,    // rgb(39 94 174) at 0%
                        secondaryBlue,  // rgb(47 100 170) at 37%
                        pinkColor,      // rgba(220, 47, 160, 1) at 100%
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Stack(
                    children: [
                      // Watermark
                      if (logoImageBytes != null)
                        Positioned(
                          left: -20,    // Extended further left for better coverage
                          right: 100,    // Adjusted right margin
                          top: -20,     // Extended up
                          bottom: -40,  // Extended down
                          child: Opacity(
                            opacity: 0.7, // Optimized opacity
                            child: Center(
                              child: Transform.scale(
                                scale: 0.75, // Large watermark size
                                child: Image.memory(
                                  logoImageBytes,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                        ),
                      
                      // Card content
                      Column(
                        children: [
                          // TOP SECTION - Header with photo, name, email, member type
                          _buildHeaderSection(
                            membershipTypeName, 
                            memberIconBytes, 
                            emailIconBytes,
                            isDownloading,
                            downloadProgress,
                            signatureUrl,
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // BOTTOM SECTION - Details and QR code
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Left column - Details section
                              Expanded(
                                flex: 62,
                                child: _buildDetailsSection(),
                              ),
                              
                              const SizedBox(width: 16),
                              
                              // Right column - QR code section
                              Expanded(
                                flex: 38,
                                child: AspectRatio(
                                  aspectRatio: 1.0,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(4),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    padding: const EdgeInsets.all(2),
                                    child: svgContent != null
                                      ? SvgPicture.string(
                                          svgContent,
                                          fit: BoxFit.contain,
                                        )
                                      : const Center(
                                          child: Icon(
                                            Icons.qr_code,
                                            color: Colors.grey,
                                            size: 50,
                                          ),
                                        ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Pink footer with slogan
                Container(
                  width: double.infinity,
                  color: pinkBackground,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                  child: Text(
                    '"मेरो लगानी सिप सिक्न मात्र होइन, स्टेडियम बनाउन पनि!"',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: sloganTextColor,
                      height: 1.4,
                      letterSpacing: 0.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
    
    // Only apply fade transition if animation controller is initialized
    if (_animationController != null && _fadeAnimation != null) {
      return FadeTransition(
        opacity: _fadeAnimation!,
        child: content,
      );
    }
    
    return content;
  }
  
  Widget _buildPendingApplicationView() {
    return Card(
      elevation: 8.0,
      margin: const EdgeInsets.symmetric(vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            transform: GradientRotation(157 * 3.14159 / 180),
            begin: Alignment.bottomLeft,
            end: Alignment.topLeft,
            stops: const [0.0, 0.37, 1.0],
            colors: [
              primaryBlue,
              secondaryBlue,
              pinkColor,
            ],
          ),
          borderRadius: BorderRadius.circular(16.0),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(20),
              child: const Icon(
                Icons.check_circle_outline,
                color: Colors.white,
                size: 50,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Application Submitted',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Your membership card application has been submitted successfully and is awaiting approval.',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.white.withOpacity(0.9),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(
                      Icons.access_time,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Application Status',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.white,
                            height: 1.4,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Under Review',
                          style: GoogleFonts.poppins(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14,
                            height: 1.4,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (widget.cardData['qr_code_no'] != null)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.confirmation_number_outlined,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Reference: ${widget.cardData['qr_code_no']}',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.white,
                        height: 1.4,
                        letterSpacing: 0.3,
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
  
  Widget _buildHeaderSection(
    String? membershipTypeName,
    Uint8List? memberIconBytes,
    Uint8List? emailIconBytes,
    bool isDownloading,
    double downloadProgress,
    String? signatureUrl,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Photo and signature column
        Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            // Profile photo with white border
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipOval(
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    color: Colors.white,
                    child: widget.cardData['photo_url'] != null
                      ? Image.network(
                          widget.cardData['photo_url'],
                          fit: BoxFit.cover,
                          width: 68,
                          height: 68,
                          errorBuilder: (context, error, stackTrace) => 
                            Container(
                              color: Colors.grey[200],
                              child: const Icon(Icons.person, size: 36, color: Colors.grey),
                            ),
                        )
                      : Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.person, size: 36, color: Colors.grey),
                        ),
                  ),
                ),
              ),
            ),
            
            // Signature image positioned at the bottom of the profile photo
            if (signatureUrl != null)
              Positioned(
                bottom: -15,
                left: -5,
                child: SizedBox(
                  height: 45,
                  width: 100,
                  child: Image.network(
                    signatureUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => 
                      const SizedBox.shrink(),
                  ),
                ),
              ),
          ],
        ),
        
        const SizedBox(width: 12),
        
        // Name, email, member info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Name and download button
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      widget.cardData['name'] ?? 'Member Name',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                        height: 1.4,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Enhanced download button with loading indicator
                  GestureDetector(
                    onTap: isDownloading ? null : _downloadCard,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDownloading 
                            ? Colors.white.withOpacity(0.1)
                            : Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: isDownloading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CircularProgressIndicator(
                                  value: downloadProgress > 0 ? downloadProgress : null,
                                  strokeWidth: 2,
                                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                                if (downloadProgress > 0)
                                  Text(
                                    '${(downloadProgress * 100).round()}%',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 6,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                              ],
                            ),
                          )
                        : const Icon(
                            Icons.file_download_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 4),
              
              // Email
              Row(
                children: [
                  emailIconBytes != null
                    ? Image.memory(
                        emailIconBytes,
                        width: 14,
                        height: 14,
                        color: Colors.white,
                      )
                    : const Icon(
                        Icons.email_outlined, 
                        color: Colors.white, 
                        size: 14
                      ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      widget.cardData['email'] ?? 'email@example.com',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: Colors.white,
                        height: 1.4,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 4),
              
              // Member type
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  memberIconBytes != null
                    ? Image.memory(
                        memberIconBytes,
                        width: 14,
                        height: 14,
                        color: Colors.white,
                      )
                    : const Icon(
                        Icons.person_outline, 
                        color: Colors.white, 
                        size: 14
                      ),
                  const SizedBox(width: 4),
                  Text(
                    membershipTypeName ?? 'Member',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.white,
                      height: 1.4,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailsSection() {
    const double labelSize = 12.0; 
    const double valueSize = 12.0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDetailRow('ID:', widget.cardData['qr_code_no']?.toString() ?? '', labelSize, valueSize),
        const SizedBox(height: 8),
        _buildDetailRow('Issued On:', _formatDate(widget.cardData['start_date']), labelSize, valueSize),
        const SizedBox(height: 8),
        _buildDetailRow('Expires:', _formatExpiryDate(), labelSize, valueSize),
        const SizedBox(height: 8),
        _buildAddressRow('Address:', widget.cardData['address'] ?? 'Not specified', labelSize, valueSize),
      ],
    );
  }
  
  Widget _buildDetailRow(String label, String value, double labelSize, double valueSize) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 70,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: labelSize,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.4,
            ),
          ),
        ),
        
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: valueSize,
              color: Colors.white,
              height: 1.4,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
  
  Widget _buildAddressRow(String label, String value, double labelSize, double valueSize) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 70,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: labelSize,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.4,
            ),
          ),
        ),
        
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: valueSize,
              color: Colors.white,
              height: 1.2,
            ),
            softWrap: true,
            maxLines: 2,
            overflow: TextOverflow.clip,
          ),
        ),
      ],
    );
  }
  
  String _formatExpiryDate() {
    if (widget.cardData['is_lifetime'] == 1) {
      return 'Lifetime';
    }
    return _formatDate(widget.cardData['expiry_date']);
  }
  
  String _formatDate(String? dateString) {
    if (dateString == null) return 'Not specified';
    
    try {
      final date = DateTime.parse(dateString);
      final day = date.day.toString().padLeft(2, '0');
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      final month = months[date.month - 1];
      final year = date.year;
      
      return '$day $month $year';
    } catch (e) {
      return dateString;
    }
  }
}













// import 'dart:convert';
// import 'dart:io';
// // import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:http/http.dart' as http;
// import 'package:dio/dio.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:open_file/open_file.dart';
// import 'package:share_plus/share_plus.dart';
// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:permission_handler/permission_handler.dart';    

// // Local providers for the card widget
// final cardSvgContentProvider = StateProvider.autoDispose<String?>((ref) => null);
// final cardMembershipTypeProvider = StateProvider.autoDispose<String?>((ref) => 'Member');
// final cardLogoImageBytesProvider = StateProvider.autoDispose<Uint8List?>((ref) => null);
// final memberIconBytesProvider = StateProvider.autoDispose<Uint8List?>((ref) => null);
// final emailIconBytesProvider = StateProvider.autoDispose<Uint8List?>((ref) => null);
// final isDownloadingProvider = StateProvider.autoDispose<bool>((ref) => false);
// final signatureImageProvider = StateProvider.autoDispose<String?>((ref) => null);
// final downloadProgressProvider = StateProvider.autoDispose<double>((ref) => 0.0);

// class MembershipCardDisplay extends ConsumerStatefulWidget {
//   final Map<String, dynamic> cardData;
//   final List<Map<String, dynamic>>? membershipTypes;

//   const MembershipCardDisplay({
//     super.key, 
//     required this.cardData, 
//     this.membershipTypes,
//   });
  
//   @override
//   ConsumerState<MembershipCardDisplay> createState() => _MembershipCardDisplayState();
// }

// class _MembershipCardDisplayState extends ConsumerState<MembershipCardDisplay> with SingleTickerProviderStateMixin {
//   // Colors from design - exactly as specified in your CSS
//   final Color primaryBlue = const Color.fromRGBO(39, 94, 174, 1);    // rgb(39 94 174)
//   final Color secondaryBlue = const Color.fromRGBO(47, 100, 170, 1); // rgb(47 100 170) 
//   final Color pinkColor = const Color.fromRGBO(220, 47, 160, 1);     // rgba(220, 47, 160, 1)
//   final Color textColor = Colors.white;
//   final Color pinkBackground = const Color(0xD6FFA3E6); // rgba(255, 163, 230, 0.84)
//   final Color sloganTextColor = const Color(0xFF1e4c84);

//   // Dio instance for downloads
//   final Dio _dio = Dio(
//     BaseOptions(
//       connectTimeout: const Duration(seconds: 30),
//       receiveTimeout: const Duration(seconds: 60),
//       responseType: ResponseType.bytes, 
//       followRedirects: true,
//     )
//   );
  
//   // Card key for screenshots
//   final GlobalKey _cardKey = GlobalKey();
  
//   // Animation controller
//   AnimationController? _animationController;
//   Animation<double>? _fadeAnimation;
  
//   @override
//   void initState() {
//     super.initState();
    
//     // Initialize the animation controller
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
    
//     // Initialize the fade animation
//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController!,
//         curve: Curves.easeIn,
//       ),
//     );
    
//     // Start the animation
//     _animationController!.forward();
    
//     // Use postFrameCallback to update providers AFTER build is complete
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _processQrCode();
//       _getMembershipTypeName();
//       _loadAssets();
//       _fetchSignatureImage();
//     });
    
//     // Explicitly allow screenshots
//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    
//     // Disable secure display flags
//     SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
//       systemStatusBarContrastEnforced: false,
//     ));
//   }
  
//   @override
//   void dispose() {
//     _animationController?.dispose();
//     _dio.close();
//     super.dispose();
//   }

//   // Fetch signature image from API
//   Future<void> _fetchSignatureImage() async {
//     try {
//       final response = await http.get(
//         Uri.parse('https://extratech.extratechweb.com/api/settings-data')
//       );
      
//       if (response.statusCode == 200) {
//         final Map<String, dynamic> data = json.decode(response.body);
//         final List<dynamic> settings = data['settings'];
        
//         for (final setting in settings) {
//           if (setting['slug'] == 'membership-signature') {
//             final signatureUrl = 'https://extratech.extratechweb.com/${setting['file_path']}';
//             if (mounted) {
//               ref.read(signatureImageProvider.notifier).state = signatureUrl;
//             }
//             break;
//           }
//         }
//       }
//     } catch (e) {
//       debugPrint('Error fetching signature: $e');
//     }
//   }
  
//   Future<void> _loadAssets() async {
//     try {
//       // Load watermark logo
//       final ByteData logoData = await rootBundle.load('assets/card/oval.png');
//       if (mounted) {
//         ref.read(cardLogoImageBytesProvider.notifier).state = logoData.buffer.asUint8List();
//       }
      
//       // Load member icon
//       final ByteData memberIconData = await rootBundle.load('assets/card/member_icon.png');
//       if (mounted) {
//         ref.read(memberIconBytesProvider.notifier).state = memberIconData.buffer.asUint8List();
//       }
      
//       // Load email icon
//       final ByteData emailIconData = await rootBundle.load('assets/card/email_icon.png');
//       if (mounted) {
//         ref.read(emailIconBytesProvider.notifier).state = emailIconData.buffer.asUint8List();
//       }
      
//     } catch (e) {
//       debugPrint('Error loading assets: $e');
      
//       // Try alternate paths if main paths fail
//       _tryAlternativeAssetPaths();
//     }
//   }
  
//   Future<void> _tryAlternativeAssetPaths() async {
//     try {
//       final List<String> possiblePaths = [
//         'assets/Oval Logo.png',
//         'assets/images/Oval Logo.png',
//         'assets/extratech-oval-logo.png',
//       ];
      
//       for (final path in possiblePaths) {
//         try {
//           final ByteData data = await rootBundle.load(path);
//           if (mounted) {
//             ref.read(cardLogoImageBytesProvider.notifier).state = data.buffer.asUint8List();
//             break;
//           }
//         } catch (e) {
//           // Continue to next path
//         }
//       }
//     } catch (e) {
//       debugPrint('Error loading alternative assets: $e');
//     }
//   }
  
//   void _getMembershipTypeName() {
//     final cardTypeId = widget.cardData['card_type_id'];
//     String? typeName;
    
//     if (cardTypeId != null && widget.membershipTypes != null) {
//       for (final type in widget.membershipTypes!) {
//         if (type['id'] == cardTypeId) {
//           typeName = type['type'];
//           break;
//         }
//       }
//     }
    
//     if (mounted) {
//       ref.read(cardMembershipTypeProvider.notifier).state = 
//         typeName ?? widget.cardData['card_type'] ?? 'Member';
//     }
//   }
  
//   void _processQrCode() {
//     if (!mounted) return;
    
//     if (widget.cardData.containsKey('qr_code')) {
//       try {
//         final qrCodeData = widget.cardData['qr_code'].toString();
        
//         if (qrCodeData.startsWith('data:image/svg+xml;base64,')) {
//           final base64String = qrCodeData.split('base64,')[1];
//           final bytes = base64Decode(base64String);
//           final svgString = utf8.decode(bytes);
          
//           ref.read(cardSvgContentProvider.notifier).state = svgString;
//         }
//       } catch (e) {
//         debugPrint('Error processing QR: $e');
//       }
//     }
//   }


// // Download the membership card PDF - Direct download implementation
// Future<void> _downloadCard() async {
//   ref.read(isDownloadingProvider.notifier).state = true;
//   ref.read(downloadProgressProvider.notifier).state = 0.0;
  
//   try {
//     // Request storage permission first
//     bool hasPermission = await _requestStoragePermission();
//     if (!hasPermission) {
//       _showDownloadMessage('Storage permission is required to download files');
//       return;
//     }

//     final String? memcardPath = widget.cardData['memcard_path'];
//     String fileName;
//     String downloadUrl;
    
//     if (memcardPath == null || memcardPath.isEmpty) {
//       final String cardId = widget.cardData['uuid'] ?? 
//                           widget.cardData['qr_code_no']?.toString() ?? 
//                           DateTime.now().millisecondsSinceEpoch.toString();
      
//       fileName = 'membership_card_$cardId.pdf';
      
//       if (widget.cardData['qrcode_path'] != null) {
//         final String qrPath = widget.cardData['qrcode_path'].toString();
//         downloadUrl = 'https://extratech.extratechweb.com/${qrPath.replaceAll('.svg', '.pdf')}';
//       } else {
//         downloadUrl = 'https://extratech.extratechweb.com/memcard/$cardId.pdf';
//       }
//     } else {
//       fileName = memcardPath.split('/').last;
//       downloadUrl = 'https://extratech.extratechweb.com/$memcardPath';
//     }
    
//     debugPrint('Attempting to download from: $downloadUrl');
    
//     if (Platform.isAndroid) {
//       await _downloadForAndroid(downloadUrl, fileName);
//     } else if (Platform.isIOS) {
//       await _downloadForIOS(downloadUrl, fileName);
//     }
    
//   } catch (e) {
//     debugPrint('Error in _downloadCard: $e');
//     _showDownloadMessage('Failed to download the card. Please try again later.');
//   } finally {
//     if (mounted) {
//       ref.read(isDownloadingProvider.notifier).state = false;
//     }
//   }
// }

// // Add this method for permission handling
// Future<bool> _requestStoragePermission() async {
//   if (Platform.isIOS) {
//     return true; // iOS doesn't need explicit storage permission for app-specific directories
//   }

//   DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
//   AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
  
//   if (androidInfo.version.sdkInt >= 33) {
//     // Android 13+ doesn't need WRITE_EXTERNAL_STORAGE for Downloads folder
//     return true;
//   } else {
//     // Android 12 and below
//     var status = await Permission.storage.status;
//     if (status.isGranted) {
//       return true;
//     }
    
//     status = await Permission.storage.request();
//     return status.isGranted;
//   }
// }

// // Replace your _saveToAndroidDownloads method with this:
// Future<void> _downloadForAndroid(String downloadUrl, String fileName) async {
//   try {
//     // Get the proper Downloads directory
//     Directory? downloadsDir;
    
//     // For Android 10+ (API 29+), use the public Downloads directory
//     if (Platform.isAndroid) {
//       // Try the standard Downloads path first
//       const String downloadsPath = '/storage/emulated/0/Download';
//       downloadsDir = Directory(downloadsPath);
      
//       // If that doesn't exist, try creating it or use external storage
//       if (!await downloadsDir.exists()) {
//         try {
//           await downloadsDir.create(recursive: true);
//         } catch (e) {
//           // Fall back to app-specific external storage
//           final Directory? externalDir = await getExternalStorageDirectory();
//           if (externalDir != null) {
//             downloadsDir = Directory('${externalDir.path}/Download');
//             await downloadsDir.create(recursive: true);
//           }
//         }
//       }
//     }
    
//     if (downloadsDir == null || !await downloadsDir.exists()) {
//       throw Exception('Unable to access Downloads directory');
//     }
    
//     final String filePath = '${downloadsDir.path}/$fileName';
    
//     // Download directly to the target location
//     await _dio.download(
//       downloadUrl,
//       filePath,
//       onReceiveProgress: (received, total) {
//         if (total != -1) {
//           final progress = received / total;
//           ref.read(downloadProgressProvider.notifier).state = progress;
//         }
//       },
//     );
    
//     // Verify the file was downloaded
//     final File downloadedFile = File(filePath);
//     if (await downloadedFile.exists()) {
//       _showDownloadMessage('Card downloaded successfully to Downloads folder');
      
//       // Optionally try to open the file
//       try {
//         await OpenFile.open(filePath);
//       } catch (e) {
//         debugPrint('Could not auto-open file: $e');
//         // This is okay, the file is still downloaded
//       }
//     } else {
//       throw Exception('Download completed but file not found');
//     }
    
//   } catch (e) {
//     debugPrint('Android download error: $e');
//     _showDownloadMessage('Download failed: ${e.toString()}');
//   }
// }

// // Add this method for iOS downloads
// Future<void> _downloadForIOS(String downloadUrl, String fileName) async {
//   try {
//     // For iOS, save to app documents directory and then share
//     final Directory appDir = await getApplicationDocumentsDirectory();
//     final String filePath = '${appDir.path}/$fileName';
    
//     await _dio.download(
//       downloadUrl,
//       filePath,
//       onReceiveProgress: (received, total) {
//         if (total != -1) {
//           final progress = received / total;
//           ref.read(downloadProgressProvider.notifier).state = progress;
//         }
//       },
//     );
    
//     // For iOS, we need to use Share to let user save to Files app
//     await Share.shareXFiles(
//       [XFile(filePath)],
//       text: 'Your Membership Card',
//       subject: 'Extratech Membership Card',
//     );
    
//     _showDownloadMessage('Please select where to save your membership card');
    
//   } catch (e) {
//     debugPrint('iOS download error: $e');
//     _showDownloadMessage('Download failed: ${e.toString()}');
//   }
// }
// // Future<void> _downloadCard() async {
// //   ref.read(isDownloadingProvider.notifier).state = true;
// //   ref.read(downloadProgressProvider.notifier).state = 0.0;
  
// //   try {
// //     final String? memcardPath = widget.cardData['memcard_path'];
// //     String fileName;
// //     String downloadUrl;
    
// //     if (memcardPath == null || memcardPath.isEmpty) {
// //       // Generate fallback URL since memcard_path is null
// //       final String cardId = widget.cardData['uuid'] ?? 
// //                           widget.cardData['qr_code_no']?.toString() ?? 
// //                           DateTime.now().millisecondsSinceEpoch.toString();
      
// //       fileName = 'membership_card_$cardId.pdf';
      
// //       // Use qrcode_path as a template for the PDF URL
// //       if (widget.cardData['qrcode_path'] != null) {
// //         final String qrPath = widget.cardData['qrcode_path'].toString();
// //         downloadUrl = 'https://extratech.extratechweb.com/${qrPath.replaceAll('.svg', '.pdf')}';
// //       } else {
// //         // Last resort fallback
// //         downloadUrl = 'https://extratech.extratechweb.com/memcard/$cardId.pdf';
// //       }
// //     } else {
// //       // If memcardPath exists, use it directly
// //       fileName = memcardPath.split('/').last;
// //       downloadUrl = 'https://extratech.extratechweb.com/$memcardPath';
// //     }
    
// //     debugPrint('Attempting to download from: $downloadUrl');
    
// //     // Download to temporary location first
// //     final tempDir = await getTemporaryDirectory();
// //     final tempPath = '${tempDir.path}/$fileName';
// //     final File tempFile = File(tempPath);
    
// //     // Delete any existing temp file
// //     if (await tempFile.exists()) {
// //       await tempFile.delete();
// //     }
    
// //     // Download the file with progress tracking
// //     await _dio.download(
// //       downloadUrl,
// //       tempPath,
// //       onReceiveProgress: (received, total) {
// //         if (total != -1) {
// //           final progress = received / total;
// //           ref.read(downloadProgressProvider.notifier).state = progress;
// //         }
// //       },
// //     );
    
// //     if (!await tempFile.exists()) {
// //       throw Exception('Download failed: File not found after download');
// //     }
    
// //     // Platform-specific approaches for saving the file
// //     if (Platform.isAndroid) {
// //       await _saveToAndroidDownloads(tempFile, fileName);
// //     } else {
// //       // On iOS, use the Share functionality as direct saving isn't supported
// //       await Share.shareXFiles(
// //         [XFile(tempPath)],
// //         text: 'Your Membership Card',
// //         subject: 'Extratech Membership Card',
// //       );
// //       _showDownloadMessage('Please select where to save your membership card');
// //     }
// //   } catch (e) {
// //     debugPrint('Error in _downloadCard: $e');
// //     _showDownloadMessage('Failed to download the card. Please try again later.');
// //   } finally {
// //     if (mounted) {
// //       ref.read(isDownloadingProvider.notifier).state = false;
// //     }
// //   }
// // }

// // // Android-specific implementation for direct saving to Downloads
// // Future<void> _saveToAndroidDownloads(File tempFile, String fileName) async {
// //   try {
// //     Directory? downloadsDir;
    
// //     // Try to get the Downloads directory
// //     try {
// //       downloadsDir = Directory('/storage/emulated/0/Download');
// //       if (!await downloadsDir.exists()) {
// //         await downloadsDir.create(recursive: true);
// //       }
// //     } catch (e) {
// //       debugPrint('Error accessing standard Downloads folder: $e');
      
// //       // Try alternate locations
// //       try {
// //         downloadsDir = await getExternalStorageDirectory();
// //         if (downloadsDir != null) {
// //           final downloadsDirPath = '${downloadsDir.path}/Download';
// //           downloadsDir = Directory(downloadsDirPath);
// //           if (!await downloadsDir.exists()) {
// //             await downloadsDir.create(recursive: true);
// //           }
// //         }
// //       } catch (e) {
// //         debugPrint('Error creating Downloads folder: $e');
// //         throw Exception('Cannot access Downloads folder');
// //       }
// //     }
    
// //     if (downloadsDir == null) {
// //       throw Exception('Downloads directory not available');
// //     }
    
// //     // Copy the file to the Downloads folder
// //     final String destinationPath = '${downloadsDir.path}/$fileName';
// //     final File destinationFile = File(destinationPath);
    
// //     // If file already exists, delete it
// //     if (await destinationFile.exists()) {
// //       await destinationFile.delete();
// //     }
    
// //     // Copy file to Downloads
// //     await tempFile.copy(destinationPath);
    
// //     if (await destinationFile.exists()) {
// //       // Try to open the file
// //       final result = await OpenFile.open(destinationPath);
      
// //       if (result.type == ResultType.done) {
// //         _showDownloadMessage('Card saved successfully to Downloads folder');
// //       } else {
// //         _showDownloadMessage('Card saved to Downloads folder. You can view it in your Files app.');
// //       }
// //     } else {
// //       throw Exception('File copy operation failed');
// //     }
// //   } catch (e) {
// //     debugPrint('Error saving to Downloads: $e');
    
// //     // If direct saving fails, fall back to Share
// //     await Share.shareXFiles(
// //       [XFile(tempFile.path)],
// //       text: 'Your Membership Card',
// //       subject: 'Extratech Membership Card',
// //     );
// //     _showDownloadMessage('Could not save directly to Downloads, please select where to save the file');
// //   }
// // }
  
//   void _showDownloadMessage(String message) {
//     if (!mounted) return;
    
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         duration: const Duration(seconds: 3),
//         action: message.contains('not available') || message.contains('ready yet')
//           ? SnackBarAction(
//               label: 'Contact Support',
//               onPressed: () {
//                 // Add action to contact support if needed
//               },
//             )
//           : null,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Get state from providers
//     final svgContent = ref.watch(cardSvgContentProvider);
//     final membershipTypeName = ref.watch(cardMembershipTypeProvider);
//     final logoImageBytes = ref.watch(cardLogoImageBytesProvider);
//     final memberIconBytes = ref.watch(memberIconBytesProvider);
//     final emailIconBytes = ref.watch(emailIconBytesProvider);
//     final isDownloading = ref.watch(isDownloadingProvider);
//     final signatureUrl = ref.watch(signatureImageProvider);
//     final downloadProgress = ref.watch(downloadProgressProvider);
    
//     final bool isApproved = widget.cardData['status'] == 1 || widget.cardData['status'] == 4;
//     final bool isActive = widget.cardData['is_active'] == 1;
    
//     if (!isApproved) {
//       return _buildPendingApplicationView();
//     }
    
//     final screenWidth = MediaQuery.of(context).size.width;
//     final double titleSize = screenWidth * 0.05;
//     final double subtitleSize = screenWidth * 0.032;
    
//     Widget content = Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Header section
//         Text(
//           'Digital Membership Card',
//           style: GoogleFonts.poppins(
//             fontSize: titleSize,
//             fontWeight: FontWeight.w600,
//             color: primaryBlue,
//           ),
//         ),
        
//         const SizedBox(height: 8),
        
//         // Single row with inline badge
//         RichText(
//           text: TextSpan(
//             style: GoogleFonts.poppins(
//               fontSize: subtitleSize,
//               color: Colors.black87,
//             ),
//             children: [
//               const TextSpan(text: 'Your Digital Membership Card is '),
              
//               // Inline badge for Active/Inactive status
//               WidgetSpan(
//                 alignment: PlaceholderAlignment.middle,
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: isActive ? Colors.green.shade100 : Colors.red.shade100,
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(
//                       color: isActive ? Colors.green.shade300 : Colors.red.shade300,
//                       width: 1,
//                     ),
//                   ),
//                   child: Text(
//                     isActive ? 'Active' : 'Inactive',
//                     style: GoogleFonts.poppins(
//                       fontSize: subtitleSize * 0.9,
//                       fontWeight: FontWeight.w600,
//                       color: isActive ? Colors.green.shade800 : Colors.red.shade800,
//                     ),
//                   ),
//                 ),
//               ),
              
//               const TextSpan(text: '. Now, you are eligible to get all the membership benefits of Extratech Oval International Cricket Stadium'),
//             ],
//           ),
//         ),
        
//         const SizedBox(height: 16),
        
//         // Membership Card
//         RepaintBoundary(
//           key: _cardKey,
//           child: Card(
//             elevation: 8.0,
//             margin: const EdgeInsets.symmetric(vertical: 12),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(16.0),
//             ),
//             clipBehavior: Clip.antiAlias,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // Main card body with gradient background
//                 Container(
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       transform: GradientRotation(157 * 3.14159 / 180), // Convert 157deg to radians
//                       begin: Alignment.bottomLeft,
//                       end: Alignment.topLeft,
//                       stops: const [0.0, 0.37, 1.0], // Exact stops from CSS
//                       colors: [
//                         primaryBlue,    // rgb(39 94 174) at 0%
//                         secondaryBlue,  // rgb(47 100 170) at 37%
//                         pinkColor,      // rgba(220, 47, 160, 1) at 100%
//                       ],
//                     ),
//                   ),
//                   padding: const EdgeInsets.all(16),
//                   child: Stack(
//                     children: [
//                       // Watermark
//                       if (logoImageBytes != null)
//                         Positioned(
//                           left: -20,    // Extended further left for better coverage
//                           right: 100,    // Adjusted right margin
//                           top: -20,     // Extended up
//                           bottom: -40,  // Extended down
//                           child: Opacity(
//                             opacity: 0.7, // Optimized opacity
//                             child: Center(
//                               child: Transform.scale(
//                                 scale: 0.75, // Large watermark size
//                                 child: Image.memory(
//                                   logoImageBytes,
//                                   fit: BoxFit.contain,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
                      
//                       // Card content
//                       Column(
//                         children: [
//                           // TOP SECTION - Header with photo, name, email, member type
//                           _buildHeaderSection(
//                             membershipTypeName, 
//                             memberIconBytes, 
//                             emailIconBytes,
//                             isDownloading,
//                             downloadProgress,
//                             signatureUrl,
//                           ),
                          
//                           const SizedBox(height: 16),
                          
//                           // BOTTOM SECTION - Details and QR code
//                           Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               // Left column - Details section
//                               Expanded(
//                                 flex: 62,
//                                 child: _buildDetailsSection(),
//                               ),
                              
//                               const SizedBox(width: 16),
                              
//                               // Right column - QR code section
//                               Expanded(
//                                 flex: 38,
//                                 child: AspectRatio(
//                                   aspectRatio: 1.0,
//                                   child: Container(
//                                     decoration: BoxDecoration(
//                                       color: Colors.white,
//                                       borderRadius: BorderRadius.circular(4),
//                                       boxShadow: [
//                                         BoxShadow(
//                                           color: Colors.black.withOpacity(0.2),
//                                           blurRadius: 4,
//                                           offset: const Offset(0, 2),
//                                         ),
//                                       ],
//                                     ),
//                                     padding: const EdgeInsets.all(2),
//                                     child: svgContent != null
//                                       ? SvgPicture.string(
//                                           svgContent,
//                                           fit: BoxFit.contain,
//                                         )
//                                       : const Center(
//                                           child: Icon(
//                                             Icons.qr_code,
//                                             color: Colors.grey,
//                                             size: 50,
//                                           ),
//                                         ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
                
//                 // Pink footer with slogan
//                 Container(
//                   width: double.infinity,
//                   color: pinkBackground,
//                   padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
//                   child: Text(
//                     '"मेरो लगानी सिप सिक्न मात्र होइन, स्टेडियम बनाउन पनि!"',
//                     style: GoogleFonts.poppins(
//                       fontSize: 12,
//                       fontWeight: FontWeight.w600,
//                       color: sloganTextColor,
//                       height: 1.4,
//                       letterSpacing: 0.3,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
    
//     // Only apply fade transition if animation controller is initialized
//     if (_animationController != null && _fadeAnimation != null) {
//       return FadeTransition(
//         opacity: _fadeAnimation!,
//         child: content,
//       );
//     }
    
//     return content;
//   }
  
//   Widget _buildPendingApplicationView() {
//     return Card(
//       elevation: 8.0,
//       margin: const EdgeInsets.symmetric(vertical: 20),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(16.0),
//       ),
//       child: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             transform: GradientRotation(157 * 3.14159 / 180),
//             begin: Alignment.bottomLeft,
//             end: Alignment.topLeft,
//             stops: const [0.0, 0.37, 1.0],
//             colors: [
//               primaryBlue,
//               secondaryBlue,
//               pinkColor,
//             ],
//           ),
//           borderRadius: BorderRadius.circular(16.0),
//         ),
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.2),
//                 shape: BoxShape.circle,
//               ),
//               padding: const EdgeInsets.all(20),
//               child: const Icon(
//                 Icons.check_circle_outline,
//                 color: Colors.white,
//                 size: 50,
//               ),
//             ),
//             const SizedBox(height: 20),
//             Text(
//               'Application Submitted',
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.white,
//               ),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 12),
//             Text(
//               'Your membership card application has been submitted successfully and is awaiting approval.',
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 color: Colors.white.withOpacity(0.9),
//               ),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 24),
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.15),
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: Colors.white.withOpacity(0.3)),
//               ),
//               child: Row(
//                 children: [
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.3),
//                       shape: BoxShape.circle,
//                     ),
//                     padding: const EdgeInsets.all(8),
//                     child: const Icon(
//                       Icons.access_time,
//                       color: Colors.white,
//                       size: 20,
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Application Status',
//                           style: GoogleFonts.poppins(
//                             fontWeight: FontWeight.bold,
//                             fontSize: 16,
//                             color: Colors.white,
//                             height: 1.4,
//                             letterSpacing: 0.3,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           'Under Review',
//                           style: GoogleFonts.poppins(
//                             color: Colors.white.withOpacity(0.9),
//                             fontSize: 14,
//                             height: 1.4,
//                             letterSpacing: 0.3,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 20),
//             if (widget.cardData['qr_code_no'] != null)
//               Container(
//                 padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     const Icon(
//                       Icons.confirmation_number_outlined,
//                       size: 16,
//                       color: Colors.white,
//                     ),
//                     const SizedBox(width: 8),
//                     Text(
//                       'Reference: ${widget.cardData['qr_code_no']}',
//                       style: GoogleFonts.poppins(
//                         fontSize: 14,
//                         color: Colors.white,
//                         height: 1.4,
//                         letterSpacing: 0.3,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
  
//   Widget _buildHeaderSection(
//     String? membershipTypeName,
//     Uint8List? memberIconBytes,
//     Uint8List? emailIconBytes,
//     bool isDownloading,
//     double downloadProgress,
//     String? signatureUrl,
//   ) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Photo and signature column
//         Stack(
//           alignment: Alignment.bottomCenter,
//           clipBehavior: Clip.none,
//           children: [
//             // Profile photo with white border
//             Container(
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 border: Border.all(color: Colors.white, width: 2),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.2),
//                     blurRadius: 4,
//                     offset: const Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: ClipOval(
//                 child: SizedBox(
//                   width: 72,
//                   height: 72,
//                   child: Container(
//                     padding: const EdgeInsets.all(2),
//                     color: Colors.white,
//                     child: widget.cardData['photo_url'] != null
//                       ? Image.network(
//                           widget.cardData['photo_url'],
//                           fit: BoxFit.cover,
//                           width: 68,
//                           height: 68,
//                           errorBuilder: (context, error, stackTrace) => 
//                             Container(
//                               color: Colors.grey[200],
//                               child: const Icon(Icons.person, size: 36, color: Colors.grey),
//                             ),
//                         )
//                       : Container(
//                           color: Colors.grey[200],
//                           child: const Icon(Icons.person, size: 36, color: Colors.grey),
//                         ),
//                   ),
//                 ),
//               ),
//             ),
            
//             // Signature image positioned at the bottom of the profile photo
//             if (signatureUrl != null)
//               Positioned(
//                 bottom: -15,
//                 left: -5,
//                 child: SizedBox(
//                   height: 45,
//                   width: 100,
//                   child: Image.network(
//                     signatureUrl,
//                     fit: BoxFit.contain,
//                     errorBuilder: (context, error, stackTrace) => 
//                       const SizedBox.shrink(),
//                   ),
//                 ),
//               ),
//           ],
//         ),
        
//         const SizedBox(width: 12),
        
//         // Name, email, member info
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               // Name and download button
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   Expanded(
//                     child: Text(
//                       widget.cardData['name'] ?? 'Member Name',
//                       style: GoogleFonts.poppins(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                         color: textColor,
//                         height: 1.4,
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ),
//                   // Download button with loading indicator
//                   GestureDetector(
//                     onTap: isDownloading ? null : _downloadCard,
//                     child: isDownloading
//                       ? SizedBox(
//                           width: 24,
//                           height: 24,
//                           child: Stack(
//                             alignment: Alignment.center,
//                             children: [
//                               CircularProgressIndicator(
//                                 value: downloadProgress > 0 ? downloadProgress : null,
//                                 strokeWidth: 2,
//                                 valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
//                               ),
//                               if (downloadProgress > 0)
//                                 Text(
//                                   '${(downloadProgress * 100).round()}%',
//                                   style: const TextStyle(
//                                     color: Colors.white,
//                                     fontSize: 8,
//                                   ),
//                                 ),
//                             ],
//                           ),
//                         )
//                       : const Icon(
//                           Icons.file_download_outlined,
//                           color: Colors.white,
//                           size: 20,
//                         ),
//                   ),
//                 ],
//               ),
              
//               const SizedBox(height: 4),
              
//               // Email
//               Row(
//                 children: [
//                   emailIconBytes != null
//                     ? Image.memory(
//                         emailIconBytes,
//                         width: 14,
//                         height: 14,
//                         color: Colors.white,
//                       )
//                     : const Icon(
//                         Icons.email_outlined, 
//                         color: Colors.white, 
//                         size: 14
//                       ),
//                   const SizedBox(width: 4),
//                   Expanded(
//                     child: Text(
//                       widget.cardData['email'] ?? 'email@example.com',
//                       style: GoogleFonts.poppins(
//                         fontSize: 11,
//                         color: Colors.white,
//                         height: 1.4,
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ),
//                 ],
//               ),
              
//               const SizedBox(height: 4),
              
//               // Member type
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   memberIconBytes != null
//                     ? Image.memory(
//                         memberIconBytes,
//                         width: 14,
//                         height: 14,
//                         color: Colors.white,
//                       )
//                     : const Icon(
//                         Icons.person_outline, 
//                         color: Colors.white, 
//                         size: 14
//                       ),
//                   const SizedBox(width: 4),
//                   Text(
//                     membershipTypeName ?? 'Member',
//                     style: GoogleFonts.poppins(
//                       fontSize: 11,
//                       color: Colors.white,
//                       height: 1.4,
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildDetailsSection() {
//     const double labelSize = 12.0; 
//     const double valueSize = 12.0;
    
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildDetailRow('ID:', widget.cardData['qr_code_no']?.toString() ?? '', labelSize, valueSize),
//         const SizedBox(height: 8),
//         _buildDetailRow('Issued On:', _formatDate(widget.cardData['start_date']), labelSize, valueSize),
//         const SizedBox(height: 8),
//         _buildDetailRow('Expires:', _formatExpiryDate(), labelSize, valueSize),
//         const SizedBox(height: 8),
//         _buildAddressRow('Address:', widget.cardData['address'] ?? 'Not specified', labelSize, valueSize),
//       ],
//     );
//   }
  
//   Widget _buildDetailRow(String label, String value, double labelSize, double valueSize) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         SizedBox(
//           width: 70,
//           child: Text(
//             label,
//             style: GoogleFonts.poppins(
//               fontSize: labelSize,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//               height: 1.4,
//             ),
//           ),
//         ),
        
//         Expanded(
//           child: Text(
//             value,
//             style: GoogleFonts.poppins(
//               fontSize: valueSize,
//               color: Colors.white,
//               height: 1.4,
//             ),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//         ),
//       ],
//     );
//   }
  
//   Widget _buildAddressRow(String label, String value, double labelSize, double valueSize) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         SizedBox(
//           width: 70,
//           child: Text(
//             label,
//             style: GoogleFonts.poppins(
//               fontSize: labelSize,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//               height: 1.4,
//             ),
//           ),
//         ),
        
//         Expanded(
//           child: Text(
//             value,
//             style: GoogleFonts.poppins(
//               fontSize: valueSize,
//               color: Colors.white,
//               height: 1.2,
//             ),
//             softWrap: true,
//             maxLines: 2,
//             overflow: TextOverflow.clip,
//           ),
//         ),
//       ],
//     );
//   }
  
//   String _formatExpiryDate() {
//     if (widget.cardData['is_lifetime'] == 1) {
//       return 'Lifetime';
//     }
//     return _formatDate(widget.cardData['expiry_date']);
//   }
  
//   String _formatDate(String? dateString) {
//     if (dateString == null) return 'Not specified';
    
//     try {
//       final date = DateTime.parse(dateString);
//       final day = date.day.toString().padLeft(2, '0');
//       final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
//       final month = months[date.month - 1];
//       final year = date.year;
      
//       return '$day $month $year';
//     } catch (e) {
//       return dateString;
//     }
//   }
// }


































// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:http/http.dart' as http;

// // Local providers for the card widget
// final cardSvgContentProvider = StateProvider.autoDispose<String?>((ref) => null);
// final cardMembershipTypeProvider = StateProvider.autoDispose<String?>((ref) => 'Member');
// final cardLogoImageBytesProvider = StateProvider.autoDispose<Uint8List?>((ref) => null);
// final memberIconBytesProvider = StateProvider.autoDispose<Uint8List?>((ref) => null);
// final emailIconBytesProvider = StateProvider.autoDispose<Uint8List?>((ref) => null);
// final isDownloadingProvider = StateProvider.autoDispose<bool>((ref) => false);
// final signatureImageProvider = StateProvider.autoDispose<String?>((ref) => null);

// class MembershipCardDisplay extends ConsumerStatefulWidget {
//   final Map<String, dynamic> cardData;
//   final List<Map<String, dynamic>>? membershipTypes;

//   const MembershipCardDisplay({
//     super.key, 
//     required this.cardData, 
//     this.membershipTypes,
//   });
  
//   @override
//   ConsumerState<MembershipCardDisplay> createState() => _MembershipCardDisplayState();
// }

// class _MembershipCardDisplayState extends ConsumerState<MembershipCardDisplay> with SingleTickerProviderStateMixin {
//   // Colors from design - exactly as specified in your CSS
//   final Color primaryBlue = const Color.fromRGBO(39, 94, 174, 1);    // rgb(39 94 174)
//   final Color secondaryBlue = const Color.fromRGBO(47, 100, 170, 1); // rgb(47 100 170) 
//   final Color pinkColor = const Color.fromRGBO(220, 47, 160, 1);     // rgba(220, 47, 160, 1)
//   final Color textColor = Colors.white;
//   final Color pinkBackground = const Color(0xD6FFA3E6); // rgba(255, 163, 230, 0.84)
//   final Color sloganTextColor = const Color(0xFF1e4c84);

//   // Card key for screenshots
//   final GlobalKey _cardKey = GlobalKey();
  
//   // Animation controller
//   AnimationController? _animationController;
//   Animation<double>? _fadeAnimation;
  
//   @override
//   void initState() {
//     super.initState();
    
//     // Initialize the animation controller
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
    
//     // Initialize the fade animation
//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController!,
//         curve: Curves.easeIn,
//       ),
//     );
    
//     // Start the animation
//     _animationController!.forward();
    
//     // Use postFrameCallback to update providers AFTER build is complete
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _processQrCode();
//       _getMembershipTypeName();
//       _loadAssets();
//       _fetchSignatureImage(); // New method to fetch signature
//     });
    
//     // Explicitly allow screenshots
//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    
//     // Disable secure display flags
//     SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
//       systemStatusBarContrastEnforced: false,
//     ));
//   }
  
//   @override
//   void dispose() {
//     _animationController?.dispose();
//     super.dispose();
//   }

//   // New method to fetch signature image from API
//   Future<void> _fetchSignatureImage() async {
//     try {
//       final response = await http.get(
//         Uri.parse('https://extratech.extratechweb.com/api/settings-data')
//       );
      
//       if (response.statusCode == 200) {
//         final Map<String, dynamic> data = json.decode(response.body);
//         final List<dynamic> settings = data['settings'];
        
//         for (final setting in settings) {
//           if (setting['slug'] == 'membership-signature') {
//             final signatureUrl = 'https://extratech.extratechweb.com/${setting['file_path']}';
//             if (mounted) {
//               ref.read(signatureImageProvider.notifier).state = signatureUrl;
//             }
//             break;
//           }
//         }
//       }
//     } catch (e) {
//       debugPrint('Error fetching signature: $e');
//     }
//   }
  
//   Future<void> _loadAssets() async {
//     try {
//       // Load watermark logo
//       final ByteData logoData = await rootBundle.load('assets/card/oval.png');
//       if (mounted) {
//         ref.read(cardLogoImageBytesProvider.notifier).state = logoData.buffer.asUint8List();
//       }
      
//       // Load member icon
//       final ByteData memberIconData = await rootBundle.load('assets/card/member_icon.png');
//       if (mounted) {
//         ref.read(memberIconBytesProvider.notifier).state = memberIconData.buffer.asUint8List();
//       }
      
//       // Load email icon
//       final ByteData emailIconData = await rootBundle.load('assets/card/email_icon.png');
//       if (mounted) {
//         ref.read(emailIconBytesProvider.notifier).state = emailIconData.buffer.asUint8List();
//       }
      
//     } catch (e) {
//       debugPrint('Error loading assets: $e');
      
//       // Try alternate paths if main paths fail
//       _tryAlternativeAssetPaths();
//     }
//   }
  
//   Future<void> _tryAlternativeAssetPaths() async {
//     try {
//       final List<String> possiblePaths = [
//         'assets/Oval Logo.png',
//         'assets/images/Oval Logo.png',
//         'assets/extratech-oval-logo.png',
//       ];
      
//       for (final path in possiblePaths) {
//         try {
//           final ByteData data = await rootBundle.load(path);
//           if (mounted) {
//             ref.read(cardLogoImageBytesProvider.notifier).state = data.buffer.asUint8List();
//             break;
//           }
//         } catch (e) {
//           // Continue to next path
//         }
//       }
//     } catch (e) {
//       debugPrint('Error loading alternative assets: $e');
//     }
//   }
  
//   void _getMembershipTypeName() {
//     final cardTypeId = widget.cardData['card_type_id'];
//     String? typeName;
    
//     if (cardTypeId != null && widget.membershipTypes != null) {
//       for (final type in widget.membershipTypes!) {
//         if (type['id'] == cardTypeId) {
//           typeName = type['type'];
//           break;
//         }
//       }
//     }
    
//     if (mounted) {
//       ref.read(cardMembershipTypeProvider.notifier).state = 
//         typeName ?? widget.cardData['card_type'] ?? 'Member';
//     }
//   }
  
//   void _processQrCode() {
//     if (!mounted) return;
    
//     if (widget.cardData.containsKey('qr_code')) {
//       try {
//         final qrCodeData = widget.cardData['qr_code'].toString();
        
//         if (qrCodeData.startsWith('data:image/svg+xml;base64,')) {
//           final base64String = qrCodeData.split('base64,')[1];
//           final bytes = base64Decode(base64String);
//           final svgString = utf8.decode(bytes);
          
//           ref.read(cardSvgContentProvider.notifier).state = svgString;
//         }
//       } catch (e) {
//         debugPrint('Error processing QR: $e');
//       }
//     }
//   }
  
//   void _downloadCard() {
//     ref.read(isDownloadingProvider.notifier).state = true;
    
//     // Simulate a delay and reset the state
//     Future.delayed(const Duration(seconds: 1), () {
//       if (mounted) {
//         ref.read(isDownloadingProvider.notifier).state = false;
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Card downloaded successfully')),
//         );
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Get state from providers
//     final svgContent = ref.watch(cardSvgContentProvider);
//     final membershipTypeName = ref.watch(cardMembershipTypeProvider);
//     final logoImageBytes = ref.watch(cardLogoImageBytesProvider);
//     final memberIconBytes = ref.watch(memberIconBytesProvider);
//     final emailIconBytes = ref.watch(emailIconBytesProvider);
//     final isDownloading = ref.watch(isDownloadingProvider);
//     final signatureUrl = ref.watch(signatureImageProvider);
    
//     final bool isApproved = widget.cardData['status'] == 1 || widget.cardData['status'] == 4;
//     final bool isActive = widget.cardData['is_active'] == 1;
    
//     if (!isApproved) {
//       return _buildPendingApplicationView();
//     }
    
//     final screenWidth = MediaQuery.of(context).size.width;
//     final double titleSize = screenWidth * 0.05;
//     final double subtitleSize = screenWidth * 0.032;
    
//     Widget content = Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Header section
//         Text(
//           'Digital Membership Card',
//           style: GoogleFonts.poppins(
//             fontSize: titleSize,
//             fontWeight: FontWeight.w600,
//             color: primaryBlue,
//           ),
//         ),
        
//         const SizedBox(height: 8),
        
//         // ENHANCED: Single row with inline badge - FIXED
//         RichText(
//           text: TextSpan(
//             style: GoogleFonts.poppins(
//               fontSize: subtitleSize,
//               color: Colors.black87,
//             ),
//             children: [
//               const TextSpan(text: 'Your Digital Membership Card is '),
              
//               // Inline badge for Active/Inactive status
//               WidgetSpan(
//                 alignment: PlaceholderAlignment.middle,
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: isActive ? Colors.green.shade100 : Colors.red.shade100,
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(
//                       color: isActive ? Colors.green.shade300 : Colors.red.shade300,
//                       width: 1,
//                     ),
//                   ),
//                   child: Text(
//                     isActive ? 'Active' : 'Inactive',
//                     style: GoogleFonts.poppins(
//                       fontSize: subtitleSize * 0.9,
//                       fontWeight: FontWeight.w600,
//                       color: isActive ? Colors.green.shade800 : Colors.red.shade800,
//                     ),
//                   ),
//                 ),
//               ),
              
//               const TextSpan(text: '. Now, you are eligible to get all the membership benefits of Extratech Oval International Cricket Stadium'),
//             ],
//           ),
//         ),
        
//         const SizedBox(height: 16),
        
//         // Membership Card
//         RepaintBoundary(
//           key: _cardKey,
//           child: Card(
//             elevation: 8.0,
//             margin: const EdgeInsets.symmetric(vertical: 12),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(16.0),
//             ),
//             clipBehavior: Clip.antiAlias,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // Main card body with FIXED gradient background matching CSS exactly
//                 Container(
//                   decoration: BoxDecoration(
//                     // FIXED: Correct gradient direction - blue on left, pink on right
//                     gradient: LinearGradient(
//                       transform: GradientRotation(157 * 3.14159 / 180), // Convert 157deg to radians
//                       begin: Alignment.bottomLeft,
//                       end: Alignment.topLeft,
//                       stops: const [0.0, 0.37, 1.0], // Exact stops from CSS
//                       colors: [
//                         primaryBlue,    // rgb(39 94 174) at 0%
//                         secondaryBlue,  // rgb(47 100 170) at 37%
//                         pinkColor,      // rgba(220, 47, 160, 1) at 100%
//                       ],
//                     ),
//                   ),
//                   padding: const EdgeInsets.all(16),
//                   child: Stack(
//                     children: [
//                       // FIXED: Enhanced watermark visibility
//                       if (logoImageBytes != null)
//                         Positioned(
//                           left: -20,    // Extended further left for better coverage
//                           right: 100,    // Adjusted right margin
//                           top: -20,     // Extended up
//                           bottom: -40,  // Extended down
//                           child: Opacity(
//                             opacity: 0.7, // Optimized opacity for visibility without overwhelming content
//                             child: Center(
//                               child: Transform.scale(
//                                 scale: 0.75, // Large watermark size
//                                 child: Image.memory(
//                                   logoImageBytes,
//                                   fit: BoxFit.contain,
//                                   // FIXED: Removed problematic color blending for natural visibility
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
                      
//                       // Card content
//                       Column(
//                         children: [
//                           // TOP SECTION - Header with photo, name, email, member type
//                           _buildHeaderSection(
//                             membershipTypeName, 
//                             memberIconBytes, 
//                             emailIconBytes,
//                             isDownloading,
//                             signatureUrl,
//                           ),
                          
//                           const SizedBox(height: 16),
                          
//                           // BOTTOM SECTION - Details and QR code
//                           Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               // Left column - Details section
//                               Expanded(
//                                 flex: 62,
//                                 child: _buildDetailsSection(),
//                               ),
                              
//                               const SizedBox(width: 16),
                              
//                               // Right column - QR code section
//                               Expanded(
//                                 flex: 38,
//                                 child: AspectRatio(
//                                   aspectRatio: 1.0,
//                                   child: Container(
//                                     decoration: BoxDecoration(
//                                       color: Colors.white,
//                                       borderRadius: BorderRadius.circular(4),
//                                       boxShadow: [
//                                         BoxShadow(
//                                           color: Colors.black.withOpacity(0.2),
//                                           blurRadius: 4,
//                                           offset: const Offset(0, 2),
//                                         ),
//                                       ],
//                                     ),
//                                     padding: const EdgeInsets.all(2),
//                                     child: svgContent != null
//                                       ? SvgPicture.string(
//                                           svgContent,
//                                           fit: BoxFit.contain,
//                                         )
//                                       : const Center(
//                                           child: Icon(
//                                             Icons.qr_code,
//                                             color: Colors.grey,
//                                             size: 50,
//                                           ),
//                                         ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
                
//                 // Pink footer with slogan
//                 Container(
//                   width: double.infinity,
//                   color: pinkBackground,
//                   padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
//                   child: Text(
//                     '"मेरो लगानी सिप सिक्न मात्र होइन, स्टेडियम बनाउन पनि!"',
//                     style: GoogleFonts.poppins(
//                       fontSize: 12,
//                       fontWeight: FontWeight.w600,
//                       color: sloganTextColor,
//                       height: 1.4,
//                       letterSpacing: 0.3,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
    
//     // Only apply fade transition if animation controller is initialized
//     if (_animationController != null && _fadeAnimation != null) {
//       return FadeTransition(
//         opacity: _fadeAnimation!,
//         child: content,
//       );
//     }
    
//     return content;
//   }
  
//   Widget _buildPendingApplicationView() {
//     return Card(
//       elevation: 8.0,
//       margin: const EdgeInsets.symmetric(vertical: 20),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(16.0),
//       ),
//       child: Container(
//         decoration: BoxDecoration(
//           // FIXED: Use the same corrected gradient for consistency
//           gradient: LinearGradient(
//             transform: GradientRotation(157 * 3.14159 / 180),
//             begin: Alignment.bottomLeft,
//             end: Alignment.topLeft,
//             stops: const [0.0, 0.37, 1.0],
//             colors: [
//               primaryBlue,
//               secondaryBlue,
//               pinkColor,
//             ],
//           ),
//           borderRadius: BorderRadius.circular(16.0),
//         ),
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.2),
//                 shape: BoxShape.circle,
//               ),
//               padding: const EdgeInsets.all(20),
//               child: const Icon(
//                 Icons.check_circle_outline,
//                 color: Colors.white,
//                 size: 50,
//               ),
//             ),
//             const SizedBox(height: 20),
//             Text(
//               'Application Submitted',
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.white,
//               ),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 12),
//             Text(
//               'Your membership card application has been submitted successfully and is awaiting approval.',
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 color: Colors.white.withOpacity(0.9),
//               ),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 24),
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.15),
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: Colors.white.withOpacity(0.3)),
//               ),
//               child: Row(
//                 children: [
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.3),
//                       shape: BoxShape.circle,
//                     ),
//                     padding: const EdgeInsets.all(8),
//                     child: const Icon(
//                       Icons.access_time,
//                       color: Colors.white,
//                       size: 20,
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Application Status',
//                           style: GoogleFonts.poppins(
//                             fontWeight: FontWeight.bold,
//                             fontSize: 16,
//                             color: Colors.white,
//                             height: 1.4,
//                             letterSpacing: 0.3,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           'Under Review',
//                           style: GoogleFonts.poppins(
//                             color: Colors.white.withOpacity(0.9),
//                             fontSize: 14,
//                             height: 1.4,
//                             letterSpacing: 0.3,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 20),
//             if (widget.cardData['qr_code_no'] != null)
//               Container(
//                 padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     const Icon(
//                       Icons.confirmation_number_outlined,
//                       size: 16,
//                       color: Colors.white,
//                     ),
//                     const SizedBox(width: 8),
//                     Text(
//                       'Reference: ${widget.cardData['qr_code_no']}',
//                       style: GoogleFonts.poppins(
//                         fontSize: 14,
//                         color: Colors.white,
//                         height: 1.4,
//                         letterSpacing: 0.3,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
  
//   Widget _buildHeaderSection(
//     String? membershipTypeName,
//     Uint8List? memberIconBytes,
//     Uint8List? emailIconBytes,
//     bool isDownloading,
//     String? signatureUrl,
//   ) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Photo and signature column
//         Stack(
//           alignment: Alignment.bottomCenter,
//           clipBehavior: Clip.none,
//           children: [
//             // Profile photo with refined white border
//             Container(
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 border: Border.all(color: Colors.white, width: 2), // Reduced border width from 3px to 2px
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.2),
//                     blurRadius: 4,
//                     offset: const Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: ClipOval(
//                 child: SizedBox(
//                   width: 72, // Overall size including border
//                   height: 72,
//                   child: Container(
//                     padding: const EdgeInsets.all(2), // Small internal padding to avoid edge clipping
//                     color: Colors.white,
//                     child: widget.cardData['photo_url'] != null
//                       ? Image.network(
//                           widget.cardData['photo_url'],
//                           fit: BoxFit.cover,
//                           width: 68,
//                           height: 68,
//                           errorBuilder: (context, error, stackTrace) => 
//                             Container(
//                               color: Colors.grey[200],
//                               child: const Icon(Icons.person, size: 36, color: Colors.grey),
//                             ),
//                         )
//                       : Container(
//                           color: Colors.grey[200],
//                           child: const Icon(Icons.person, size: 36, color: Colors.grey),
//                         ),
//                   ),
//                 ),
//               ),
//             ),
            
//             // Signature image positioned at the bottom of the profile photo
//             // Signature image positioned to partially overlay the profile photo
//             if (signatureUrl != null)
//             Positioned(
//                 bottom: -15, // Move up from -25 to -15 (higher position)
//                 left: -5,   // Slight left offset to better center the signature
//                 child: SizedBox(
//                 height: 45, // Increase from 35 to 45
//                 width: 100, // Increase from 80 to 100
//                 child: Image.network(
//                     signatureUrl,
//                     fit: BoxFit.contain,
//                     errorBuilder: (context, error, stackTrace) => 
//                     const SizedBox.shrink(),
//                 ),
//                 ),
//             ),
//           ],
//         ),
        
//         const SizedBox(width: 12),
        
//         // Name, email, member info
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               // Name and download button
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   Expanded(
//                     child: Text(
//                       widget.cardData['name'] ?? 'Member Name',
//                       style: GoogleFonts.poppins(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                         color: textColor,
//                         height: 1.4,
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ),
//                   GestureDetector(
//                     onTap: isDownloading ? null : _downloadCard,
//                     child: isDownloading
//                       ? const SizedBox(
//                           width: 20,
//                           height: 20,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                           ),
//                         )
//                       : const Icon(
//                           Icons.file_download_outlined,
//                           color: Colors.white,
//                           size: 20,
//                         ),
//                   ),
//                 ],
//               ),
              
//               const SizedBox(height: 4),
              
//               // Email
//               Row(
//                 children: [
//                   emailIconBytes != null
//                     ? Image.memory(
//                         emailIconBytes,
//                         width: 14,
//                         height: 14,
//                         color: Colors.white,
//                       )
//                     : const Icon(
//                         Icons.email_outlined, 
//                         color: Colors.white, 
//                         size: 14
//                       ),
//                   const SizedBox(width: 4),
//                   Expanded(
//                     child: Text(
//                       widget.cardData['email'] ?? 'email@example.com',
//                       style: GoogleFonts.poppins(
//                         fontSize: 11,
//                         color: Colors.white,
//                         height: 1.4,
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ),
//                 ],
//               ),
              
//               const SizedBox(height: 4),
              
//               // Member type
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   memberIconBytes != null
//                     ? Image.memory(
//                         memberIconBytes,
//                         width: 14,
//                         height: 14,
//                         color: Colors.white,
//                       )
//                     : const Icon(
//                         Icons.person_outline, 
//                         color: Colors.white, 
//                         size: 14
//                       ),
//                   const SizedBox(width: 4),
//                   Text(
//                     membershipTypeName ?? 'Member',
//                     style: GoogleFonts.poppins(
//                       fontSize: 11,
//                       color: Colors.white,
//                       height: 1.4,
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildDetailsSection() {
//     // Use consistent font sizes with proper spacing
//     const double labelSize = 12.0; 
//     const double valueSize = 12.0;
    
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildDetailRow('ID:', widget.cardData['qr_code_no']?.toString() ?? '', labelSize, valueSize),
//         const SizedBox(height: 8),
//         _buildDetailRow('Issued On:', _formatDate(widget.cardData['start_date']), labelSize, valueSize),
//         const SizedBox(height: 8),
//         _buildDetailRow('Expires:', _formatExpiryDate(), labelSize, valueSize),
//         const SizedBox(height: 8),
//         _buildAddressRow('Address:', widget.cardData['address'] ?? 'Not specified', labelSize, valueSize),
//       ],
//     );
//   }
  
//   Widget _buildDetailRow(String label, String value, double labelSize, double valueSize) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         SizedBox(
//           width: 70,
//           child: Text(
//             label,
//             style: GoogleFonts.poppins(
//               fontSize: labelSize,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//               height: 1.4,
//             ),
//           ),
//         ),
        
//         Expanded(
//           child: Text(
//             value,
//             style: GoogleFonts.poppins(
//               fontSize: valueSize,
//               color: Colors.white,
//               height: 1.4,
//             ),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//         ),
//       ],
//     );
//   }
  
//   Widget _buildAddressRow(String label, String value, double labelSize, double valueSize) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         SizedBox(
//           width: 70,
//           child: Text(
//             label,
//             style: GoogleFonts.poppins(
//               fontSize: labelSize,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//               height: 1.4,
//             ),
//           ),
//         ),
        
//         Expanded(
//           child: Text(
//             value,
//             style: GoogleFonts.poppins(
//               fontSize: valueSize,
//               color: Colors.white,
//               height: 1.2,
//             ),
//             softWrap: true,
//             maxLines: 2,
//             overflow: TextOverflow.clip,
//           ),
//         ),
//       ],
//     );
//   }
  
//   String _formatExpiryDate() {
//     if (widget.cardData['is_lifetime'] == 1) {
//       return 'Lifetime';
//     }
//     return _formatDate(widget.cardData['expiry_date']);
//   }
  
//   String _formatDate(String? dateString) {
//     if (dateString == null) return 'Not specified';
    
//     try {
//       final date = DateTime.parse(dateString);
//       final day = date.day.toString().padLeft(2, '0');
//       final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
//       final month = months[date.month - 1];
//       final year = date.year;
      
//       return '$day $month $year';
//     } catch (e) {
//       return dateString;
//     }
//   }
// }















// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// // Local providers for the card widget
// final cardSvgContentProvider = StateProvider.autoDispose<String?>((ref) => null);
// final cardMembershipTypeProvider = StateProvider.autoDispose<String?>((ref) => 'Member');
// final cardLogoImageBytesProvider = StateProvider.autoDispose<Uint8List?>((ref) => null);
// final memberIconBytesProvider = StateProvider.autoDispose<Uint8List?>((ref) => null);
// final emailIconBytesProvider = StateProvider.autoDispose<Uint8List?>((ref) => null);
// final isDownloadingProvider = StateProvider.autoDispose<bool>((ref) => false);

// class MembershipCardDisplay extends ConsumerStatefulWidget {
//   final Map<String, dynamic> cardData;
//   final List<Map<String, dynamic>>? membershipTypes;

//   const MembershipCardDisplay({
//     super.key, 
//     required this.cardData, 
//     this.membershipTypes,
//   });
  
//   @override
//   ConsumerState<MembershipCardDisplay> createState() => _MembershipCardDisplayState();
// }

// class _MembershipCardDisplayState extends ConsumerState<MembershipCardDisplay> with SingleTickerProviderStateMixin {
//   // Colors from design - exactly as specified in your CSS
//   final Color primaryBlue = const Color.fromRGBO(39, 94, 174, 1);    // rgb(39 94 174)
//   final Color secondaryBlue = const Color.fromRGBO(47, 100, 170, 1); // rgb(47 100 170) 
//   final Color pinkColor = const Color.fromRGBO(220, 47, 160, 1);     // rgba(220, 47, 160, 1)
//   final Color textColor = Colors.white;
//   final Color pinkBackground = const Color(0xD6FFA3E6); // rgba(255, 163, 230, 0.84)
//   final Color sloganTextColor = const Color(0xFF1e4c84);

//   // Card key for screenshots
//   final GlobalKey _cardKey = GlobalKey();
  
//   // Animation controller
//   AnimationController? _animationController;
//   Animation<double>? _fadeAnimation;
  
//   @override
//   void initState() {
//     super.initState();
    
//     // Initialize the animation controller
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
    
//     // Initialize the fade animation
//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController!,
//         curve: Curves.easeIn,
//       ),
//     );
    
//     // Start the animation
//     _animationController!.forward();
    
//     // Use postFrameCallback to update providers AFTER build is complete
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _processQrCode();
//       _getMembershipTypeName();
//       _loadAssets();
//     });
    
//     // Explicitly allow screenshots
//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    
//     // Disable secure display flags
//     SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
//       systemStatusBarContrastEnforced: false,
//     ));
//   }
  
//   @override
//   void dispose() {
//     _animationController?.dispose();
//     super.dispose();
//   }
  
//   Future<void> _loadAssets() async {
//     try {
//       // Load watermark logo
//       final ByteData logoData = await rootBundle.load('assets/card/oval.png');
//       if (mounted) {
//         ref.read(cardLogoImageBytesProvider.notifier).state = logoData.buffer.asUint8List();
//       }
      
//       // Load member icon
//       final ByteData memberIconData = await rootBundle.load('assets/card/member_icon.png');
//       if (mounted) {
//         ref.read(memberIconBytesProvider.notifier).state = memberIconData.buffer.asUint8List();
//       }
      
//       // Load email icon
//       final ByteData emailIconData = await rootBundle.load('assets/card/email_icon.png');
//       if (mounted) {
//         ref.read(emailIconBytesProvider.notifier).state = emailIconData.buffer.asUint8List();
//       }
      
//     } catch (e) {
//       debugPrint('Error loading assets: $e');
      
//       // Try alternate paths if main paths fail
//       _tryAlternativeAssetPaths();
//     }
//   }
  
//   Future<void> _tryAlternativeAssetPaths() async {
//     try {
//       final List<String> possiblePaths = [
//         'assets/Oval Logo.png',
//         'assets/images/Oval Logo.png',
//         'assets/extratech-oval-logo.png',
//       ];
      
//       for (final path in possiblePaths) {
//         try {
//           final ByteData data = await rootBundle.load(path);
//           if (mounted) {
//             ref.read(cardLogoImageBytesProvider.notifier).state = data.buffer.asUint8List();
//             break;
//           }
//         } catch (e) {
//           // Continue to next path
//         }
//       }
//     } catch (e) {
//       debugPrint('Error loading alternative assets: $e');
//     }
//   }
  
//   void _getMembershipTypeName() {
//     final cardTypeId = widget.cardData['card_type_id'];
//     String? typeName;
    
//     if (cardTypeId != null && widget.membershipTypes != null) {
//       for (final type in widget.membershipTypes!) {
//         if (type['id'] == cardTypeId) {
//           typeName = type['type'];
//           break;
//         }
//       }
//     }
    
//     if (mounted) {
//       ref.read(cardMembershipTypeProvider.notifier).state = 
//         typeName ?? widget.cardData['card_type'] ?? 'Member';
//     }
//   }
  
//   void _processQrCode() {
//     if (!mounted) return;
    
//     if (widget.cardData.containsKey('qr_code')) {
//       try {
//         final qrCodeData = widget.cardData['qr_code'].toString();
        
//         if (qrCodeData.startsWith('data:image/svg+xml;base64,')) {
//           final base64String = qrCodeData.split('base64,')[1];
//           final bytes = base64Decode(base64String);
//           final svgString = utf8.decode(bytes);
          
//           ref.read(cardSvgContentProvider.notifier).state = svgString;
//         }
//       } catch (e) {
//         debugPrint('Error processing QR: $e');
//       }
//     }
//   }
  
//   void _downloadCard() {
//     ref.read(isDownloadingProvider.notifier).state = true;
    
//     // Simulate a delay and reset the state
//     Future.delayed(const Duration(seconds: 1), () {
//       if (mounted) {
//         ref.read(isDownloadingProvider.notifier).state = false;
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Card downloaded successfully')),
//         );
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Get state from providers
//     final svgContent = ref.watch(cardSvgContentProvider);
//     final membershipTypeName = ref.watch(cardMembershipTypeProvider);
//     final logoImageBytes = ref.watch(cardLogoImageBytesProvider);
//     final memberIconBytes = ref.watch(memberIconBytesProvider);
//     final emailIconBytes = ref.watch(emailIconBytesProvider);
//     final isDownloading = ref.watch(isDownloadingProvider);
    
//     final bool isApproved = widget.cardData['status'] == 1 || widget.cardData['status'] == 4;
//     final bool isActive = widget.cardData['is_active'] == 1;
    
//     if (!isApproved) {
//       return _buildPendingApplicationView();
//     }
    
//     final screenWidth = MediaQuery.of(context).size.width;
//     final double titleSize = screenWidth * 0.05;
//     final double subtitleSize = screenWidth * 0.032;
    
//     Widget content = Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Header section
//         Text(
//           'Digital Membership Card',
//           style: GoogleFonts.poppins(
//             fontSize: titleSize,
//             fontWeight: FontWeight.w600,
//             color: primaryBlue,
//           ),
//         ),
        
//         const SizedBox(height: 8),
        
//         // ENHANCED: Single row with inline badge - FIXED
//         RichText(
//           text: TextSpan(
//             style: GoogleFonts.poppins(
//               fontSize: subtitleSize,
//               color: Colors.black87,
//             ),
//             children: [
//               const TextSpan(text: 'Your Digital Membership Card is '),
              
//               // Inline badge for Active/Inactive status
//               WidgetSpan(
//                 alignment: PlaceholderAlignment.middle,
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: isActive ? Colors.green.shade100 : Colors.red.shade100,
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(
//                       color: isActive ? Colors.green.shade300 : Colors.red.shade300,
//                       width: 1,
//                     ),
//                   ),
//                   child: Text(
//                     isActive ? 'Active' : 'Inactive',
//                     style: GoogleFonts.poppins(
//                       fontSize: subtitleSize * 0.9,
//                       fontWeight: FontWeight.w600,
//                       color: isActive ? Colors.green.shade800 : Colors.red.shade800,
//                     ),
//                   ),
//                 ),
//               ),
              
//               const TextSpan(text: '. Now, you are eligible to get all the membership benefits of Extratech Oval International Cricket Stadium'),
//             ],
//           ),
//         ),
        
//         const SizedBox(height: 16),
        
//         // Membership Card
//         RepaintBoundary(
//           key: _cardKey,
//           child: Card(
//             elevation: 8.0,
//             margin: const EdgeInsets.symmetric(vertical: 12),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(16.0),
//             ),
//             clipBehavior: Clip.antiAlias,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // Main card body with FIXED gradient background matching CSS exactly
//                 Container(
//                   decoration: BoxDecoration(
//                     // FIXED: Correct gradient direction - blue on left, pink on right
//                     gradient: LinearGradient(
//                       transform: GradientRotation(157 * 3.14159 / 180), // Convert 157deg to radians
//                       begin: Alignment.bottomLeft,
//                       end: Alignment.topLeft,
//                       stops: const [0.0, 0.37, 1.0], // Exact stops from CSS
//                       colors: [
//                         primaryBlue,    // rgb(39 94 174) at 0%
//                         secondaryBlue,  // rgb(47 100 170) at 37%
//                         pinkColor,      // rgba(220, 47, 160, 1) at 100%
//                       ],
//                     ),
//                   ),
//                   padding: const EdgeInsets.all(16),
//                   child: Stack(
//                     children: [
//                       // FIXED: Enhanced watermark visibility
//                       if (logoImageBytes != null)
//                         Positioned(
//                           left: -20,    // Extended further left for better coverage
//                           right: 100,    // Adjusted right margin
//                           top: -20,     // Extended up
//                           bottom: -40,  // Extended down
//                           child: Opacity(
//                             opacity: 0.7, // Optimized opacity for visibility without overwhelming content
//                             child: Center(
//                               child: Transform.scale(
//                                 scale: 0.75, // Large watermark size
//                                 child: Image.memory(
//                                   logoImageBytes,
//                                   fit: BoxFit.contain,
//                                   // FIXED: Removed problematic color blending for natural visibility
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
                      
//                       // Card content
//                       Column(
//                         children: [
//                           // TOP SECTION - Header with photo, name, email, member type
//                           _buildHeaderSection(
//                             membershipTypeName, 
//                             memberIconBytes, 
//                             emailIconBytes,
//                             isDownloading,
//                           ),
                          
//                           const SizedBox(height: 16),
                          
//                           // BOTTOM SECTION - Details and QR code
//                           Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               // Left column - Details section
//                               Expanded(
//                                 flex: 62,
//                                 child: _buildDetailsSection(),
//                               ),
                              
//                               const SizedBox(width: 16),
                              
//                               // Right column - QR code section
//                               Expanded(
//                                 flex: 38,
//                                 child: AspectRatio(
//                                   aspectRatio: 1.0,
//                                   child: Container(
//                                     decoration: BoxDecoration(
//                                       color: Colors.white,
//                                       borderRadius: BorderRadius.circular(4),
//                                       boxShadow: [
//                                         BoxShadow(
//                                           color: Colors.black.withOpacity(0.2),
//                                           blurRadius: 4,
//                                           offset: const Offset(0, 2),
//                                         ),
//                                       ],
//                                     ),
//                                     padding: const EdgeInsets.all(2),
//                                     child: svgContent != null
//                                       ? SvgPicture.string(
//                                           svgContent,
//                                           fit: BoxFit.contain,
//                                         )
//                                       : const Center(
//                                           child: Icon(
//                                             Icons.qr_code,
//                                             color: Colors.grey,
//                                             size: 50,
//                                           ),
//                                         ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
                
//                 // Pink footer with slogan
//                 Container(
//                   width: double.infinity,
//                   color: pinkBackground,
//                   padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
//                   child: Text(
//                     '"मेरो लगानी सिप सिक्न मात्र होइन, स्टेडियम बनाउन पनि!"',
//                     style: GoogleFonts.poppins(
//                       fontSize: 12,
//                       fontWeight: FontWeight.w600,
//                       color: sloganTextColor,
//                       height: 1.4,
//                       letterSpacing: 0.3,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
    
//     // Only apply fade transition if animation controller is initialized
//     if (_animationController != null && _fadeAnimation != null) {
//       return FadeTransition(
//         opacity: _fadeAnimation!,
//         child: content,
//       );
//     }
    
//     return content;
//   }
  
//   Widget _buildPendingApplicationView() {
//     return Card(
//       elevation: 8.0,
//       margin: const EdgeInsets.symmetric(vertical: 20),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(16.0),
//       ),
//       child: Container(
//         decoration: BoxDecoration(
//           // FIXED: Use the same corrected gradient for consistency
//           gradient: LinearGradient(
//             transform: GradientRotation(157 * 3.14159 / 180),
//             begin: Alignment.bottomLeft,
//             end: Alignment.topLeft,
//             stops: const [0.0, 0.37, 1.0],
//             colors: [
//               primaryBlue,
//               secondaryBlue,
//               pinkColor,
//             ],
//           ),
//           borderRadius: BorderRadius.circular(16.0),
//         ),
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.2),
//                 shape: BoxShape.circle,
//               ),
//               padding: const EdgeInsets.all(20),
//               child: const Icon(
//                 Icons.check_circle_outline,
//                 color: Colors.white,
//                 size: 50,
//               ),
//             ),
//             const SizedBox(height: 20),
//             Text(
//               'Application Submitted',
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.white,
//               ),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 12),
//             Text(
//               'Your membership card application has been submitted successfully and is awaiting approval.',
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 color: Colors.white.withOpacity(0.9),
//               ),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 24),
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.15),
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: Colors.white.withOpacity(0.3)),
//               ),
//               child: Row(
//                 children: [
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.3),
//                       shape: BoxShape.circle,
//                     ),
//                     padding: const EdgeInsets.all(8),
//                     child: const Icon(
//                       Icons.access_time,
//                       color: Colors.white,
//                       size: 20,
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Application Status',
//                           style: GoogleFonts.poppins(
//                             fontWeight: FontWeight.bold,
//                             fontSize: 16,
//                             color: Colors.white,
//                             height: 1.4,
//                             letterSpacing: 0.3,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           'Under Review',
//                           style: GoogleFonts.poppins(
//                             color: Colors.white.withOpacity(0.9),
//                             fontSize: 14,
//                             height: 1.4,
//                             letterSpacing: 0.3,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 20),
//             if (widget.cardData['qr_code_no'] != null)
//               Container(
//                 padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     const Icon(
//                       Icons.confirmation_number_outlined,
//                       size: 16,
//                       color: Colors.white,
//                     ),
//                     const SizedBox(width: 8),
//                     Text(
//                       'Reference: ${widget.cardData['qr_code_no']}',
//                       style: GoogleFonts.poppins(
//                         fontSize: 14,
//                         color: Colors.white,
//                         height: 1.4,
//                         letterSpacing: 0.3,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
  
//   Widget _buildHeaderSection(
//     String? membershipTypeName,
//     Uint8List? memberIconBytes,
//     Uint8List? emailIconBytes,
//     bool isDownloading,
//   ) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // FIXED: Profile photo with refined white border
//         // The key change here is to use ClipOval with a Container instead of nested CircleAvatars
//         // This gives us precise control over the border thickness and eliminates unwanted gaps
//         Container(
//           decoration: BoxDecoration(
//             shape: BoxShape.circle,
//             border: Border.all(color: Colors.white, width: 2), // Reduced border width from 3px to 2px
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.2),
//                 blurRadius: 4,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: ClipOval(
//             child: SizedBox(
//               width: 72, // Overall size including border
//               height: 72,
//               child: Container(
//                 padding: const EdgeInsets.all(2), // Small internal padding to avoid edge clipping
//                 color: Colors.white,
//                 child: widget.cardData['photo_url'] != null
//                   ? Image.network(
//                       widget.cardData['photo_url'],
//                       fit: BoxFit.cover,
//                       width: 68,
//                       height: 68,
//                       errorBuilder: (context, error, stackTrace) => 
//                         Container(
//                           color: Colors.grey[200],
//                           child: const Icon(Icons.person, size: 36, color: Colors.grey),
//                         ),
//                     )
//                   : Container(
//                       color: Colors.grey[200],
//                       child: const Icon(Icons.person, size: 36, color: Colors.grey),
//                     ),
//               ),
//             ),
//           ),
//         ),
        
//         const SizedBox(width: 12),
        
//         // Name, email, member info
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               // Name and download button
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   Expanded(
//                     child: Text(
//                       widget.cardData['name'] ?? 'Member Name',
//                       style: GoogleFonts.poppins(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                         color: textColor,
//                         height: 1.4,
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ),
//                   GestureDetector(
//                     onTap: isDownloading ? null : _downloadCard,
//                     child: isDownloading
//                       ? const SizedBox(
//                           width: 20,
//                           height: 20,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                           ),
//                         )
//                       : const Icon(
//                           Icons.file_download_outlined,
//                           color: Colors.white,
//                           size: 20,
//                         ),
//                   ),
//                 ],
//               ),
              
//               const SizedBox(height: 4),
              
//               // Email
//               Row(
//                 children: [
//                   emailIconBytes != null
//                     ? Image.memory(
//                         emailIconBytes,
//                         width: 14,
//                         height: 14,
//                         color: Colors.white,
//                       )
//                     : const Icon(
//                         Icons.email_outlined, 
//                         color: Colors.white, 
//                         size: 14
//                       ),
//                   const SizedBox(width: 4),
//                   Expanded(
//                     child: Text(
//                       widget.cardData['email'] ?? 'email@example.com',
//                       style: GoogleFonts.poppins(
//                         fontSize: 11,
//                         color: Colors.white,
//                         height: 1.4,
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ),
//                 ],
//               ),
              
//               const SizedBox(height: 4),
              
//               // Member type
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   memberIconBytes != null
//                     ? Image.memory(
//                         memberIconBytes,
//                         width: 14,
//                         height: 14,
//                         color: Colors.white,
//                       )
//                     : const Icon(
//                         Icons.person_outline, 
//                         color: Colors.white, 
//                         size: 14
//                       ),
//                   const SizedBox(width: 4),
//                   Text(
//                     membershipTypeName ?? 'Member',
//                     style: GoogleFonts.poppins(
//                       fontSize: 11,
//                       color: Colors.white,
//                       height: 1.4,
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildDetailsSection() {
//     // Use consistent font sizes with proper spacing
//     const double labelSize = 12.0; 
//     const double valueSize = 12.0;
    
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildDetailRow('ID:', widget.cardData['qr_code_no']?.toString() ?? '', labelSize, valueSize),
//         const SizedBox(height: 8),
//         _buildDetailRow('Issued On:', _formatDate(widget.cardData['start_date']), labelSize, valueSize),
//         const SizedBox(height: 8),
//         _buildDetailRow('Expires:', _formatExpiryDate(), labelSize, valueSize),
//         const SizedBox(height: 8),
//         _buildAddressRow('Address:', widget.cardData['address'] ?? 'Not specified', labelSize, valueSize),
//       ],
//     );
//   }
  
//   Widget _buildDetailRow(String label, String value, double labelSize, double valueSize) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         SizedBox(
//           width: 70,
//           child: Text(
//             label,
//             style: GoogleFonts.poppins(
//               fontSize: labelSize,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//               height: 1.4,
//             ),
//           ),
//         ),
        
//         Expanded(
//           child: Text(
//             value,
//             style: GoogleFonts.poppins(
//               fontSize: valueSize,
//               color: Colors.white,
//               height: 1.4,
//             ),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//         ),
//       ],
//     );
//   }
  
//   Widget _buildAddressRow(String label, String value, double labelSize, double valueSize) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         SizedBox(
//           width: 70,
//           child: Text(
//             label,
//             style: GoogleFonts.poppins(
//               fontSize: labelSize,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//               height: 1.4,
//             ),
//           ),
//         ),
        
//         Expanded(
//           child: Text(
//             value,
//             style: GoogleFonts.poppins(
//               fontSize: valueSize,
//               color: Colors.white,
//               height: 1.2,
//             ),
//             softWrap: true,
//             maxLines: 2,
//             overflow: TextOverflow.clip,
//           ),
//         ),
//       ],
//     );
//   }
  
//   String _formatExpiryDate() {
//     if (widget.cardData['is_lifetime'] == 1) {
//       return 'Lifetime';
//     }
//     return _formatDate(widget.cardData['expiry_date']);
//   }
  
//   String _formatDate(String? dateString) {
//     if (dateString == null) return 'Not specified';
    
//     try {
//       final date = DateTime.parse(dateString);
//       final day = date.day.toString().padLeft(2, '0');
//       final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
//       final month = months[date.month - 1];
//       final year = date.year;
      
//       return '$day $month $year';
//     } catch (e) {
//       return dateString;
//     }
//   }
// }