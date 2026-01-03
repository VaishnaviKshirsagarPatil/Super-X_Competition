// DisasterAlert.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Alert Model
class DisasterAlert {
  final String id;
  final String title;
  final String description;
  final String severity;
  final String category;
  final DateTime timestamp;
  final String location;
  final bool isActive;
  final IconData icon;
  final Color color;
  final List<String> safetyInstructions;

  DisasterAlert({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.category,
    required this.timestamp,
    required this.location,
    required this.isActive,
    required this.icon,
    required this.color,
    required this.safetyInstructions,
  });
}

// Emergency Contact Model
class EmergencyContact {
  final String name;
  final String number;
  final IconData icon;
  final Color color;

  EmergencyContact({
    required this.name,
    required this.number,
    required this.icon,
    required this.color,
  });
}

// Main Disaster Alert Screen
class DisasterAlertScreen extends StatefulWidget {
  const DisasterAlertScreen({super.key});

  @override
  State<DisasterAlertScreen> createState() => _DisasterAlertScreenState();
}

class _DisasterAlertScreenState extends State<DisasterAlertScreen> 
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool notificationsEnabled = true;
  String selectedSeverity = 'All';
  
  // Theme color
  final Color primaryColor = const Color(0xffFF6B35);
  
  final List<DisasterAlert> alerts = [
    DisasterAlert(
      id: '1',
      title: 'Fire Alert - West Wing',
      description: 'Small fire detected in the west wing storage area. Fire brigade notified.',
      severity: 'Critical',
      category: 'Fire',
      timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
      location: 'West Wing, 2nd Floor',
      isActive: true,
      icon: Icons.local_fire_department,
      color: Colors.deepOrange,
      safetyInstructions: [
        'Evacuate the building immediately',
        'Use emergency exits only',
        'Do not use elevators',
        'Gather at assembly point',
        'Do not re-enter until cleared',
      ],
    ),
    DisasterAlert(
      id: '2',
      title: 'Heavy Rainfall Warning',
      description: 'Heavy rainfall expected in the next 2 hours. Risk of flooding in low-lying areas.',
      severity: 'High',
      category: 'Weather',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      location: 'Entire Fort Area',
      isActive: true,
      icon: Icons.thunderstorm,
      color: Colors.deepOrange,
      safetyInstructions: [
        'Move to higher ground if needed',
        'Keep emergency supplies ready',
        'Avoid waterlogged areas',
        'Stay informed via alerts',
      ],
    ),
    DisasterAlert(
      id: '3',
      title: 'Structural Damage - North Tower',
      description: 'Minor cracks observed in north tower. Area cordoned off for inspection.',
      severity: 'Medium',
      category: 'Structural',
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      location: 'North Tower',
      isActive: true,
      icon: Icons.warning_amber,
      color: Colors.deepOrange,
      safetyInstructions: [
        'Avoid the affected area',
        'Follow designated routes',
        'Report any unusual sounds',
      ],
    ),
    DisasterAlert(
      id: '4',
      title: 'Medical Emergency Resolved',
      description: 'Medical emergency at food court successfully handled. Patient stable.',
      severity: 'Low',
      category: 'Medical',
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      location: 'Central Food Court',
      isActive: false,
      icon: Icons.medical_services,
      color: Colors.deepOrange,
      safetyInstructions: [
        'Emergency services were prompt',
        'First aid station available',
      ],
    ),
  ];

  final List<EmergencyContact> emergencyContacts = [
    EmergencyContact(
      name: 'Emergency (Fire)',
      number: '101',
      icon: Icons.local_fire_department,
      color: Colors.deepOrange,
    ),
    EmergencyContact(
      name: 'Police',
      number: '100',
      icon: Icons.local_police,
      color: Colors.deepOrange,
    ),
    EmergencyContact(
      name: 'Ambulance',
      number: '102',
      icon: Icons.local_hospital,
      color: Colors.deepOrange,
    ),
    EmergencyContact(
      name: 'Fort Security',
      number: '+91-9876543210',
      icon: Icons.security,
      color: Colors.deepOrange
    ),
    EmergencyContact(
      name: 'Disaster Control',
      number: '+91-9876543211',
      icon: Icons.warning,
      color: Colors.deepOrange,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<DisasterAlert> getFilteredAlerts() {
    if (selectedSeverity == 'All') {
      return alerts;
    }
    return alerts.where((a) => a.severity == selectedSeverity).toList();
  }

  Color getSeverityColor(String severity) {
    switch (severity) {
      case 'Critical':
        return Colors.deepOrange;
      case 'High':
        return Colors.deepOrange;
      case 'Medium':
        return Colors.deepOrange;
      case 'Low':
        return Colors.deepOrange;
      default:
        return Colors.deepOrange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeAlerts = alerts.where((a) => a.isActive).length;
    final criticalAlerts = alerts.where((a) => a.severity == 'Critical' && a.isActive).length;

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            backgroundColor: primaryColor,
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              title: Padding(
                padding: const EdgeInsets.only(bottom: 50),
                child: Text(
                  'Disaster Alerts',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  color: primaryColor,
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: 80,
                      right: -20,
                      child: Icon(
                        Icons.warning_amber_rounded,
                        size: 150,
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  notificationsEnabled ? Icons.notifications_active : Icons.notifications_off,
                  color: Colors.white,
                ),
                onPressed: () {
                  setState(() {
                    notificationsEnabled = !notificationsEnabled;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        notificationsEnabled 
                          ? 'Notifications enabled' 
                          : 'Notifications disabled',
                        style: GoogleFonts.poppins(),
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () => _showSettingsBottomSheet(context),
                color: Colors.white,
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white.withOpacity(0.6),
              labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              unselectedLabelStyle: GoogleFonts.poppins(),
              tabs: const [
                Tab(text: 'Active Alerts', icon: Icon(Icons.crisis_alert)),
                Tab(text: 'Emergency', icon: Icon(Icons.phone_in_talk)),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildAlertsTab(activeAlerts, criticalAlerts),
            _buildEmergencyTab(),
          ],
        ),
      ),
      floatingActionButton: criticalAlerts > 0
          ? FloatingActionButton.extended(
              onPressed: () => _showEmergencyDialog(context),
              icon: const Icon(Icons.warning, color: Colors.white),
              label: Text(
                'Emergency SOS',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              backgroundColor: Colors.red,
            )
          : null,
    );
  }

  Widget _buildAlertsTab(int activeAlerts, int criticalAlerts) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: criticalAlerts > 0 
                    ? [Colors.deepOrange, Colors.deepOrange]
                    : [primaryColor, primaryColor.withOpacity(0.8)],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: (criticalAlerts > 0 ? Colors.deepOrange : primaryColor).withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatusItem(
                        Icons.crisis_alert,
                        'Active Alerts',
                        activeAlerts.toString(),
                      ),
                      Container(
                        height: 50,
                        width: 1,
                        color: Colors.white30,
                      ),
                      _buildStatusItem(
                        Icons.warning,
                        'Critical',
                        criticalAlerts.toString(),
                      ),
                    ],
                  ),
                  if (criticalAlerts > 0) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.info_outline, color: Colors.white, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Immediate action required!',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSeverityChip('All', alerts.length),
                  const SizedBox(width: 8),
                  _buildSeverityChip('Critical', 
                    alerts.where((a) => a.severity == 'Critical').length),
                  const SizedBox(width: 8),
                  _buildSeverityChip('High',
                    alerts.where((a) => a.severity == 'High').length),
                  const SizedBox(width: 8),
                  _buildSeverityChip('Medium',
                    alerts.where((a) => a.severity == 'Medium').length),
                  const SizedBox(width: 8),
                  _buildSeverityChip('Low',
                    alerts.where((a) => a.severity == 'Low').length),
                ],
              ),
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 16)),

        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final filteredAlerts = getFilteredAlerts();
                if (index >= filteredAlerts.length) return null;
                return _buildAlertCard(filteredAlerts[index], index);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmergencyTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryColor, primaryColor.withOpacity(0.8)],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              const Icon(Icons.phone_in_talk, color: Colors.white, size: 48),
              const SizedBox(height: 12),
              Text(
                'Emergency Contacts',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap to call in case of emergency',
                style: GoogleFonts.poppins(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        ...emergencyContacts.map((contact) => _buildEmergencyContactCard(contact)),

        const SizedBox(height: 24),

        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: primaryColor.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.tips_and_updates, color: primaryColor),
                  const SizedBox(width: 8),
                  Text(
                    'Safety Tips',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildSafetyTip('Stay calm and follow instructions'),
              _buildSafetyTip('Know your evacuation routes'),
              _buildSafetyTip('Keep emergency numbers handy'),
              _buildSafetyTip('Report suspicious activities'),
              _buildSafetyTip('Have a family meeting point'),
            ],
          ),
        ),

        const SizedBox(height: 24),

        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.orange.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.orange.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.inventory_2, color: Colors.orange.shade700),
                  const SizedBox(width: 8),
                  Text(
                    'Emergency Kit Essentials',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildChecklistItem('Water (3 days supply)', true),
              _buildChecklistItem('Non-perishable food', true),
              _buildChecklistItem('First aid kit', true),
              _buildChecklistItem('Flashlight & batteries', false),
              _buildChecklistItem('Emergency blankets', false),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            color: Colors.white70,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildSeverityChip(String severity, int count) {
    bool isSelected = selectedSeverity == severity;
    Color chipColor = severity == 'All' 
      ? primaryColor
      : getSeverityColor(severity);

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedSeverity = severity;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? chipColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: chipColor,
            width: 2,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: chipColor.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ] : [],
        ),
        child: Row(
          children: [
            Text(
              severity,
              style: GoogleFonts.poppins(
                color: isSelected ? Colors.white : chipColor,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected 
                  ? Colors.white.withOpacity(0.3) 
                  : chipColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count.toString(),
                style: GoogleFonts.poppins(
                  color: isSelected ? Colors.white : chipColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertCard(DisasterAlert alert, int index) {
    return TweenAnimationBuilder(
      duration: Duration(milliseconds: 300 + (index * 100)),
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, double value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        elevation: alert.severity == 'Critical' ? 8 : 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: alert.isActive 
              ? alert.color.withOpacity(0.5)
              : Colors.grey.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: InkWell(
          onTap: () => _showAlertDetails(context, alert),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: alert.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(alert.icon, color: alert.color, size: 28),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: alert.color,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  alert.severity.toUpperCase(),
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (alert.isActive)
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: Colors.deepOrange,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.deepOrange.withOpacity(0.5),
                                        blurRadius: 4,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            alert.title,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  alert.description,
                  style: GoogleFonts.poppins(
                    color: Colors.grey[700],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        alert.location,
                        style: GoogleFonts.poppins(
                          color: Colors.grey[600],
                          fontSize: 13,
                        ),
                      ),
                    ),
                    Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      _formatTime(alert.timestamp),
                      style: GoogleFonts.poppins(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                if (alert.isActive) ...[
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () => _showAlertDetails(context, alert),
                    icon: const Icon(Icons.info_outline, size: 18),
                    label: Text(
                      'View Instructions',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: alert.color,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 40),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyContactCard(EmergencyContact contact) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Calling ${contact.name}...',
                style: GoogleFonts.poppins(),
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: contact.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(contact.icon, color: contact.color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contact.name,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      contact.number,
                      style: GoogleFonts.poppins(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: contact.color,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.call, color: Colors.white, size: 24),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSafetyTip(String tip) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle, color: primaryColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tip,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[800],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistItem(String item, bool checked) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            checked ? Icons.check_box : Icons.check_box_outline_blank,
            color: checked ? primaryColor : Colors.grey,
            size: 24,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              item,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[800],
                decoration: checked ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAlertDetails(BuildContext context, DisasterAlert alert) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(24),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: alert.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(alert.icon, size: 64, color: alert.color),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      alert.title,
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Chip(
                        label: Text(
                          alert.severity,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        backgroundColor: alert.color,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      alert.description,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 16),
                    Text(
                      'Safety Instructions',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...alert.safetyInstructions.asMap().entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: alert.color,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${entry.key + 1}',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                entry.value,
                                style: GoogleFonts.poppins(fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Calling emergency services...',
                                    style: GoogleFonts.poppins(),
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.phone),
                            label: Text(
                              'Call Emergency',
                              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Getting directions to safe zone...',
                                    style: GoogleFonts.poppins(),
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.directions),
                            label: Text(
                              'Safe Zone',
                              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: alert.color,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              side: BorderSide(color: alert.color, width: 2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEmergencyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.warning, color: Colors.red, size: 32),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Emergency SOS',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This will immediately notify:',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),
            _buildEmergencyItem(Icons.local_fire_department, 'Fire Brigade (101)'),
            _buildEmergencyItem(Icons.local_police, 'Police (100)'),
            _buildEmergencyItem(Icons.local_hospital, 'Ambulance (102)'),
            _buildEmergencyItem(Icons.security, 'Fort Security'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange.shade700, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Only use in real emergencies',
                      style: GoogleFonts.poppins(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _triggerSOS(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: Text(
              'ACTIVATE SOS',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[700]),
          const SizedBox(width: 8),
          Text(
            text,
            style: GoogleFonts.poppins(fontSize: 14),
          ),
        ],
      ),
    );
  }

  void _triggerSOS(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.warning, color: Colors.deepOrange, size: 48),
              ),
              const SizedBox(height: 20),
              Text(
                'SOS Activated!',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Emergency services have been notified.\nHelp is on the way!',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 16),
              ),
              const SizedBox(height: 24),
              const CircularProgressIndicator(color: Colors.deepOrange),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: Text(
                  'Close',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSettingsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Alert Settings',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            SwitchListTile(
              title: Text(
                'Push Notifications',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                'Receive instant alerts',
                style: GoogleFonts.poppins(fontSize: 13),
              ),
              value: notificationsEnabled,
              onChanged: (value) {
                setState(() {
                  notificationsEnabled = value;
                });
                Navigator.pop(context);
              },
              activeColor: primaryColor,
            ),
            SwitchListTile(
              title: Text(
                'Sound Alerts',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                'Play sound for critical alerts',
                style: GoogleFonts.poppins(fontSize: 13),
              ),
              value: true,
              onChanged: (value) {},
              activeColor: primaryColor,
            ),
            SwitchListTile(
              title: Text(
                'Vibration',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                'Vibrate on new alerts',
                style: GoogleFonts.poppins(fontSize: 13),
              ),
              value: true,
              onChanged: (value) {},
              activeColor: primaryColor,
            ),
            const Divider(),
            ListTile(
              leading: Icon(Icons.history, color: primaryColor),
              title: Text(
                'Alert History',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Alert history feature coming soon',
                      style: GoogleFonts.poppins(),
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.download, color: primaryColor),
              title: Text(
                'Download Safety Guide',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Downloading safety guide...',
                      style: GoogleFonts.poppins(),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}