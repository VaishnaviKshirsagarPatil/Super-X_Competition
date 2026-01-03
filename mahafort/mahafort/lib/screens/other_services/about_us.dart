import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';

class AboutUsPage extends StatefulWidget {
  const AboutUsPage({super.key});

  @override
  State<AboutUsPage> createState() => _AboutUsPageState();
}

class _AboutUsPageState extends State<AboutUsPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: CustomScrollView(
        slivers: [
          // ✅ Simplified Small App Bar
          SliverAppBar(
            pinned: true,
            backgroundColor: const Color(0xFFF87443),
            elevation: 3,
            centerTitle: true,
            title: Text(
              'About Us',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w600,

              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeIn,
              child: Column(
                children: [
                  const SizedBox(height: 15),

                  // Brand Identity Card
                  FadeInUp(
                    duration: const Duration(milliseconds: 800),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _buildBrandCard(),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Mission Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FadeInLeft(
                          child: _buildSectionHeader(
                            'Our Mission',
                            Icons.location_city,
                            Colors.orange,
                          ),
                        ),
                        const SizedBox(height: 13),
                        FadeInRight(
                          child: _buildGlassCard(
                            child: _buildContentText(
                              'Mahafort is dedicated to preserving and managing Maharashtra\'s magnificent forts. Our app provides digital tools for fort management, visitor engagement, and cultural awareness.',
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // What We Do Section
                        FadeInLeft(
                          child: _buildSectionHeader(
                            'What We Do',
                            Icons.auto_awesome,
                            Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 10),

                        ZoomIn(
                          delay: const Duration(milliseconds: 200),
                          child: _buildEnhancedFeatureCard(
                            icon: Icons.location_on,
                            title: 'Fort Management',
                            description:
                                'Streamlined tools for managing fort operations, maintenance, and visitor services.',
                            color: Colors.blue,
                            gradient: const [
                              Color(0xFF2196F3),
                              Color(0xFF64B5F6)
                            ],
                          ),
                        ),
                        const SizedBox(height: 15),

                        ZoomIn(
                          delay: const Duration(milliseconds: 400),
                          child: _buildEnhancedFeatureCard(
                            icon: Icons.people,
                            title: 'Visitor Experience',
                            description:
                                'Digital guides, booking systems, and interactive visitor content.',
                            color: Colors.green,
                            gradient: const [
                              Color(0xFF4CAF50),
                              Color(0xFF81C784)
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        ZoomIn(
                          delay: const Duration(milliseconds: 600),
                          child: _buildEnhancedFeatureCard(
                            icon: Icons.history_edu,
                            title: 'Heritage Preservation',
                            description:
                                'Documenting and preserving the cultural essence of Maharashtras forts.',
                            color: Colors.deepOrange,
                            gradient: const [
                              Color(0xFFFF6F00),
                              Color(0xFFFF8F00)
                            ],
                          ),
                        ),
                        const SizedBox(height: 15),

                        ZoomIn(
                          delay: const Duration(milliseconds: 800),
                          child: _buildEnhancedFeatureCard(
                            icon: Icons.analytics,
                            title: 'Analytics & Insights',
                            description:
                                'Real-time analytics for improved decision making and resource management.',
                            color: Colors.purple,
                            gradient: const [
                              Color(0xFF9C27B0),
                              Color(0xFFBA68C8)
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Vision Section
                        FadeInUp(
                          child: _buildSectionHeader(
                            'Our Vision',
                            Icons.visibility,
                            Colors.deepPurple,
                          ),
                        ),
                        const SizedBox(height: 16),
                        FadeInUp(
                          delay: const Duration(milliseconds: 200),
                          child: _buildGlassCard(
                            child: _buildContentText(
                              'To become Indias leading platform for fort and heritage management, promoting cultural tourism and preserving our history for generations to come.',
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Why Choose Section
                        FadeInUp(
                          child: _buildSectionHeader(
                            'Why Choose Mahafort?',
                            Icons.stars,
                            Colors.amber,
                          ),
                        ),
                        const SizedBox(height: 15),
                        FadeInUp(
                          delay: const Duration(milliseconds: 200),
                          child: _buildWhyChooseCard(),
                        ),

                        const SizedBox(height: 20),

                        // Project Guide Section
                        FadeInUp(
                          child: _buildSectionHeader(
                            'Project Guide',
                            Icons.school,
                            Colors.teal,
                          ),
                        ),
                        const SizedBox(height: 20),
                        FadeInUp(
                          delay: const Duration(milliseconds: 200),
                          child: _buildEnhancedGuideCard(),
                        ),

                        const SizedBox(height: 20),

                        // Contact Section
                        FadeInUp(
                          child: _buildEnhancedContactSection(),
                        ),

                        const SizedBox(height: 20),

                        // Footer
                        FadeIn(
                          child: _buildFooter(),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF87443), Color(0xFFFFA751)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF87443).withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Mahafort',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
             
              
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Preserving Heritage, Managing History',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withOpacity(0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildContentText(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 15,
        color: Colors.grey.shade700,
       
      ),
      textAlign: TextAlign.justify,
    );
  }

  Widget _buildEnhancedFeatureCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required List<Color> gradient,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2),),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWhyChooseCard() {
    final features = [
      {'icon': Icons.phone_android, 'text': 'User-friendly interface for all users'},
      {'icon': Icons.notifications_active, 'text': 'Real-time updates and notifications'},
      {'icon': Icons.security, 'text': 'Secure and reliable data management'},
      {'icon': Icons.language, 'text': 'Supports multilingual access'},
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orange.shade50, Colors.orange.shade100],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Column(
        children: features.map((feature) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade700,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.shade300,
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    feature['icon'] as IconData,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    feature['text'] as String,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: Colors.grey.shade800,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEnhancedGuideCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFE0B2), Color(0xFFFFF3E0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.shade300,
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Colors.orange.shade400, Colors.orange.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.shade400,
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const CircleAvatar(
              radius: 75,
              backgroundImage: AssetImage("assets/about.jpg"),
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Prof. Shashi Bagal',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.orange.shade700,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Project Guide & Mentor',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.7),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.orange.shade300),
            ),
            child: Text(
              'Under the mentorship of Prof. Shashi Bagal Sir, this project aims to digitize and modernize fort management systems while preserving Maharashtras cultural heritage.',
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: Colors.black87,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedContactSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.grey.shade50, Colors.grey.shade100],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF87443), Color(0xFFFFA751)],
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child:
                    const Icon(Icons.contact_mail, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              Text(
                'Get in Touch',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildContactRow(Icons.email, 'info@mahafort.com', Colors.red),
          const SizedBox(height: 16),
          _buildContactRow(Icons.phone, '+91 1234567890', Colors.green),
          const SizedBox(height: 16),
          _buildContactRow(Icons.language, 'www.mahafort.com', Colors.blue),
        ],
      ),
    );
  }

  Widget _buildContactRow(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: Colors.grey.shade800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        const Divider(thickness: 1),
        const SizedBox(height: 8),
        Text(
          '© 2025 Mahafort | All Rights Reserved',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}
