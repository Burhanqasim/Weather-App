import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:wtf_weather_api_riverpod/View/weekly_forecast.dart';
import 'package:wtf_weather_api_riverpod/provider/theme_provider.dart';
import 'package:wtf_weather_api_riverpod/service/weatherapi_service.dart';

class WeatherAppHomeScreen extends ConsumerStatefulWidget {
  const WeatherAppHomeScreen({super.key});

  @override
  ConsumerState<WeatherAppHomeScreen> createState() => _WeatherAppHomeScreenState();
}

class _WeatherAppHomeScreenState extends ConsumerState<WeatherAppHomeScreen> {
  final _weatherService = WeatherApiService();
  String city = "Karachi";
  String country = "";
  Map<String, dynamic> currentValue = {};
  List<dynamic> hourly = [];
  List<dynamic> pastweek = [];
  List<dynamic> newt7days = [];
  bool isLoading = false;


  @override
  void initState() {
    _fetchWeather();
    // TODO: implement initState
    super.initState();
  }

  Future<void> _fetchWeather()async{
    // Future<void> → This function is asynchronous (async) and does not return a value.
    // Future means it will complete later, not immediately.
    // void means it doesn’t return anything.
    // _fetchWeather() → The name of the function.
    // _ at the beginning → Dart convention for private functions, accessible only inside this file/class.
    // async → Marks this function as asynchronous, allowing you to use await inside.
    setState(() {
      // setState() → Flutter function. Whenever you want to update UI, you wrap changes to state variables inside setState().
      // isLoading = true; → You are telling the app: “Data is loading, show a spinner or loader”.
      // setState → notify Flutter: “state is changing, rebuild UI.”
      // () → takes a callback function.
      // { isLoading = true; } → the code that changes the state.
      isLoading = true;
    });
    try {
      // final foreCast → declares a variable foreCast that cannot be reassigned.
      // await → wait asynchronously for the function _weatherService.getHourlyForeCast(city) to complete.
      // getHourlyForeCase is the function made in the Api service file to get data hourly and it takes String location in the parameter
      // _weatherService.getHourlyForeCast(city) → a service function that returns weather forecast data for the city.
      // So, foreCast now contains the API response.
      final foreCast = await _weatherService.getHourlyForeCast(city);
      // Same as above, but for past 7 days.
      // // getPastSevenDaysWeather is the function made in the Api service file to get data hourly and it takes String location in the parameter
      // past will hold historical weather data for the city.
      final past = await _weatherService.getPastSevenDaysWeather(city);
      setState(() {
        // foreCast['current'] → gets current weather info from API.
        // ?? {} → null-aware operator: if foreCast['current'] is null, assign empty map.
        currentValue = foreCast['current'] ?? {};
        // 1️⃣ What it actually is
        // foreCast → the whole API response, usually a Map.
        // foreCast['forecast'] → the forecast section of the API.
        // Example JSON snippet:
        // {
        //   "location": {...},
        //   "current": {...},
        //   "forecast": {
        //     "forecastday": [
        //       {"date": "2025-12-28", "hour": [...]},
        //       {"date": "2025-12-29", "hour": [...]}
        //     ]
        //   }
        // }
        // forecast contains all forecast data, usually for multiple days.
        // Inside it, forecastday is a list of each day’s forecast.
        // foreCast['forecast'] → main forecast map
        // ?['forecastday'] → safely access forecastday list, only if forecast is not null
        // [0] → get first day of forecast
        // ?['hour'] → get hourly data, safely
        // ?? [] → if any part is null, assign empty list
        // Result: hourly is a list of hourly weather data.
        hourly = foreCast['forecast']?['forecastday']?[0]?['hour'] ?? [];
        // for next 7 day forecast
        // Similar null-aware access, but gets the whole 7-day forecast array.
        // foreCast → the API response for the city.
        // ['forecast'] → accesses the forecast section of that response.
        // ?['forecastday'] → safely gets the list of forecast days (null-safe).
        // ?? [] → if it’s null, assign an empty list.
        // So after this line, newt7days contains a list of 7 days forecast.
        // 2️⃣ Why we don’t need a separate function for “next 7 days”
        // The weather API already returns 7 days forecast in one response!
        // When you call _weatherService.getHourlyForeCast(city):
        // {
        //   "forecast": {
        //     "forecastday": [
        //       {"date": "2025-12-28", "hour": [...]},
        //       {"date": "2025-12-29", "hour": [...]},
        //       ...
        //       {"date": "2026-01-03", "hour": [...]}
        //     ]
        //   }
        // }
        // forecastday is already a list of 7 days.
        // So you don’t need a separate function like getPastSevenDaysWeather().
        // You just pick this list from the API response.
        // 3️⃣ Why past 7 days is different
        // Most weather APIs do not include historical data in the main forecast API.
        // That’s why we have a separate function:
        // final past = await _weatherService.getPastSevenDaysWeather(city)
        // This likely makes another API call specifically for historical data.
        // Forecast = future weather → included in main API.
        // Past weather = historical → needs a separate endpoint.
        newt7days = foreCast['forecast']?['forecastday'] ?? [];
        // Assigns historical weather data fetched earlier.
        // me made in api service file by using subtract func
        pastweek = past;
        // Gets city name from API (foreCast["location"]["name"])
        // ? → null-aware: if location is null, no error
        // ?? city → if null, keep previous city value
        city = foreCast["location"]?["name"] ?? city;
        // Similar logic for country
        // Defaults to empty string if null
        country = foreCast["location"]?["country"] ?? '';
        // Marks data loading complete, hides spinner in UI.
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        // Resets all weather data to empty/default values
        // Stops loading (isLoading = false)
        currentValue = {};
        hourly = [];
        pastweek = [];
        newt7days = [];
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("City not found or invalid. Please enter a valid city name"
        ),
        ),
      );
    }
  }
  // String → the function returns a string.
  // formateTime → the name of the function. (Note: small typo, usually should be formatTime)
  // (String timeString) → the function takes one argument called timeString of type String.
  // timeString is expected to be a date/time in text format, e.g., "2025-12-28 15:00:00".
  String formateTime(String timeString) {
    // DateTime.parse(timeString) → converts a string into a DateTime object.
    DateTime time = DateTime.parse(timeString);
    // DateFormat → from the intl package in Dart, used for date and time formatting.
    // j() → hour in AM/PM format.
    // Example: 1 A.M, 5 P.M
    // .format(time) → formats the DateTime object time into a string in the format defined by j().
    // So if timeString was "2025-12-28 15:00:00":
    return DateFormat.j().format(time); // 1 A.M 5 P.M
  }

  @override
  Widget build(BuildContext context) {
    // String iconPath → declares a string variable called iconPath.
    // currentValue["condition"] → accesses the "condition" key from currentValue map.
    // currentValue is probably a map representing current weather data.
    // ?["icon"] → null-aware access:
    // If currentValue["condition"] is null, Dart doesn’t throw an error and just returns null.
    // ?? '' → null-coalescing operator:
    // If the result of currentValue["condition"]?["icon"] is null, assign empty string '' instead.
    // In plain words:
    // “Get the icon URL from currentValue. If it doesn’t exist, make it an empty string.”
    late String iconPath = currentValue["condition"]?["icon"]??'';
    // Breakdown:
    // late String imageUrl → declares a string variable imageUrl that will hold the full URL to the icon.
    // iconPath.isNotEmpty → checks if iconPath is not an empty string.
    // ? "https:$iconPath" : "" → ternary operator (if-else in one line):
    // If iconPath is not empty → prepend "https:" to iconPath → this is the full URL.
    // If iconPath is empty → assign empty string "".
    // ✅ In plain words:
    // “If we have an icon path, make a full URL starting with https:. If not, leave it empty.”
    late String imageUrl = iconPath.isNotEmpty?"https:$iconPath":"";
    // http confusion
    // What the API actually gives
    // Most weather APIs (like WeatherAPI) return icon paths like this:
    // //cdn.weatherapi.com/weather/64x64/day/116.png
    // Notice: it starts with //, not http:// or https://
    // This is called a protocol-relative URL.
    // It means “use the same protocol (HTTP or HTTPS) as the page or app is using.”
    // But in Flutter, when using Image.network(), we need a fully qualified URL.
    late Widget imageWidget = iconPath.isNotEmpty?Image.network(
        imageUrl,
        height: 200,
        width: 200,
        fit: BoxFit.cover) : SizedBox();
    final themeMode = ref.watch(themeNotifierProvider);
    final notifier = ref.read(themeNotifierProvider.notifier);
    final isDark = themeMode == ThemeMode.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).primaryColor,
        actions: [
          SizedBox(width: 25),
          SizedBox(width: 250, height: 50,
            // text filed where enters a city name for getting weather of that city
            child: TextField(
              onSubmitted: (value) {
                // here value means which text user write in the textfield
                if(value.trim().isEmpty){
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar
                        (content: Text(
                          "Please Enter a city name"
                      ),
                      ),
                  );
                  return;
                }
                // city is the parameter of APi or api related function by which we are calling data
                // this line means that the text (city )user write in the text field is assigining to the api for calling data
                city = value.trim();
                // _fetch weather is the function we made above in this file
                // it is made for fetching data dynamically
                _fetchWeather();
              },
            decoration: InputDecoration(
              labelText: "Search Clip",
              prefixIcon: Icon(Icons.search, color: Theme.of(context).colorScheme.surface,),
              labelStyle: TextStyle(color: Theme.of(context).colorScheme.surface),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.surface,
                ),
              ),
            ),
          ),
          ),
          Spacer(),
          GestureDetector(
            // riverpod state notifier
            onTap: notifier.toggleTheme,
            child: Icon(
              isDark ? Icons.light_mode : Icons.dark_mode,
            color: isDark? Colors.white : Colors.black,
              size: 30,
            ),
          ),
          SizedBox(width: 25),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20),
          if(isLoading) Center(child: CircularProgressIndicator())
            // Breakdown:
          // ...numbers → spread operator, adds all elements of numbers into result
          // if (addMore) ...[3, 4] → if addMore is true, spread [3, 4] into the list
          // else ...[5, 6] → if addMore is false, spread [5, 6] into the list
          // So else ...[ means: conditionally add a list of items if the if condition is false.
          else...[
            if(currentValue.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 1️⃣ " $city ${...}" → String interpolation
                  // $city → insert the value of the variable city into the string.

                  // 2️⃣ country.isNotEmpty ? ',$country' : '' → ternary operator
                  // This is a conditional expression:
                  // condition ? valueIfTrue : valueIfFalse
                  // Here:
                  // country.isNotEmpty → checks if the country string is not empty
                  // ? ',$country' → if true, add a comma + country
                  // : '' → if false, add an empty string (nothing)
                  Text("$city ${country.isNotEmpty ? ',$country' : ''}",
                  maxLines: 1,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                    fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.secondary,
                  ),
                  ),
                  // currentValue means : gets current weather info from API.
                  Text("${currentValue["temp_c"]}°C",
                    style: TextStyle(
                    fontSize: 50,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  ),
                  // CurrentValue
                  // currentValue is a Map that stores the current weather data returned by the API.
                  // Example structure:
                  // {
                  //   "temp_c": 22.0,
                  //   "condition": {
                  //     "text": "Partly cloudy",
                  //     "icon": "//cdn.weatherapi.com/weather/64x64/day/116.png"
                  //   }
                  // }
                  // 2️⃣ currentValue["condition"]
                  // Accesses the "condition" key inside the currentValue map.
                  // "condition" itself is another map containing text (description) and icon.
                  // 3️⃣ ?["text"]
                  // ? is the null-aware operator.
                  // It ensures that if currentValue["condition"] is null, the code does not crash, and the whole expression returns null.
                  // "text" is the actual weather description string, e.g., "Partly cloudy".
                  // 4️⃣ ?? ""
                  // ?? is the null-coalescing operator.
                  // If currentValue["condition"]?["text"] is null, it returns an empty string "" instead of crashing.
                  Text("${currentValue["condition"]?["text"] ?? ""}",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                  // custom widget on line191
                  imageWidget,
                  Padding(padding: EdgeInsets.all(15),
                  child: Container(
                    height: 100,
                    // Make this widget as wide as possible (use all available horizontal space)
                    width: double.maxFinite,
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                        boxShadow: [
                          BoxShadow(
                          color: Theme.of(context).colorScheme.primary,
                            // This line usually appears in BoxShadow, Transform, or other layout/graphics-related widgets.
                            // Move or shift something 1 unit to the right and 1 unit down.
                            offset: Offset(1, 1),
                            // Controls how blurry (soft) the shadow is.
                            // The shadow will be quite soft and smooth, not sharp.
                            blurRadius: 10,
                            // spreadRadius: 1, means
                            // Controls how much the shadow expands or shrinks.
                            // Breakdown
                            // Positive value → shadow grows outward
                            // Zero → shadow stays same size
                            // Negative value → shadow shrinks inward
                            // The shadow is slightly bigger than the widget.
                            spreadRadius: 1,
                        ),
                        ],
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // for Humidity
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.network("https://cdn-icons-png.flaticon.com/512/4148/4148460.png",width: 30, height: 30),
                            Text(
                              // currentValue gets the current weather data info from an API
                              "${currentValue["humidity"]}%",
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.secondary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text("Humidity",
                              style: TextStyle(
                                  color: Theme.of(context).colorScheme.secondary,
                                  fontWeight: FontWeight.bold
                              ),
                            ),
                          ],
                        ),
                        // for wind
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.network("https://cdn-icons-png.flaticon.com/512/4148/4148460.png",width: 30, height: 30),
                            Text(
                              //  // currentValue means : gets current weather info from API.
                              "${currentValue["wind_kph"]} kph",
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.secondary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text("Wind",
                              style: TextStyle(
                                  color: Theme.of(context).colorScheme.secondary,
                                  fontWeight: FontWeight.bold
                              ),
                            ),
                          ],
                        ),
                        // for max temp
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.network(
                                "https://cdn-icons-png.flaticon.com/512/4148/4148460.png",
                                width: 30,
                                height: 30),
                            Text(
                              // Step-by-step breakdown
                              // 1️⃣ Text("...")
                              // Displays text on the screen.
                              // 2️⃣ "${ ... }" → String interpolation
                              // Inserts the result of an expression inside a string.
                              // 3️⃣ hourly.isNotEmpty ? ... : "N/A" → Ternary operator
                              // This is:
                              // condition ? valueIfTrue : valueIfFalse
                              // hourly.isNotEmpty → checks if the hourly list has data
                              // If true → calculate the temperature
                              // If false → show "N/A"
                              // 👉 Prevents app crash when the list is empty.
                              // 4️⃣ hourly.map((h) => h["temp_c"])
                              // hourly → list of hourly weather data
                              // .map(...) → transform each item
                              // (h) => h["temp_c"] → extract temp_c from each hour
                              // Example:
                              // hourly = [
                              //   {"temp_c": 18},
                              //   {"temp_c": 22},
                              //   {"temp_c": 20}
                              // ];
                              // After map:
                              // [18, 22, 20]
                              // 5️⃣ .reduce((a, b) => a > b ? a : b)
                              // reduce → combines the list into one value
                              // (a, b) => a > b ? a : b → picks the larger number
                              // This effectively finds the maximum temperature
                              // Step by step:
                              // compare 18 and 22 → 22
                              // compare 22 and 20 → 22
                              // Final result:
                              // 22
                              // Final result behavior
                              // If hourly has data:
                              // Shows the highest hourly temperature (temp_c)
                              // If hourly is empty:
                              // Shows "N/A"
                              // ✅ Plain English
                              // “If hourly weather data exists, find the highest temperature of the day and display it. Otherwise, show ‘N/A’.”
                              // 💡 Extra tip (cleaner & safer version)
                              // You can make it clearer like this:
                              // Text(
                              //   hourly.isNotEmpty
                              //       ? hourly.map((h) => h["temp_c"] as num).reduce((a, b) => a > b ? a : b).toString()
                              //       : "N/A",
                              // )
                              "${hourly.isNotEmpty ? hourly.map((h)=>h["temp_c"]).reduce((a,b)=> a>b?a:b):"N/A"}",
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.secondary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text("Max Temp",
                              style: TextStyle(
                                  color: Theme.of(context).colorScheme.secondary,
                                  fontWeight: FontWeight.bold
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  ),
                  SizedBox(height: 15),
                  Container(
                    height: 250,
                    width: double.maxFinite,
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: Theme.of(context).colorScheme.secondary
                        ),
                      ),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(40),),
                    ),
                    child: Column(
                      children: [
                        SizedBox(height: 10),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Today Forecast",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.secondary
                                ),
                              ),
                              GestureDetector(
                                onTap: (){
                                  // pushing to weekly forecast screen with all parameters
                                  Navigator.push(context, MaterialPageRoute(builder: (context) => WeeklyForecast(
                                      currentValue: currentValue,
                                      city: city,
                                      pastweek: pastweek,
                                      next7Days: newt7days)));
                                },
                                child: Text("Weekly Forecast",
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).colorScheme.onPrimary
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                        Divider(color: Theme.of(context).colorScheme.secondary),
                        SizedBox(height: 10),
                        SizedBox(height: 165,
                        child: ListView.builder(
                          // hourly = foreCast['forecast']?['forecastday']?[0]?['hour'] ?? [];
                          // we have made this variable on line 85 and above this line detail is written
                          itemCount: hourly.length,
                          scrollDirection: Axis.horizontal,
                            itemBuilder: (context, index) {
                            final hour = hourly[index];
                            final now = DateTime.now();
                            // DateTime.parse(...)
                            // → Converts a date–time string into a Dart DateTime object.
                            // hour["time"]
                            // → Gets the "time" value from the hour map.
                            // → This value is usually a string like:
                            // "2025-01-02 14:00"
                            final hourTime = DateTime.parse(hour["time"]);
                            // Word-by-word breakdown
                            // final isCurrentHour
                            // → Boolean (true or false) variable.
                            // now.hour == hourTime.hour
                            // → Checks if current hour equals the hour from API data.
                            // &&
                            // → Logical AND operator.
                            // → Both conditions must be true.
                            // now.day == hourTime.day
                            // → Checks if today’s day equals the day in API data.
                            // Why we check BOTH hour and day
                            // Without checking the day:
                            // 2 PM yesterday and 2 PM today would look the same ❌
                            // By checking both:
                            // Ensures it is this exact hour today ✅
                            final isCurrentHour = now.hour == hourTime.hour  && now.day == hourTime.day;
                              return Padding(
                                  padding: EdgeInsets.all(8),
                                child: Container(
                                    height: 70,
                                  padding: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: isCurrentHour ? Theme.of(context).colorScheme.onPrimary
                                    : Colors.black38,
                                    borderRadius: BorderRadius.circular(40),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // formatetime is the user defined function we have made it above
                                      Text( isCurrentHour ? "Now" : formateTime(hour["time"]),
                                      style: TextStyle(
                                        color: Theme.of(context).colorScheme.secondary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      ),
                                      SizedBox(height: 10),
                                      // hour["condition"]?["icon"] → gets the icon path from the hourly weather map.
                                      // Example: "//cdn.weatherapi.com/weather/64x64/day/116.png"
                                      // ? → null-aware operator: prevents errors if "condition" is missing.
                                      // "https:${...}" → prepends https: to make it a full URL:
                                      // Result: "https://cdn.weatherapi.com/weather/64x64/day/116.png"
                                      // ✅ This is the URL Flutter will fetch.
                                      Image.network("https:${hour["condition"]?["icon"]}", 
                                        width: 40, 
                                        height: 40, 
                                        fit: BoxFit.cover
                                      ),
                                      SizedBox(height: 10),
                                      Text("${hour["temp_c"]}°C",
                                      style: TextStyle(
                                        color: Theme.of(context).colorScheme.secondary,
                                        fontWeight: FontWeight.w500,
                                      )),
                                    ],
                                  ),
                                ),
                              );
                            },),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
