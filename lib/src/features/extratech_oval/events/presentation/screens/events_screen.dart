import 'package:flutter/material.dart';
import 'package:ems/models/events/event_model.dart';
import 'package:ems/services/Extratech_oval/events/events_service.dart';
import 'package:ems/src/features/extratech_oval/presentation/widgets/events/event_banner_slider.dart';
import 'package:ems/src/features/extratech_oval/presentation/widgets/events/event_category_tabs.dart';
import 'package:ems/src/features/extratech_oval/presentation/widgets/events/event_card.dart';
import 'package:ems/src/features/extratech_oval/presentation/widgets/events/event_shimmer_loading.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({Key? key}) : super(key: key);

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final EventsService _eventsService = EventsServiceProvider.getService();
  final List<String> _categories = ['All', 'Games', 'Concerts', 'Workshops'];
  
  String _selectedCategory = 'All';
  bool _isLoading = true;
  List<BannerSlide> _bannerSlides = [];
  List<Event> _events = [];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Load banners and events concurrently
      final bannersFuture = _eventsService.getBannerSlides();
      final eventsFuture = _eventsService.getAllEvents();
      
      final results = await Future.wait([bannersFuture, eventsFuture]);
      
      setState(() {
        _bannerSlides = results[0] as List<BannerSlide>;
        _events = results[1] as List<Event>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      // Show error snackbar or dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load events: $e')),
      );
    }
  }

  Future<void> _onCategorySelected(String category) async {
    if (_selectedCategory == category) return;
    
    setState(() {
      _selectedCategory = category;
      _isLoading = true;
    });

    try {
      final List<Event> events = category == 'All'
          ? await _eventsService.getAllEvents()
          : await _eventsService.getEventsByCategory(category);
          
      setState(() {
        _events = events;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      // Show error snackbar or dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load $category events: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = (screenWidth - 48) / 2; // 2 cards per row with 16px spacing
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Image.asset(
              'assets/icon/event-icon.png',
              width: 24,
              height: 24,
              color: const Color(0xFF2764CC),
            ),
            const SizedBox(width: 8),
            Text(
              'Events',
              style: TextStyle(
                color: const Color(0xFF2764CC),
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadInitialData,
        child: CustomScrollView(
          slivers: [
            // Banner Slider
            SliverToBoxAdapter(
              child: _isLoading && _bannerSlides.isEmpty
                  ? EventBannerShimmerLoading()
                  : EventBannerSlider(bannerSlides: _bannerSlides),
            ),
            
            // Category Tabs
            SliverToBoxAdapter(
              child: EventCategoryTabs(
                categories: _categories,
                selectedCategory: _selectedCategory,
                onCategorySelected: _onCategorySelected,
              ),
            ),
            
            // Divider
            SliverToBoxAdapter(
              child: Divider(
                color: Colors.grey[200],
                thickness: 1,
              ),
            ),
            
            // Events Grid
            _isLoading
                ? SliverToBoxAdapter(child: EventGridShimmerLoading())
                : SliverPadding(
                    padding: const EdgeInsets.all(16.0),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16.0,
                        mainAxisSpacing: 16.0,
                        childAspectRatio: cardWidth / (cardWidth * 1.88), // Aspect ratio based on card dimensions (165.5 x 309)
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => EventCard(event: _events[index]),
                        childCount: _events.length,
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
