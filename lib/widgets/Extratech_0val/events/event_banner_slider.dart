
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:ems/models/events/event_model.dart';

class EventBannerSlider extends StatefulWidget {
  final List<BannerSlide> bannerSlides;
  
  const EventBannerSlider({
    Key? key,
    required this.bannerSlides,
  }) : super(key: key);

  @override
  State<EventBannerSlider> createState() => _EventBannerSliderState();
}

class _EventBannerSliderState extends State<EventBannerSlider> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _timer;
  
  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }
  
  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }
  
  void _startAutoSlide() {
    // Only set up timer if there are multiple slides
    if (widget.bannerSlides.length <= 1) return;
    
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_currentPage < widget.bannerSlides.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }
      
      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeIn,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // If no slides, show placeholder
    if (widget.bannerSlides.isEmpty) {
      return Container(
        margin: const EdgeInsets.all(16),
        height: 135,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Text('No events available', style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.all(16),
      height: 135,
      child: Stack(
        children: [
          // Banner PageView
          PageView.builder(
            controller: _pageController,
            itemCount: widget.bannerSlides.length,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  widget.bannerSlides[index].imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
                // When using network images:
                // child: Image.network(
                //   widget.bannerSlides[index].imageUrl,
                //   fit: BoxFit.cover,
                //   width: double.infinity,
                //   loadingBuilder: (context, child, loadingProgress) {
                //     if (loadingProgress == null) return child;
                //     return Center(
                //       child: CircularProgressIndicator(
                //         value: loadingProgress.expectedTotalBytes != null
                //           ? loadingProgress.cumulativeBytesLoaded / 
                //             loadingProgress.expectedTotalBytes!
                //           : null,
                //       ),
                //     );
                //   },
                //   errorBuilder: (context, error, stackTrace) {
                //     return Container(
                //       color: Colors.grey[300],
                //       child: const Center(
                //         child: Icon(Icons.error_outline, color: Colors.red),
                //       ),
                //     );
                //   },
                // ),
              );
            },
          ),
          
          // Indicator dots
          if (widget.bannerSlides.length > 1)
            Positioned(
              bottom: 8,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.bannerSlides.length,
                  (index) => Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentPage == index
                          ? const Color(0xFF2764CC)
                          : Colors.white.withOpacity(0.5),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}