import 'dart:convert';
// Built-in Dart library
// Used to convert: // JSON → Dart Map // Dart Map → JSON
// used for jsonDecode(response.body)
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
// What is http?
// External package for network calls
// Used to:
// get()  // post()  // put()  // as http  // Alias (nickname)
// So instead of writing:  Client.get()  -> You write:  http.get()

const String apiKey = "ed9f0ab134d3408d91c233624252512";

class WeatherApiService {
  final String _baseUrl = "https://api.weatherapi.com/v1";
  Future<Map<String, dynamic>> getHourlyForeCast(String location) async{
    // Word-by-word: // Part	Meaning
    // Future	-> Data will come later
    // Map<String, dynamic> ->	JSON object
    // getHourlyForeCast -> function name
    // String location ->	city name
    // async	function -> uses await
    // 📌 This function returns JSON weather data
    final url = Uri.parse("$_baseUrl/forecast.json?key=$apiKey&q=$location&days=7");
    // Creates API URL
    // forecast.json → endpoint
    // key → authentication
    // q → location (city)
    // days=7 → 7-day forecast
    // Example final URL:
    // https://api.weatherapi.com/v1/forecast.json?key=XXXX&q=Lahore&days=7
    final res = await http.get(url);
    // Sends GET request
    // await pauses function until response arrives
    // res = HTTP response
    if(res.statusCode != 200) {
      // 200 → success // Any other code → error
      // throw stops function and sends error to UI
      throw("Failed to fetch data: ${res.body}");
    }
    final data = jsonDecode(res.body);
    // Converts JSON string → Dart Map
    // Json → { "location": { "name": "Lahore" } } // Map → Map<String, dynamic>
    // check if API returned an error (invalid location)
    if(data.containsKey("error")){
      // Why this?
      // WeatherAPI sends 200 OK even for errors
      // Error is inside JSON body
      throw Exception(data["error"]["message"] ?? 'Invalid location');
      // This checks for: → "error": { "message": "No matching location" }
    }
    return data;
    // Sends JSON data back to UI
    // UI will extract values
}

// fore previous 7 day forecast

Future<List<Map<String, dynamic>>> getPastSevenDaysWeather(String location) async {
    // “This function will eventually return a list of maps, where each map is JSON data of ONE DAY’s weather.”
    // Return type: → // List → multiple days →  // Each item → full weather JSON
    // 2️⃣ What is actually returned at runtime?
  // NOT returned:  → // ❌ Widget // ❌ Model // ❌ String // ❌ Single Map
  // RETURNED: → ✅ List<Map<String, dynamic>>
  // res.body (String) ---->
  // { "location": {...},
  //   "forecast": {
  //     "forecastday": [
  //       {
  //         "date": "2025-01-05",
  //         "day": {
  //           "maxtemp_c": 20.0,
  //           "mintemp_c": 10.0 } } ] } }
  //  sonDecode converts it into WHAT?
  // final data = jsonDecode(res.body);
  // Becomes:
  // Map<String, dynamic> data
  // Which looks like this in memory:
  // {
  //   "location": {...},
  //   "forecast": {
  //     "forecastday": [
  //       {
  //         "date": "2025-01-05",
  //         "day": {
  //           "maxtemp_c": 20.0,
  //           "mintemp_c": 10.0 } } ] } }

  // How is the LIST created?
  // At start:
  // final List<Map<String, dynamic>> pastWeather = [];
  // Then for each day:
  // pastWeather.add(data);
  // After 7 iterations, the list becomes:
  // pastWeather = [
  //   { JSON for Day 1 },
  //   { JSON for Day 2 },
  //   { JSON for Day 3 },
  //   { JSON for Day 4 },
  //   { JSON for Day 5 },
  //   { JSON for Day 6 },
  //   { JSON for Day 7 }
  // ];

    final List<Map<String, dynamic>> pastWeather = [];
    // Empty list -> // Will store past day weather data
    final today = DateTime.now();
    // Gets current date: -> // Example: 2025-01-12
    for (int i =1; i<=7;i++){
      // Runs 7 times -> // Fetches weather for each past day
      final data = today.subtract(Duration(days: i));
      // today.subtract(...) // Means: -> “Call the subtract function of the DateTime object”
      // What is subtract?
      // Built-in DateTime method → Returns a NEW DateTime → Does NOT modify the original today
      // What is Duration? → Built-in Dart class → Represents a span of time
      // Examples: → Duration(days: 1) → Duration(hours: 5) → Duration(minutes: 30)
      // Assume:  today = 2025-01-12
      // Loop execution:
      // i = 1 → today.subtract(Duration(days: 1)) → 2025-01-11
      // i = 2 → today.subtract(Duration(days: 2)) → 2025-01-10
      // today = 2025-01-12
      // data (i=1) → 2025-01-11
      // data (i=2) → 2025-01-10
      // data (i=3) → 2025-01-09
      final formattedDate = "${data.year}-${data.month.toString().padLeft(2, "0")}-${data.day.toString().padLeft(2,"0")}";
      // date format
      // padLeft function adds characters to the LEFT side of a string until it reaches a required length.
      // If the month or day already has TWO digits, padLeft() does NOTHING.
      // It does NOT add extra zeros. // "7".padLeft(3, "0") → Result: → "007"
      // Case 1️⃣: Single-digit month/day
      // "3".padLeft(2, "0")
      // Current length = 1
      // Required length = 2
      // Missing = 1
      // ✅ Result: → "03"
      // Case 2️⃣: Two-digit month/day
      // "12".padLeft(2, "0")
      // Current length = 2
      // Required length = 2
      // Missing = 0
      // ✅ Result: → "12" // no change at all
      // Case 3️⃣: More than two digits (just for knowledge)
      // "123".padLeft(2, "0")
      // Current length = 3
      // Required length = 2
      // ✅ Result: // "123"
      // ⚠️ padLeft() never cuts strings, it only adds if needed.
      final url = Uri.parse("$_baseUrl/history.json?key=$apiKey&q=$location&dt=$formattedDate");
      // /history.json
      // What is this? API endpoint → Tells WeatherAPI: → “Give me historical weather data”
      // Example values → formattedDate →
      // Loop i → formattedDate
      // 1 → 	2025-01-11
      // 2 → 	2025-01-10
      // 3 → 	2025-01-09
      // 7 → 	2025-01-05
      // FULL URL EXAMPLE (REAL)
      // Loop iteration 1:
      // https://api.weatherapi.com/v1/history.json?key=XXXX&q=Lahore&dt=2025-01-11
      // Loop iteration 2:
      // https://api.weatherapi.com/v1/history.json?key=XXXX&q=Lahore&dt=2025-01-10
      // VERY IMPORTANT QUESTION YOU ASKED 🔥
      // “Will it create 7 URLs after loop?” → ✅ YES — EXACTLY
      // Loop runs 7 times
      // Each time:
      // formattedDate changes
      // URL changes
      // HTTP request is sent
      // So total:
      // ✔ 7 different URLs
      // ✔ 7 API calls
      // ✔ 7 days of historical data
      // WHY WEATHER API NEEDS THIS?
      // WeatherAPI cannot return multiple past days in one request so
      // One request = one date
      // That’s why loop is required
      // For each of the last 7 days, create a URL with that date and fetch historical weather.”
      final res = await http.get(url);
      // 2️⃣ What happens:
      //
      // Iteration 1: sends 1 HTTP request → gets 1 response → res holds it
      //
      // Iteration 2: sends 1 HTTP request → gets 1 response → res holds it
      //
      // …
      //
      // Iteration 7: sends 1 HTTP request → gets 1 response → res holds it
      //
      // 3️⃣ Total responses
      //
      // 7 requests → 7 responses
      //
      // Each iteration has only 1 response stored in res
      //
      // If you want to keep all responses, you need a list:
      if(res.statusCode == 200) {
        final data = jsonDecode(res.body);
        // 🔹 Short Answer (One Line)
        // 👉 data is created ONE time per API response
        // 👉 Inside the loop, it is created 7 times (once per iteration)
        // 🔹 Now let’s explain SLOWLY and CLEARLY
        // The line:
        // final data = jsonDecode(res.body);
        // 1️⃣ Where is this line located?
        //
        // It is inside this loop:
        //
        // for (int i = 1; i <= 7; i++) {
        //   ...
        //   final res = await http.get(url);
        //
        //   if (res.statusCode == 200) {
        //     final data = jsonDecode(res.body);
        //     ...
        //   }
        // }
        // 2️⃣ How many times does the loop run?
        // for (int i = 1; i <= 7; i++)
        // ➡️ Loop runs 7 times
        // 3️⃣ What happens EACH time?
        // For each iteration:
        // A new URL is created (new date)
        // A new API request is sent
        // A new response is received
        // jsonDecode(res.body) runs
        // A NEW data variable is created
        // 4️⃣ So how many times is data created?
        // Loop Iteration	data created?
        // i = 1	✅ Yes
        // i = 2	✅ Yes
        // i = 3	✅ Yes
        // i = 4	✅ Yes
        // i = 5	✅ Yes
        // i = 6	✅ Yes
        // i = 7	✅ Yes
        // ✔ Total: 7 times
        // 5️⃣ Is this the SAME data variable?
        // ❌ NO
        // Each iteration has its own data
        // They have same variable name, But different memory values
        // Example:
        // Iteration 1 → data = { weather for 2025-01-11 }
        // Iteration 2 → data = { weather for 2025-01-10 }
        // Iteration 3 → data = { weather for 2025-01-09 }
        // 6️⃣ Where does each data go?
        // After decoding:
        // pastWeather.add(data);
        // So each data is stored in the list
        // Then next iteration creates a new data
        // 7️⃣ Visual Memory Diagram 🧠
        // Loop start
        //    ↓
        // API call → res.body → jsonDecode → data #1 → added to list
        //    ↓
        // API call → res.body → jsonDecode → data #2 → added to list
        //    ↓
        // ...
        //    ↓
        // API call → res.body → jsonDecode → data #7 → added to list
        // After loop ends
        // return pastWeather;
        // cheq if Api returned an error (invalid location)
        if(data.containsKey('error')) {
          throw Exception(data['error']['message'] ?? "Invalid location");
        }
        if (data['forecast']?['forecastday'] != null) {
          // data['forecast'] → accesses the value associated with key "forecast" in the map.
          // ? → null-aware operator.
          // It prevents errors if data['forecast'] is null.
          // Without it, if data['forecast'] is null, Dart would throw an exception trying to access ['forecastday'].
          // So:
          // data['forecast']?['forecastday'] means:
          // “If data['forecast'] is not null, get ['forecastday']; otherwise, return null.”
          // 2️⃣ != null
          // Checks whether the forecastday key actually exists and has some value.
          // If the API didn’t return forecastday, this condition will be false.
          pastWeather.add(data);
          // .add(data) → adds the entire data Map to the list.
          // This means you’re storing all the valid weather responses in pastWeather.
          // ✅ Summary in plain words
          // This code:
          // Checks if the API response data contains a non-null forecastday inside forecast.
          // If it does, it adds the whole data object to the pastWeather list.
          // If it doesn’t, it skips adding (probably because the API didn’t return a valid forecast).
        }
      } else {
        debugPrint("Failed to fetch post data for $formattedDate: ${res.body}");
      }
    }
    return pastWeather;
}
}
// Example
// final data = {
//   "forecast": {
//     "forecastday": [
//       {"date": "2025-12-28", "temp": 20},
//       {"date": "2025-12-29", "temp": 22}
//     ]
//   }
// };
//
// List pastWeather = [];
//
// if (data['forecast']?['forecastday'] != null) {
//   pastWeather.add(data);
// }
//
// print(pastWeather.length); // 1