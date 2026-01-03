import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

class Livealert extends StatefulWidget {
  const Livealert({super.key});

  @override
  State<Livealert> createState() => _LivealertState();
}

class _LivealertState extends State<Livealert> {
  @override
  Widget build(BuildContext context) {
    return Container(
        height: 70.0.h,
        width: 26.0.w,
      decoration:BoxDecoration(

        color:Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            spreadRadius: 0.1,
            blurRadius: 5,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            Row(
              
              children: [


                Container(
                 
                  padding: EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Color(0xffFF6B35),
                    borderRadius: BorderRadius.circular(10)
                  ),
                  child: Icon(Icons.notifications_active)
                  ),

                  const SizedBox(width: 15,),

                  Text("Live Alerts",style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600
                  ),)
              ],
            ),
            const SizedBox(height: 40,),

              // Traffic Alert
            Container(
              width:25.0.w ,
              decoration: BoxDecoration(
                color: Color(0xffFF6B35).withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Color(0xffFF6B35))
              ),
              child: Row(
                children: [
            

                  Container(
                    margin: EdgeInsets.only(left: 15,top: 10,bottom: 10),
                    padding: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Color(0xffFF6B35),
                      borderRadius: BorderRadius.circular(10)
                    ),
                    child: Icon(Icons.traffic)
                    ),

                    const SizedBox(width: 10,),

                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      
                          Text("Traffic Alert",style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 16
                          ),),

                          Text("Sinhggad  Road",style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.blueGrey
                          ),)
                        ],
                      ),
                    ),

                    
                    Spacer(),

                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      
                          Container(
                           
                            padding: EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              
                              color: Color(0xffFF6B35),
                              borderRadius: BorderRadius.circular(5)
                            ),
                            child: Text("High",style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600
                            ),),
                          ),
                      
                          Text("2 min ago",style: GoogleFonts.poppins(
                            color: Colors.blueGrey,
                            fontSize: 10
                          ),)
                        ],
                      ),
                    )
                ],
              ),
            ),
            const SizedBox(height: 20,),

            //Disaster Alert

             Container(
              width:25.0.w ,
              decoration: BoxDecoration(
                color: Color(0xffFF6B35).withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Color(0xffFF6B35))
              ),
              child: Row(
                children: [
              

                  Container(
                    margin: EdgeInsets.only(left: 15,top: 10,bottom: 10),
                    padding: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10)
                    ),
                    child: Icon(Icons.warning_amber)
                    ),

                    const SizedBox(width: 10,),

                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      
                          Text("Disaster Alert",style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 16
                          ),),

                          Text("Landsliding",style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.blueGrey
                          ),)
                        ],
                      ),
                    ),

                    
                    Spacer(),

                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      
                          Container(
                           
                            padding: EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(5)
                            ),
                            child: Text("Critical",style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600
                            ),),
                          ),
                      
                          Text("1 min ago",style: GoogleFonts.poppins(
                            color: Colors.blueGrey,
                            fontSize: 10
                          ),)
                        ],
                      ),
                    )
                ],
              ),
            ),

            const SizedBox(height: 20,),

            //incident reporting

             Container(
              width:25.0.w ,
              decoration: BoxDecoration(
                color: Color(0xffFF6B35).withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Color(0xffFF6B35))
              ),
              child: Row(
                children: [
              

                  Container(
                    margin: EdgeInsets.only(left: 15,top: 10,bottom: 10),
                    padding: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Color(0xffFF6B35).withOpacity(0.4),
                      borderRadius: BorderRadius.circular(10)
                    ),
                    child: Icon(Icons.warning_amber_outlined)
                    ),

                    const SizedBox(width: 10,),

                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      
                          Text("Incident Reporting",style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 16
                          ),),

                          Text("Havey Rain",style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.blueGrey
                          ),)
                        ],
                      ),
                    ),

                    
                    Spacer(),

                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      
                          Container(
                           
                            padding: EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              
                              color: Color(0xffFF6B35).withOpacity(0.4),
                              borderRadius: BorderRadius.circular(5)
                            ),
                            child: Text("critical",style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600
                            ),),
                          ),
                      
                          Text("5 min ago",style: GoogleFonts.poppins(
                            color: Colors.blueGrey,
                            fontSize: 10
                          ),)
                        ],
                      ),
                    )
                ],
              ),
            ),

            const SizedBox(height: 20,),

            //incident reporting

             Container(
              width:25.0.w ,
              decoration: BoxDecoration(
                color: Color(0xffFF6B35).withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Color(0xffFF6B35))
              ),
              child: Row(
                children: [
              

                  Container(
                    margin: EdgeInsets.only(left: 15,top: 10,bottom: 10),
                    padding: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(10)
                    ),
                    child: Icon(Icons.cloudy_snowing)
                    ),

                    const SizedBox(width: 10,),

                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      
                          Text("Weather Alert",style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 16
                          ),),

                          Text("Havey Rain",style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.blueGrey
                          ),)
                        ],
                      ),
                    ),

                    
                    Spacer(),

                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      
                          Container(
                           
                            padding: EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              
                              color: Colors.orange.withOpacity(0.4),
                              borderRadius: BorderRadius.circular(5)
                            ),
                            child: Text("Moderate",style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600
                            ),),
                          ),
                      
                          Text("10 min ago",style: GoogleFonts.poppins(
                            color: Colors.blueGrey,
                            fontSize: 10
                          ),)
                        ],
                      ),
                    )
                ],
              ),
            ),


          


            
            
          ],
        ),
      ),
    );
  }
}