import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mahafort/AdminDashboard/model/addfort_model.dart';
import 'package:mahafort/screens/home/bottomnevigation.dart';
import 'package:mahafort/AdminDashboard/Controllers/fortadd_controller.dart';
import 'package:mahafort/screens/details/details.dart';
import 'package:mahafort/screens/other_services/map_screen.dart';
import 'package:mahafort/screens/other_services/save_bookmark_screen.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

List<FortModel> wishlist = [];

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({Key? key}) : super(key: key);

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen>
    with SingleTickerProviderStateMixin {
  String selectedCity = "All Cities";
  String searchQuery = "";
  late TabController _tabController;
  final FortController _fortController = FortController();

  final List<String> cities = [
    "All Cities",
    "Pune",
    "Satara",
    "Kolhapur",
    "Raigad",
    "Sindhudurg",
    "Others",
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 248, 240, 236),
      appBar: AppBar(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
        backgroundColor: const Color.fromARGB(255, 248, 116, 67),
        title: Text(
          "Explore Forts",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 22),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => const Bottomnavigationbars()));
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark, color: Colors.black),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WishlistScreen()),
              ).then((_) => setState(() {}));
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TextField(
              onChanged: (value) => setState(() => searchQuery = value.toLowerCase()),
              style: GoogleFonts.poppins(),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                suffixIcon: GestureDetector(
                  onTap: showCityDialog,
                  child: const Icon(Icons.filter_list, color: Colors.black),
                ),
                hintText: "Search for a fort...",
                hintStyle: GoogleFonts.poppins(),
                filled: true,
                fillColor: const Color.fromARGB(255, 247, 226, 219),
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
         TabBar(
  isScrollable: true, // 👈 Makes the tabs scrollable
  controller: _tabController,
  indicatorColor: Colors.deepOrange,
  indicatorWeight: 3,
  labelStyle: GoogleFonts.poppins(
    fontWeight: FontWeight.w600,
    fontSize: 15,
  ),
  tabs: const [
    Tab(text: "All"),
    Tab(text: "Easy"),
    Tab(text: "Moderate"),
    Tab(text: "Hard"),
  ],
),

          Expanded(
            child: StreamBuilder<List<FortModel>>(
              stream: _fortController.getFortsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Text("No forts found",
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w500)),
                  );
                }

                final forts = snapshot.data!.where((fort) {
                  final matchesCity = selectedCity == "All Cities" ||
                      fort.city.toLowerCase() == selectedCity.toLowerCase();
                  final matchesSearch =
                      fort.name.toLowerCase().contains(searchQuery);
                  return matchesCity && matchesSearch;
                }).toList();

                return TabBarView(
                  controller: _tabController,
                  children: [
                    buildFortList(forts, "All"),
                    buildFortList(forts, "Easy"),
                    buildFortList(forts, "Moderate"),
                    buildFortList(forts, "Hard"),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget buildFortList(List<FortModel> forts, String difficultyFilter) {
    final filteredForts = forts.where((fort) {
      return difficultyFilter == "All" || fort.difficulty == difficultyFilter;
    }).toList();

    if (filteredForts.isEmpty) {
      return Center(
        child: Text("No forts found",
            style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      itemCount: filteredForts.length,
      itemBuilder: (context, index) {
        final fort = filteredForts[index];
       return FortCardFromModel(fort: fort);

      },
    );
  }

  void showCityDialog() {
    showDialog(
      context: context,
      builder: (context) {
        String tempCity = selectedCity;
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: StatefulBuilder(
            builder: (context, setDialogState) {
              return SizedBox(
                height: 550,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text("Select City",
                          style: GoogleFonts.poppins(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                    const Divider(),
                    Expanded(
                      child: ListView.builder(
                        itemCount: cities.length,
                        itemBuilder: (context, index) {
                          final city = cities[index];
                          return RadioListTile<String>(
                            value: city,
                            groupValue: tempCity,
                            title: Text(city,
                                style: GoogleFonts.poppins(fontSize: 16)),
                            onChanged: (value) =>
                                setDialogState(() => tempCity = value!),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() => selectedCity = tempCity);
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(horizontal: 90),
                          backgroundColor: Colors.deepOrange,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text("Apply",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                                fontSize: 16, fontWeight: FontWeight.w500)),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class FortCardFromModel extends StatefulWidget {
  final FortModel fort;
  final VoidCallback? onBookmarkChanged;

  const FortCardFromModel({super.key, required this.fort, this.onBookmarkChanged});

  @override
  State<FortCardFromModel> createState() => _FortCardFromModelState();
}

class _FortCardFromModelState extends State<FortCardFromModel>
    with TickerProviderStateMixin {
  int currentIndex = 0;
  late PageController pageController;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    pageController = PageController();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1)
        .animate(CurvedAnimation(parent: _animationController, curve: Curves.easeInOut));
  }

  bool get isSaved => wishlist.any((f) => f.id == widget.fort.id);

  void toggleBookmark() {
    setState(() {
      if (isSaved) {
        wishlist.removeWhere((f) => f.id == widget.fort.id);
      } else {
        wishlist.add(widget.fort);
      }
    });
    widget.onBookmarkChanged?.call();
  }

  @override
  void dispose() {
    pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imageList = widget.fort.images.isNotEmpty
        ? widget.fort.images
        : ["https://via.placeholder.com/200"];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => FortDetailsScreen(fort: widget.fort),
                  ),
                );
              },
              child: Container(
                height: 200,
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 10,
                      spreadRadius: 2,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      PageView.builder(
                        controller: pageController,
                        itemCount: imageList.length,
                        onPageChanged: (i) => setState(() => currentIndex = i),
                        itemBuilder: (_, i) => Image.network(
                          imageList[i],
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),
                      Positioned(
                        bottom: 10,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: SmoothPageIndicator(
                            controller: pageController,
                            count: imageList.length,
                            effect: const ExpandingDotsEffect(
                              dotHeight: 8,
                              dotWidth: 8,
                              activeDotColor: Colors.white,
                              dotColor: Colors.white54,
                              expansionFactor: 3,
                              spacing: 6,
                            ),
                          ),
                        ),
                      ),
                      if (widget.fort.entry.isNotEmpty)
                        Positioned(
                          top: 10,
                          left: 10,
                          child: ScaleTransition(
                            scale: _scaleAnimation,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: widget.fort.entry.toLowerCase().contains('free')
                                    ? Colors.green
                                    : const Color.fromARGB(255, 250, 129, 84),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                widget.fort.entry,
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: GestureDetector(
                          onTap: toggleBookmark,
                          child: Container(
                            height: 30,
                            width: 30,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color.fromARGB(255, 239, 235, 235)),
                            child: Icon(
                              isSaved ? Icons.bookmark : Icons.bookmark_border,
                              color: isSaved ? Colors.red : Colors.black,
                              size: 20,
                            ),
                          ),
                        ),
                      ),

                      // ✅ MAP NAVIGATION
                      Positioned(
                        bottom: 10,
                        right: 10,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => NavigatetoMapscreen(
                                  fortName: widget.fort.name,
                                  latitude: widget.fort.latitude,
                                  longitude: widget.fort.longitude,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white, width: 2),
                              color: Colors.white.withOpacity(0.9),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.asset(
                                'assets/map.jpg',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ),

                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        Text(widget.fort.name,
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18)),
        Row(
          children: [
            Icon(Icons.location_on),
            Text(widget.fort.city,
                style: GoogleFonts.poppins( fontSize: 13)),
          SizedBox(width: 20,),
           difficultyChip(widget.fort.difficulty),
          ],
        ),
       
        const SizedBox(height: 5),
        const Divider(),
      ],
    );
  }

  Widget difficultyChip(String difficulty) {
    Color color;
    switch (difficulty) {
      case "Easy":
        color = Colors.green;
        break;
      case "Moderate":
        color = Colors.blue;
        break;
      case "Hard":
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
      child: Text(difficulty,
          style: const TextStyle(color: Colors.white, fontSize: 12)),
    );
  }
}
