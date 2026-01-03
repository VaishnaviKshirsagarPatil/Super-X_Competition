// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mahafort/screens/home/main_feature.dart';
// import 'package:mahafort/screens/home/popularfort.dart';
// import 'package:mahafort/screens/home/recommendation.dart';
// import 'package:mahafort/screens/home/services_card.dart';
// import 'package:mahafort/screens/home/slogans.dart';
// import 'package:mahafort/screens/other_services/notifications.dart';

// class Homescreen extends StatefulWidget {
//   const Homescreen({super.key});

//   @override
//   State<Homescreen> createState() => _HomescreenState();
// }

// class _HomescreenState extends State<Homescreen> {
//    final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   String username = "";
//   @override
//   void initState() {
//     super.initState();
//     fetchUserData();
//   }

//   /// ✅ Fetch the user document from Firestore
//   Future<void> fetchUserData() async {
//     final user = _auth.currentUser;
//     if (user != null) {
//       final doc =
//           await _firestore.collection('users').doc(user.uid).get();

//       if (doc.exists) {
//         final data = doc.data()!;
//         setState(() {
//           username = data['username'] ?? "User";
         
//         });
//       } else {
//         setState(() {
//           username = "User";
        
//         });
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return   Scaffold(
//       backgroundColor:Color.fromARGB(255, 248, 240, 236),
//       appBar: AppBar(
//         backgroundColor:Color.fromARGB(255, 248, 116, 67),
//         //Select For Name
//         title: Column(         
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//              Text("welcome",style: GoogleFonts.poppins(
//                       fontSize: 15,
//                       color: Colors.black                   
//                     )),
//             Text(username,style: GoogleFonts.poppins(
//                       fontSize: 18,
//                       fontWeight: FontWeight.w500,
//                       color: Colors.black
//                     )),
                   
//           ],
//         ),
//         actions: [
//          Padding(
//            padding: const EdgeInsets.all(8.0),
//            child: Container(
//             padding:const EdgeInsets.all(5),
//             decoration:const BoxDecoration(
//               color: Color.fromARGB(255, 248, 220, 211),
//               shape:BoxShape.circle
//             ),
//              child:GestureDetector(
//               onTap: () {
//                 Navigator.of(context).push(MaterialPageRoute(builder: (context){
//                   return UserNotificationsScreen();
//                 }));
//               },
//                child: const Icon(Icons.notifications_on_outlined,
//                size: 25,
//                color:Colors.black,
//                ),
//              ),
//            ),
//          )       
//         ],
//         shape: const RoundedRectangleBorder(
//     borderRadius: BorderRadius.vertical(
//       bottom: Radius.circular(25),
//     ),
//       ),
//       ),
//       //color :Color.fromARGB(255, 248, 240, 236),
//       //body
//       body:    
//        Padding(
//         padding: const EdgeInsets.only(left: 15,right: 15,),
//         child: SingleChildScrollView(
//           child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//             children: [    
//               SizedBox(height: 10,),
//               RotatingSlogans(),
//               SizedBox(height: 10,),
//                       const Popularfort(),  
    
//           //Today's Reccomandation Container
//           SizedBox(height: 15,),
//           TodayRecommendationCard(),
          
//           SizedBox(height: 10,),
//          Text("Services",style:GoogleFonts.poppins(
//                fontSize: 18,
//                fontWeight: FontWeight.w600          
//             )),
//              SizedBox(height: 10,),
//               RoundedImageWithTextRow(),
//          const   SizedBox(height: 10,),
//          //Main Features
             
//             Text("Main Features",style:GoogleFonts.poppins(
//                fontSize: 18,
//                fontWeight: FontWeight.w600          
//             )),
//             const SizedBox(height: 10,),
         
//           FeatureGrid(),
                       
//             ],
//           ),
//         ),
//              ), 
//     );
//   }
// }
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mahafort/screens/home/fort_recommendation_services.dart';

import 'package:mahafort/screens/home/main_feature.dart';
import 'package:mahafort/screens/home/popularfort.dart';
import 'package:mahafort/screens/home/recommendation.dart';
import 'package:mahafort/screens/home/services_card.dart';
import 'package:mahafort/screens/home/slogans.dart';
import 'package:mahafort/screens/other_services/notifications.dart';
import 'package:mahafort/screens/other_services/weather_services.dart';


class Homescreen extends StatefulWidget {
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String username = "";
  FortRecommendation? todayRecommendation;
  bool isLoadingWeather = true;

  @override
  void initState() {
    super.initState();
    fetchUserData();
    fetchWeatherAndRecommendation();
  }

  ///  Fetch the user document from Firestore
  Future<void> fetchUserData() async {
    final user = _auth.currentUser;
    if (user != null) {
      final doc = await _firestore.collection('users').doc(user.uid).get();

      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          username = data['username'] ?? "User";
        });
      } else {
        setState(() {
          username = "User";
        });
      }
    }
  }

  ///  Fetch weather and get fort recommendation
  Future<void> fetchWeatherAndRecommendation() async {
    try {
      setState(() {
        isLoadingWeather = true;
      });

      // Fetch weather data
      final weatherData = await WeatherService.getCurrentWeather();
      
      // Extract weather details
      final weatherCondition = WeatherService.getWeatherCondition(weatherData);
      final temperature = WeatherService.getTemperature(weatherData);
      final humidity = WeatherService.getHumidity(weatherData);

      // Get fort recommendation based on weather
      final recommendation = FortRecommender.getRecommendation(
        weatherCondition: weatherCondition,
        temperature: temperature,
        humidity: humidity,
      );

      setState(() {
        todayRecommendation = recommendation;
        isLoadingWeather = false;
      });
    } catch (e) {
      print('Error fetching weather: $e');
      setState(() {
        isLoadingWeather = false;
        // Provide default recommendation on error
        todayRecommendation = FortRecommendation(
          name: 'Rajgad Fort',
          reason: 'Great weather for fort exploration 🏰',
          bestTime: '6:00 AM',
          imageUrl: 'assets/forts/rajgad.jpg',
          location: 'Pune',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 248, 240, 236),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Color.fromARGB(255, 248, 116, 67),
        //Select For Name
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("welcome",
                style: GoogleFonts.poppins(
                    fontSize: 15, color: Colors.black)),
            Text(username,
                style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.black)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                  color: Color.fromARGB(255, 248, 220, 211),
                  shape: BoxShape.circle),
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context)
                      .push(MaterialPageRoute(builder: (context) {
                    return UserNotificationsScreen();
                  }));
                },
                child: const Icon(
                  Icons.notifications_on_outlined,
                  size: 25,
                  color: Colors.black,
                ),
              ),
            ),
          )
        ],
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(25),
          ),
        ),
      ),
      //color :Color.fromARGB(255, 248, 240, 236),
      //body
      body: Padding(
        padding: const EdgeInsets.only(
          left: 15,
          right: 15,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 10,
              ),
              RotatingSlogans(),
              SizedBox(
                height: 10,
              ),
              const Popularfort(),
              
              //Today's Recommendation Container - Updated with Weather
              SizedBox(height: 15),
              isLoadingWeather
                  ? _buildLoadingSkeleton()
                  : TodayRecommendationCard(
                      recommendation: todayRecommendation,
                    ),
              
              SizedBox(
                height: 10,
              ),
              Text("Services",
                  style: GoogleFonts.poppins(
                      fontSize: 18, fontWeight: FontWeight.w600)),
              SizedBox(
                height: 10,
              ),
              RoundedImageWithTextRow(),
              const SizedBox(
                height: 10,
              ),
              //Main Features

              Text("Main Features",
                  style: GoogleFonts.poppins(
                      fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(
                height: 10,
              ),
              FeatureGrid(),
            ],
          ),
        ),
      ),
    );
  }

  /// Loading skeleton while fetching weather
  Widget _buildLoadingSkeleton() {
    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 10),
      child: Container(
        height: 160,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xffFFF5EE), Color(0xffFAE0D0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xffFF6B35), width: 1),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: Color(0xffFF6B35),
                strokeWidth: 2,
              ),
              SizedBox(height: 10),
              Text(
                "Finding best fort for you...",
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}