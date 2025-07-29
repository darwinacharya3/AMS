import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ems/models/events/event_model.dart';
import 'package:ems/src/features/extratech_oval/events/presentation/screens/event_details_screen.dart';

class EventCard extends StatelessWidget {
  final Event event;
  
  const EventCard({
    Key? key,
    required this.event,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Format date
    final dateFormat = DateFormat('MMM dd, yyyy');
    final formattedDate = dateFormat.format(event.date);
    
    return GestureDetector(
      onTap: () {
        // Navigate to event details screen (to be implemented)
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EventDetailsScreen(event: event),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event Image
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              child: Image.asset(
                event.imageUrl,
                width: double.infinity,
                height: 165,
                fit: BoxFit.cover,
              ),
              // When using network images:
              // child: Image.network(
              //   event.imageUrl,
              //   width: double.infinity,
              //   height: 165,
              //   fit: BoxFit.cover,
              //   loadingBuilder: (context, child, loadingProgress) {
              //     if (loadingProgress == null) return child;
              //     return Container(
              //       height: 165,
              //       decoration: BoxDecoration(
              //         color: Colors.grey[300],
              //       ),
              //       child: Center(
              //         child: CircularProgressIndicator(
              //           value: loadingProgress.expectedTotalBytes != null
              //             ? loadingProgress.cumulativeBytesLoaded / 
              //               loadingProgress.expectedTotalBytes!
              //             : null,
              //         ),
              //       ),
              //     );
              //   },
              //   errorBuilder: (context, error, stackTrace) {
              //     return Container(
              //       height: 165,
              //       color: Colors.grey[300],
              //       child: const Center(
              //         child: Icon(Icons.error_outline, color: Colors.red),
              //       ),
              //     );
              //   },
              // ),
            ),
            
            // Event Details
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Event Title
                  SizedBox(
                    height: 41,
                    child: Text(
                      event.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111213),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  
                  const SizedBox(height: 6),
                  
                  // Date
                  Container(
                    height: 22,
                    child: Row(
                      children: [
                        Image.asset(
                          'assets/icon/calender-icon.png',
                          width: 16,
                          height: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          formattedDate,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF111213),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 4),
                  
                  // Location
                  Container(
                    height: 35,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Image.asset(
                            'assets/icon/location-icon.png',
                            width: 16,
                            height: 16,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            event.location,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFA1A1A1),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 4),
                  
                  // Price
                  Container(
                    height: 21,
                    child: Row(
                      children: [
                        Image.asset(
                          'assets/icon/price-icon.png',
                          width: 16,
                          height: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Rs. ${event.minPrice.toStringAsFixed(0)} - Rs. ${event.maxPrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFE52596),
                          ),
                        ),
                      ],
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