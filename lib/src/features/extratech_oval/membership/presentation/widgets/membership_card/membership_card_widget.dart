// presentation/widgets/membership_card_widget.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ems/src/features/extratech_oval/membership/domain/entities/membership_entity.dart';
import 'package:ems/src/features/extratech_oval/membership/domain/entities/membership_type_entity.dart';
import 'package:ems/src/features/extratech_oval/membership/presentation/bloc/membership_card/membershipcard_bloc.dart';
import 'package:ems/src/features/extratech_oval/membership/presentation/bloc/membership_card/membershipcard_state.dart';
import 'download_button_widget.dart';

class MembershipCardWidget extends StatefulWidget {
  final MembershipEntity membership;
  final List<MembershipTypeEntity> membershipTypes;
  final String? signatureUrl;
  final VoidCallback onDownload;

  const MembershipCardWidget({
    super.key,
    required this.membership,
    required this.membershipTypes,
    this.signatureUrl,
    required this.onDownload,
  });

  @override
  State<MembershipCardWidget> createState() => _MembershipCardWidgetState();
}

class _MembershipCardWidgetState extends State<MembershipCardWidget>
    with SingleTickerProviderStateMixin {
  // Colors from design
  final Color primaryBlue = const Color.fromRGBO(39, 94, 174, 1);
  final Color secondaryBlue = const Color.fromRGBO(47, 100, 170, 1);
  final Color pinkColor = const Color.fromRGBO(220, 47, 160, 1);
  final Color textColor = Colors.white;
  final Color pinkBackground = const Color(0xD6FFA3E6);
  final Color sloganTextColor = const Color(0xFF1e4c84);

  // Animation controller
  AnimationController? _animationController;
  Animation<double>? _fadeAnimation;

  // Asset bytes
  Uint8List? _logoImageBytes;
  Uint8List? _memberIconBytes;
  Uint8List? _emailIconBytes;

  // SVG content for QR code
  String? _svgContent;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController!,
        curve: Curves.easeIn,
      ),
    );
    
    _animationController!.forward();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAssets();
      _processQrCode();
    });
  }

  @override
  void dispose() {
    _animationController?.dispose();
    super.dispose();
  }

  Future<void> _loadAssets() async {
    try {
      final ByteData logoData = await rootBundle.load('assets/card/oval.png');
      final ByteData memberIconData = await rootBundle.load('assets/card/member_icon.png');
      final ByteData emailIconData = await rootBundle.load('assets/card/email_icon.png');
      
      if (mounted) {
        setState(() {
          _logoImageBytes = logoData.buffer.asUint8List();
          _memberIconBytes = memberIconData.buffer.asUint8List();
          _emailIconBytes = emailIconData.buffer.asUint8List();
        });
      }
    } catch (e) {
      debugPrint('Error loading assets: $e');
    }
  }

  void _processQrCode() {
    if (widget.membership.qrCode != null) {
      try {
        final qrCodeData = widget.membership.qrCode!;
        
        if (qrCodeData.startsWith('data:image/svg+xml;base64,')) {
          final base64String = qrCodeData.split('base64,')[1];
          final bytes = base64Decode(base64String);
          final svgString = utf8.decode(bytes);
          
          if (mounted) {
            setState(() {
              _svgContent = svgString;
            });
          }
        }
      } catch (e) {
        debugPrint('Error processing QR: $e');
      }
    }
  }

  String _getMembershipTypeName() {
    if (widget.membership.cardTypeId != null && widget.membershipTypes.isNotEmpty) {
      for (final type in widget.membershipTypes) {
        if (type.id == widget.membership.cardTypeId) {
          return type.name;
        }
      }
    }
    return widget.membership.cardType ?? 'Member';
  }

  @override
  Widget build(BuildContext context) {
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
        
        // Status description
        RichText(
          text: TextSpan(
            style: GoogleFonts.poppins(
              fontSize: subtitleSize,
              color: Colors.black87,
            ),
            children: [
              const TextSpan(text: 'Your Digital Membership Card is '),
              
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: widget.membership.isActive ? Colors.green.shade100 : Colors.red.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: widget.membership.isActive ? Colors.green.shade300 : Colors.red.shade300,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    widget.membership.isActive ? 'Active' : 'Inactive',
                    style: GoogleFonts.poppins(
                      fontSize: subtitleSize * 0.9,
                      fontWeight: FontWeight.w600,
                      color: widget.membership.isActive ? Colors.green.shade800 : Colors.red.shade800,
                    ),
                  ),
                ),
              ),
              
              const TextSpan(
                text: '. Now, you are eligible to get all the membership benefits of Extratech Oval International Cricket Stadium'
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Membership Card
        Card(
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
                    transform: GradientRotation(157 * 3.14159 / 180),
                    begin: Alignment.bottomLeft,
                    end: Alignment.topLeft,
                    stops: const [0.0, 0.37, 1.0],
                    colors: [primaryBlue, secondaryBlue, pinkColor],
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: Stack(
                  children: [
                    // Watermark
                    if (_logoImageBytes != null)
                      Positioned(
                        left: -20,
                        right: 100,
                        top: -20,
                        bottom: -40,
                        child: Opacity(
                          opacity: 0.7,
                          child: Center(
                            child: Transform.scale(
                              scale: 0.75,
                              child: Image.memory(
                                _logoImageBytes!,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ),
                    
                    // Card content
                    Column(
                      children: [
                        // Header section
                        _buildHeaderSection(),
                        
                        const SizedBox(height: 16),
                        
                        // Bottom section
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Details section
                            Expanded(
                              flex: 62,
                              child: _buildDetailsSection(),
                            ),
                            
                            const SizedBox(width: 16),
                            
                            // QR code section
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
                                  child: _svgContent != null
                                    ? SvgPicture.string(
                                        _svgContent!,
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
      ],
    );

    if (_animationController != null && _fadeAnimation != null) {
      return FadeTransition(
        opacity: _fadeAnimation!,
        child: content,
      );
    }

    return content;
  }

  Widget _buildHeaderSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Photo and signature column
        Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            // Profile photo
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
                    child: widget.membership.photoUrl != null
                      ? Image.network(
                          widget.membership.photoUrl!,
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
            
            // Signature image
            if (widget.signatureUrl != null)
              Positioned(
                bottom: -15,
                left: -5,
                child: SizedBox(
                  height: 45,
                  width: 100,
                  child: Image.network(
                    widget.signatureUrl!,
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
            children: [
              // Name and download button
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.membership.name ?? 'Member Name',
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
                  BlocBuilder<MembershipBloc, MembershipState>(
                    builder: (context, state) {
                      return DownloadButtonWidget(
                        onPressed: widget.onDownload,
                        isDownloading: state is MembershipDownloading,
                        progress: state is MembershipDownloading ? state.progress : 0.0,
                      );
                    },
                  ),
                ],
              ),
              
              const SizedBox(height: 4),
              
              // Email
              Row(
                children: [
                  _emailIconBytes != null
                    ? Image.memory(_emailIconBytes!, width: 14, height: 14, color: Colors.white)
                    : const Icon(Icons.email_outlined, color: Colors.white, size: 14),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      widget.membership.email ?? 'email@example.com',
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
                children: [
                  _memberIconBytes != null
                    ? Image.memory(_memberIconBytes!, width: 14, height: 14, color: Colors.white)
                    : const Icon(Icons.person_outline, color: Colors.white, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    _getMembershipTypeName(),
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.white,
                      height: 1.4,
                    ),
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
        _buildDetailRow('ID:', widget.membership.qrCodeNo ?? '', labelSize, valueSize),
        const SizedBox(height: 8),
        _buildDetailRow('Issued On:', _formatDate(widget.membership.startDate), labelSize, valueSize),
        const SizedBox(height: 8),
        _buildDetailRow('Expires:', _formatExpiryDate(), labelSize, valueSize),
        const SizedBox(height: 8),
        _buildAddressRow('Address:', widget.membership.address ?? 'Not specified', labelSize, valueSize),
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
    if (widget.membership.isLifetime) {
      return 'Lifetime';
    }
    return _formatDate(widget.membership.expiryDate);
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