import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class EventBannerShimmerLoading extends StatelessWidget {
  const EventBannerShimmerLoading({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        margin: const EdgeInsets.all(16),
        height: 135,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

class EventGridShimmerLoading extends StatelessWidget {
  const EventGridShimmerLoading({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = (screenWidth - 48) / 2; // 2 cards per row with 16px spacing
    
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16.0,
            mainAxisSpacing: 16.0,
            childAspectRatio: cardWidth / (cardWidth * 1.88),
          ),
          itemCount: 4, // Show 4 shimmer placeholders
          itemBuilder: (context, index) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image placeholder
                  Container(
                    height: 165,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                    ),
                  ),
                  
                  // Content placeholders
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title placeholder
                        Container(
                          height: 16,
                          width: double.infinity,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 16,
                          width: cardWidth * 0.7,
                          color: Colors.white,
                        ),
                        
                        const SizedBox(height: 12),
                        
                        // Date placeholder
                        Container(
                          height: 12,
                          width: cardWidth * 0.8,
                          color: Colors.white,
                        ),
                        
                        const SizedBox(height: 12),
                        
                        // Location placeholder
                        Container(
                          height: 12,
                          width: double.infinity,
                          color: Colors.white,
                        ),
                        
                        const SizedBox(height: 12),
                        
                        // Price placeholder
                        Container(
                          height: 12,
                          width: cardWidth * 0.6,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}