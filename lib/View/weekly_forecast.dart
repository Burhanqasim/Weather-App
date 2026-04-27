import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WeeklyForecast extends StatefulWidget {
  final Map<String , dynamic> currentValue;
  final String city;
  final List<dynamic> pastweek;
  final List<dynamic> next7Days;

  const WeeklyForecast({
    super.key,
    required this.currentValue,
    required this.city,
    required this.pastweek,
    required this.next7Days
  });

  @override
  State<WeeklyForecast> createState() => _WeeklyForecastState();
}

class _WeeklyForecastState extends State<WeeklyForecast> {
  String formatApiData(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return "Invalid date";
    }
    try {
      final date = DateTime.parse(dateString);
      return DateFormat("d MMM, EEEE").format(date);
    } catch (e) {
      return "Invalid date";
    }
  }
  // String getIconUrl(String? icon) {
  //   if (icon == null || icon.isEmpty) return "";
  //   if (icon.startsWith("//")) return "https:$icon";
  //   return icon;
  // }
  // final iconUrl = getIconUrl(icon);
  //
  // leading: iconUrl.isNotEmpty
  //     ? Image.network(iconUrl, width: 40)
  //     : Icon(Icons.cloud),
  
  //  leading: icon.isNotEmpty
  //           ? Image.network(
  //         "https:$icon",
  //         width: 40,
  //         errorBuilder: (_, __, ___) => Icon(Icons.image_not_supported),
  //       )
  //           : Icon(Icons.image_not_supported),



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
                padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Column(
                  children: [
                    Text(widget.city,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                    Text("${widget.currentValue["temp_c"]}°C",
                      style: TextStyle(
                        fontSize: 50,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                    Text("${widget.currentValue["condition"]["text"]}",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                    Image.network("https:${widget.currentValue["condition"]?["icon"] ?? ""}",
                      width: 150,
                      height: 150,
                      fit: BoxFit.cover
                    ),
                  ],
                ),
                ),
                // next 7 day forecast
                SizedBox(height: 20),
                Text("Next 7 Days Forecast",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
                SizedBox(height: 10),
                ...widget.next7Days.map((day) {
                  final data = day["date"] ?? '';
                  final condition = day["day"]?["condition"]?["text"] ?? "";
                  final icon = day["day"]?["condition"]?["icon"] ?? "";
                  final maxTemp = day["day"]?["maxtemp_c"] ?? "";
                  final minTemp = day["day"]?["mintemp_c"] ?? "";
                  return ListTile(
                    leading: Image.network("https:$icon", width: 40,),
                    title: Text(formatApiData(data),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    ),
                    subtitle: Text("$condition $minTemp°C - $maxTemp°C",
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.secondary
                    ),
                    ),
                  );
                },
                ),
    SizedBox(height: 20),
    Text("Previous 7 Days Forecast",
    style: TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.bold,
    color: Theme.of(context).colorScheme.secondary,
    ),
    ),
    SizedBox(height: 10),
    ...widget.pastweek.map((day) {
      final foreCastDay = day["forecast"]?["forecastday"];
      if(foreCastDay == null || foreCastDay.isEmpty){
        return SizedBox.shrink();
      }
      final forecast = foreCastDay[0];
      // 2️⃣ forecast
      // This is the name of the variable you are creating.
      // It will hold one item from the list foreCastDay.
      // 3️⃣ foreCastDay[0]
      // foreCastDay → a list (probably of daily weather forecasts).
      // Example:
      // foreCastDay = [
      //   { "date": "2025-12-29", "day": {...} },
      //   { "date": "2025-12-30", "day": {...} },
      //   { "date": "2025-12-31", "day": {...} }
      // ];
      // [0] → access the first element of the list.
      // Lists in Dart are zero-indexed, so 0 means the first item.
      // ✅ What this line does
      // Takes the first day’s forecast from foreCastDay
      // Stores it in a variable called forecast for easy use later
      // Example:
      // forecast = { "date": "2025-12-29", "day": {...} }
      // Now you can use forecast["date"] or forecast["day"] instead of writing foreCastDay[0]["day"].
    final data = forecast["date"] ?? '';
    final condition = forecast["day"]?["condition"]?["text"] ?? "";
    final icon = forecast["day"]?["condition"]?["icon"] ?? "";
    final maxTemp = forecast["day"]?["maxtemp_c"] ?? "";
    final minTemp = forecast["day"]?["mintemp_c"] ?? "";
    return ListTile(
     leading: Image.network("https:$icon",width: 40),
      title: Text(formatApiData(data),
    style: TextStyle(
    color: Theme.of(context).colorScheme.secondary,
    ),
    ),
    subtitle: Text("$condition $minTemp°C - $maxTemp°C",
    style: TextStyle(
    color: Theme.of(context).colorScheme.secondary
    ),
    ),
    );
    },
    ),
              ],
            ),
            ),
          ),
      ),
    );
  }
}
