import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ems/models/user_detail.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_html/flutter_html.dart';
import 'package:ems/src/core/services/secure_storage_service.dart';

class TermsAndConditionWidget extends StatefulWidget {
  final UserDetail? userDetail;
  
  const TermsAndConditionWidget({
    super.key,
    required this.userDetail,
  });

  @override
  State<TermsAndConditionWidget> createState() => _TermsAndConditionWidgetState();
}

class _TermsAndConditionWidgetState extends State<TermsAndConditionWidget> {
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _sections = [];
  
  // Track expanded state for each section separately
  Map<int, bool> _expandedSections = {};

  @override
  void initState() {
    super.initState();
    _fetchTermsAndCondition();
  }

  Future<void> _fetchTermsAndCondition() async {
    if (widget.userDetail == null) {
      debugPrint('TermsWidget: userDetail is null');
      setState(() {
        _isLoading = false;
        _error = 'No user information available';
      });
      return;
    }

    debugPrint('TermsWidget: term_and_condition value: ${widget.userDetail!.termAndCondition}');
    
    if (widget.userDetail!.termAndCondition.isEmpty) {
      debugPrint('TermsWidget: term_and_condition is empty');
      setState(() {
        _isLoading = false;
        _error = 'No terms and condition information available';
      });
      return;
    }

    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // Get credentials from secure storage
      final email = await SecureStorageService.getUserEmail();
      final password = await SecureStorageService.getUserPassword();
      
      debugPrint('TermsWidget: Retrieved credentials - Email: $email, Password exists: ${password != null}');
      
      if (email == null || password == null) {
        throw Exception('Stored credentials not found. Email: ${email != null}, Password: ${password != null}');
      }
      
      // Use the same login endpoint to get terms and conditions
      final loginUrl = 'https://extratech.extratechweb.com/api/auth/login';
      debugPrint('TermsWidget: Making API request to: $loginUrl');

      final requestBody = {
        'email': email,
        'password': password,
        'get_terms': widget.userDetail!.termAndCondition
      };
      
      final loginResponse = await http.post(
        Uri.parse(loginUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(requestBody),
      );

      debugPrint('TermsWidget: API Response Status Code: ${loginResponse.statusCode}');
      
      if (loginResponse.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(loginResponse.body);
        debugPrint('TermsWidget: Response keys: ${data.keys.toList()}');
        
        // Reset sections
        _sections = [];
        
        // Section 1: Terms & Conditions
        if (data.containsKey('termsAndConditionFirstPage')) {
          _sections.add({
            'title': 'Terms & Condition',
            'content': _processContent(data['termsAndConditionFirstPage'])
          });
          _expandedSections[0] = false; // Initialize to collapsed
        }
        
        // Section 2: Privacy Statement and Declaration (combined)
        String privacyContent = '';
        
        // Combine second and third page content
        if (data.containsKey('termsAndConditionSecondPage')) {
          privacyContent += data['termsAndConditionSecondPage'];
        }
        
        if (data.containsKey('termsAndConditionThirdPage')) {
          if (privacyContent.isNotEmpty) {
            privacyContent += '<br><br>';
          }
          privacyContent += data['termsAndConditionThirdPage'];
        }
        
        if (privacyContent.isNotEmpty) {
          _sections.add({
            'title': 'Privacy Statement and Declaration',
            'content': _processContent(privacyContent)
          });
          _expandedSections[1] = false; // Initialize to collapsed
        }
        
        if (_sections.isNotEmpty) {
          debugPrint('TermsWidget: Created ${_sections.length} sections');
          if (mounted) {
            setState(() {
              _isLoading = false;
            });
          }
        } else {
          debugPrint('TermsWidget: No terms content found in response');
          if (mounted) {
            setState(() {
              _isLoading = false;
              _error = 'Terms and conditions not found in response';
            });
          }
        }
      } else {
        throw Exception('Failed to load terms and conditions: ${loginResponse.statusCode}');
      }
    } catch (e) {
      debugPrint('TermsWidget: Error fetching terms: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = 'Error loading terms: $e';
        });
      }
    }
  }

  String _processContent(String htmlContent) {
    // Remove the existing <li> tags and create a custom formatted list
    String plainContent = htmlContent.replaceAll('<li>', '').replaceAll('</li>', '<br>');
    
    // Split the content by <br> tags to get individual items
    List<String> items = plainContent.split('<br>');
    
    // Rebuild the HTML with proper formatting
    StringBuffer processedContent = StringBuffer();
    
    // Add a wrapper div with justified alignment
    processedContent.write('<div style="text-align: justify;">');
    
    int listItemCount = 0;
    
    for (int i = 0; i < items.length; i++) {
      String item = items[i].trim();
      if (item.isEmpty) continue;
      
      // Check if this is a declaration paragraph starting with a number (like "5. I declare...")
      if (RegExp(r'^\s*\d+\.\s+I\s+declare').hasMatch(item)) {
        // This is a declaration paragraph, not a numbered list item
        processedContent.write(
          '<p style="margin-bottom: 12px; text-align: justify;">${item}</p>'
        );
      } 
      // Check if it's any other paragraph starting with a number pattern
      else if (RegExp(r'^\s*\d+\.\s+').hasMatch(item)) {
        // This might be a declaration paragraph that doesn't start with "I declare"
        // Just preserve it as is without adding to the numbering
        processedContent.write(
          '<p style="margin-bottom: 12px; text-align: justify;">${item}</p>'
        );
      } 
      else {
        // Regular list item - apply auto-numbering
        listItemCount++;
        // Clean any existing numbering patterns
        String cleanItem = item.replaceAll(RegExp(r'^\s*0\.\s*\d+\.\s*'), '');
        
        // Create a paragraph with proper indentation and margin for better readability
        processedContent.write(
          '<p style="margin-bottom: 12px; text-indent: 0; padding-left: 20px; position: relative;">'
          '<span style="position: absolute; left: 0;">$listItemCount.</span> $cleanItem'
          '</p>'
        );
      }
    }
    
    processedContent.write('</div>');
    
    return processedContent.toString();
  }

  void _toggleSectionExpanded(int sectionIndex) {
    setState(() {
      _expandedSections[sectionIndex] = !(_expandedSections[sectionIndex] ?? false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFA1A1A1).withOpacity(0.25),
            spreadRadius: 1,
            blurRadius: 5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          _buildSignatureSection(),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF205EB5),
                ),
              ),
            )
          else if (_error != null)
            _buildErrorMessage()
          else
            ..._sections.asMap().entries.map((entry) => 
              _buildTermsSection(entry.key, entry.value['title'], entry.value['content'])
            ).toList(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        'Signature and Acceptance',
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF111213)
        ),
      ),
    );
  }

  Widget _buildSignatureSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'Student\'s full name as a signature',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: const Color(0xFF205EB5),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        _buildInfoRow(
          Icons.edit_outlined,
          'Signature',
          widget.userDetail?.signature ?? 'Not provided',
        ),
      ],
    );
  }

  Widget _buildErrorMessage() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _error!,
            style: GoogleFonts.poppins(
              color: Colors.red,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              _fetchTermsAndCondition();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF205EB5),
              foregroundColor: Colors.white,
            ),
            child: Text(
              'Retry',
              style: GoogleFonts.poppins(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermsSection(int index, String title, String content) {
    bool isExpanded = _expandedSections[index] ?? false;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 8),
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: isExpanded ? null : 150,
            constraints: isExpanded ? null : const BoxConstraints(maxHeight: 150),
            child: ClipRect(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Html(
                  data: content,
                  style: {
                    "body": Style(
                      fontSize: FontSize(16),
                      fontFamily: 'Poppins',
                      color: const Color(0xFFA1A1A1),
                      textAlign: TextAlign.justify,
                    ),
                    "p": Style(
                      margin: Margins.only(bottom: 12),
                      textAlign: TextAlign.justify,
                    ),
                    "div": Style(
                      textAlign: TextAlign.justify,
                    ),
                    "span": Style(
                      fontWeight: FontWeight.w500,
                    ),
                    "a": Style(
                      color: const Color(0xFF205EB5),
                      textDecoration: TextDecoration.none,
                    ),
                  },
                  onAnchorTap: (url, _, __) {
                    if (url != null) {
                      // Handle link tapping if needed
                    }
                  },
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Center(
              child: ElevatedButton(
                onPressed: () => _toggleSectionExpanded(index),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF205EB5),
                  foregroundColor: const Color(0XFFFFFFFF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  isExpanded ? 'Show Less' : 'Show More',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
          if (index < _sections.length - 1)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Divider(
                color: Colors.grey[300],
                thickness: 1.0,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFF205EB5),
            size: 24,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: const Color(0xFFA1A1A1),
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








