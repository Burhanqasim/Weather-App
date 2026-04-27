import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wtf_weather_api_riverpod/WeatherAppHomeScreen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late Timer _timer;
  @override
  void initState() {
    _timer = Timer(Duration(seconds: 3),(){
    // check if the widget is still mounted before navigation
    if(mounted){
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => WeatherAppHomeScreen(),),);
    }
    });
    // TODO: implement initState
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      body: SafeArea(
          child: Padding(padding: EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              Center(
                child: Text("Discover The weather in your city",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.5,
                  height: 1.2,
                  color: Theme.of(context).colorScheme.secondary
                ),
                ),
              ),
              Spacer(),
              Image.asset("assets/images/cloudy.png", height: 350,),
              Spacer(),
              Center(
                child: Text("Get to know your weather maps and \nradar recipation forcast",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w400,
                      // letterSpacing: -0.5,
                      // height: 1.2,
                      color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ),
              Padding(padding: EdgeInsets.only(top: 30),
              child: ElevatedButton(
                onPressed: (){
                  // Cancel the timer when the button is pressed to prevent the timer navigation
                  _timer.cancel();
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => WeatherAppHomeScreen(),),);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange, // buttonColor
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                    child: Text("Get Started",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    ),
                  ),
              ),
              ),
            ],
          ),),
      ),
    );
  }
}
