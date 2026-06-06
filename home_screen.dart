import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'login_screen.dart';
import 'profile_screen.dart';
import 'activities_screen.dart';
import 'log_service_screen.dart';
import 'notifications_screen.dart';
import 'activity_map_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? userName;
  String? userProgram;
  String? userLocation;

  int totalActivities = 0;
  int completedServices = 0;
  int notificationCount = 0;
  int totalHours = 0;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
    _fetchDashboardStats();
  }

  // FETCH USER DATA
  Future<void> _fetchUserData() async {
    final user = _auth.currentUser;

    if (user != null) {
      final doc =
      await _firestore.collection('users').doc(user.uid).get();

      if (doc.exists) {
        final data = doc.data();

        if (mounted) {
          setState(() {
            userName = data?['fullName'] ?? "Volunteer";
            userProgram = data?['nstpProgram'] ?? "NSTP";

            String barangay = data?['barangay'] ?? '';
            String municipality = data?['municipality'] ?? '';

            if (barangay.isNotEmpty &&
                municipality.isNotEmpty) {
              userLocation =
              "$barangay, $municipality";
            } else {
              userLocation = municipality;
            }
          });
        }
      }
    }
  }

  // FETCH DASHBOARD STATS
  Future<void> _fetchDashboardStats() async {
    final user = _auth.currentUser;

    if (user != null) {
      final activitiesSnapshot =
      await _firestore.collection('activities').get();

      final logsSnapshot = await _firestore
          .collection('volunteer_logs')
          .where('userId', isEqualTo: user.uid)
          .get();

      final notifSnapshot =
      await _firestore.collection('notifications').get();

      int hours = 0;

      for (var doc in logsSnapshot.docs) {
        hours +=
        (doc.data()['hoursRendered'] ?? 0) as int;
      }

      if (mounted) {
        setState(() {
          totalActivities =
              activitiesSnapshot.docs.length;

          completedServices =
              logsSnapshot.docs.length;

          notificationCount =
              notifSnapshot.docs.length;

          totalHours = hours;
        });
      }
    }
  }

  // NAVIGATION
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      DashboardView(
        userName: userName,
        userProgram: userProgram,
        userLocation: userLocation,
        totalActivities: totalActivities,
        completedServices: completedServices,
        notificationCount: notificationCount,
        totalHours: totalHours,
      ),
      const ActivityMapScreen(),
      ActivitiesScreen(),
      NotificationsScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: pages[_selectedIndex],

      // BOTTOM NAVIGATION
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF1565C0),
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: "Map",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.volunteer_activism),
            label: "Activities",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: "Alerts",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}

class DashboardView extends StatelessWidget {
  final String? userName;
  final String? userProgram;
  final String? userLocation;

  final int totalActivities;
  final int completedServices;
  final int notificationCount;
  final int totalHours;

  const DashboardView({
    super.key,
    required this.userName,
    required this.userProgram,
    required this.userLocation,
    required this.totalActivities,
    required this.completedServices,
    required this.notificationCount,
    required this.totalHours,
  });

  @override
  Widget build(BuildContext context) {
    final auth = FirebaseAuth.instance;

    return SafeArea(
      child: Column(
        children: [
          // HEADER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF1565C0),
                  Color(0xFF2E7D32),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Column(
              children: [
                // TOP ROW
                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Welcome Back 👋",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            userName ?? "Volunteer",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Row(
                            children: [
                              Container(
                                padding:
                                const EdgeInsets
                                    .symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                decoration:
                                BoxDecoration(
                                  color:
                                  Colors.white24,
                                  borderRadius:
                                  BorderRadius
                                      .circular(
                                      12),
                                ),
                                child: Text(
                                  userProgram ??
                                      "NSTP",
                                  style:
                                  const TextStyle(
                                    color:
                                    Colors.white,
                                    fontWeight:
                                    FontWeight
                                        .bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                color:
                                Colors.white70,
                                size: 16,
                              ),

                              const SizedBox(
                                  width: 5),

                              Expanded(
                                child: Text(
                                  userLocation ??
                                      "Agusan del Sur",
                                  style:
                                  const TextStyle(
                                    color: Colors
                                        .white70,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // LOGOUT
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius:
                        BorderRadius.circular(
                            12),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.logout,
                          color: Colors.white,
                        ),
                        onPressed: () async {
                          await auth.signOut();

                          if (!context.mounted)
                            return;

                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                              const LoginScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // STATS ROW
                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    _buildMiniStat(
                      Icons.access_time,
                      "$totalHours hrs",
                      "Rendered",
                    ),
                    _buildMiniStat(
                      Icons.check_circle,
                      "$completedServices",
                      "Services",
                    ),
                    _buildMiniStat(
                      Icons.event,
                      "$totalActivities",
                      "Activities",
                    ),
                  ],
                ),
              ],
            ),
          ),

          // BODY
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  // QUICK ACCESS
                  const Text(
                    "Quick Access",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics:
                    const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 1.1,
                    children: [
                      _buildDashboardItem(
                        context,
                        "Log Service",
                        Icons.history_edu,
                        Colors.green,
                        LogServiceScreen(),
                      ),

                      _buildDashboardItem(
                        context,
                        "View Map",
                        Icons.map,
                        Colors.purple,
                        const ActivityMapScreen(),
                      ),

                      _buildDashboardItem(
                        context,
                        "Activities",
                        Icons.volunteer_activism,
                        Colors.blue,
                        ActivitiesScreen(),
                      ),

                      _buildDashboardItem(
                        context,
                        "Notifications",
                        Icons.notifications,
                        Colors.red,
                        NotificationsScreen(),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // UPCOMING ACTIVITIES
                  const Text(
                    "Upcoming Activities",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  _buildActivityCard(
                    title:
                    "Tree Planting Program",
                    location:
                    "Trento, Agusan del Sur",
                    date: "May 25, 2026",
                    icon: Icons.forest,
                    color: Colors.green,
                  ),

                  const SizedBox(height: 15),

                  _buildActivityCard(
                    title:
                    "Disaster Response Training",
                    location:
                    "Poblacion Gymnasium",
                    date: "May 30, 2026",
                    icon: Icons.warning,
                    color: Colors.orange,
                  ),

                  const SizedBox(height: 15),

                  _buildActivityCard(
                    title:
                    "Community Clean-Up Drive",
                    location:
                    "Barangay San Isidro",
                    date: "June 02, 2026",
                    icon:
                    Icons.cleaning_services,
                    color: Colors.blue,
                  ),

                  const SizedBox(height: 30),

                  // MOTIVATION CARD
                  Container(
                    padding:
                    const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient:
                      LinearGradient(
                        colors: [
                          const Color(
                              0xFF1565C0)
                              .withOpacity(0.1),
                          const Color(
                              0xFF2E7D32)
                              .withOpacity(0.1),
                        ],
                      ),
                      borderRadius:
                      BorderRadius.circular(
                          20),
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 28,
                          backgroundColor:
                          Color(0xFF1565C0),
                          child: Icon(
                            Icons
                                .volunteer_activism,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),

                        const SizedBox(
                            width: 15),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                            children: [
                              const Text(
                                "Be the Change",
                                style: TextStyle(
                                  fontWeight:
                                  FontWeight
                                      .bold,
                                  fontSize: 17,
                                ),
                              ),

                              const SizedBox(
                                  height: 5),

                              Text(
                                "Continue serving your community and participate in meaningful volunteer programs.",
                                style: TextStyle(
                                  color: Colors
                                      .grey
                                      .shade700,
                                  fontSize: 13,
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
          ),
        ],
      ),
    );
  }

  // MINI HEADER STATS
  Widget _buildMiniStat(
      IconData icon,
      String value,
      String label,
      ) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.white,
        ),

        const SizedBox(height: 5),

        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),

        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // DASHBOARD ITEM
  Widget _buildDashboardItem(
      BuildContext context,
      String title,
      IconData icon,
      Color color,
      Widget screen,
      ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => screen,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
          BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor:
              color.withOpacity(0.1),
              child: Icon(
                icon,
                size: 30,
                color: color,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ACTIVITY CARD
  Widget _buildActivityCard({
    required String title,
    required String location,
    required String date,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor:
            color.withOpacity(0.15),
            child: Icon(
              icon,
              color: color,
              size: 28,
            ),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight:
                    FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 15,
                      color: Colors.grey,
                    ),

                    const SizedBox(width: 5),

                    Expanded(
                      child: Text(
                        location,
                        style: TextStyle(
                          color:
                          Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month,
                      size: 15,
                      color: Colors.grey,
                    ),

                    const SizedBox(width: 5),

                    Text(
                      date,
                      style: TextStyle(
                        color:
                        Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}