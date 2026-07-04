import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;

class WeatherData {
  final double temperature;
  final int weatherCode;
  final String emoji;
  final String description;
  WeatherData({
    required this.temperature,
    required this.weatherCode,
    required this.emoji,
    required this.description,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final current = json['current_weather'] as Map<String, dynamic>;
    final temp = (current['temperature'] as num).toDouble();
    final code = (current['weathercode'] as num).toInt();

    return WeatherData(
      temperature: temp,
      weatherCode: code,
      emoji: _getWeatherEmoji(code),
      description: _getWeatherDescription(code),
    );
  }

  static String _getWeatherEmoji(int code) {
    if (code == 0) return '☀️';
    if (code >= 1 && code <= 3) return '⛅';
    if (code == 45 || code == 48) return '🌫️';
    if (code >= 51 && code <= 55) return '🌦️';
    if (code >= 61 && code <= 65) return '🌧️';
    if (code >= 71 && code <= 75) return '❄️';
    if (code >= 80 && code <= 82) return '🌦️';
    if (code >= 95 && code <= 99) return '⛈️';
    return '🌡️';
  }

  static String _getWeatherDescription(int code) {
    if (code == 0) return 'Despejado';
    if (code == 1) return 'Mayormente despejado';
    if (code == 2) return 'Parcialmente nublado';
    if (code == 3) return 'Nublado';
    if (code == 45 || code == 48) return 'Neblina';
    if (code >= 51 && code <= 55) return 'Llovizna';
    if (code >= 61 && code <= 65) return 'Lluvia';
    if (code >= 71 && code <= 75) return 'Nieve';
    if (code >= 80 && code <= 82) return 'Chubascos';
    if (code >= 95 && code <= 99) return 'Tormenta';
    return 'Desconocido';
  }
}

class HourlyForecast {
  final DateTime time;
  final double temperature;
  final int weatherCode;
  final String emoji;
  final String description;
  HourlyForecast({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    required this.emoji,
    required this.description,
  });
}

class DailyForecast {
  final DateTime date;
  final int weatherCode;
  final double tempMax;
  final double tempMin;
  final String emoji;
  final String description;
  DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.tempMax,
    required this.tempMin,
    required this.emoji,
    required this.description,
  });
}

class DetailedWeatherData {
  final double currentTemp;
  final int currentWeatherCode;
  final double windSpeed;
  final int windDirection;
  final int humidity;
  final String emoji;
  final String description;
  final DateTime time;
  final List<HourlyForecast> hourlyForecasts;
  final List<DailyForecast> dailyForecasts;
  DetailedWeatherData({
    required this.currentTemp,
    required this.currentWeatherCode,
    required this.windSpeed,
    required this.windDirection,
    required this.humidity,
    required this.emoji,
    required this.description,
    required this.time,
    required this.hourlyForecasts,
    required this.dailyForecasts,
  });

  factory DetailedWeatherData.fromJson(Map<String, dynamic> json) {
    final current = json['current_weather'] as Map<String, dynamic>;
    final temp = (current['temperature'] as num).toDouble();
    final code = (current['weathercode'] as num).toInt();
    final wind = (current['windspeed'] as num).toDouble();
    final windDir = (current['winddirection'] as num).toInt();
    final timeStr = current['time'] as String;
    final currentTime = DateTime.parse(timeStr);
    final hourly = json['hourly'] as Map<String, dynamic>;
    final hourlyTimes = List<String>.from(hourly['time'] as List);
    final hourlyTemps = List<num>.from(hourly['temperature_2m'] as List);
    final hourlyCodes = List<num>.from(hourly['weathercode'] as List);
    final hourlyHumidities = List<num>.from(
      hourly['relative_humidity_2m'] as List,
    );
    int currentHumidity = 70;
    for (int i = 0; i < hourlyTimes.length; i++) {
      final hTime = DateTime.parse(hourlyTimes[i]);
      if (hTime.year == currentTime.year &&
          hTime.month == currentTime.month &&
          hTime.day == currentTime.day &&
          hTime.hour == currentTime.hour) {
        currentHumidity = hourlyHumidities[i].toInt();
        break;
      }
    }

    final List<HourlyForecast> hourlyList = [];
    for (int i = 0; i < hourlyTimes.length; i++) {
      final hTime = DateTime.parse(hourlyTimes[i]);
      if (hTime.isAfter(currentTime.subtract(const Duration(minutes: 30))) &&
          hourlyList.length < 24) {
        hourlyList.add(
          HourlyForecast(
            time: hTime,
            temperature: hourlyTemps[i].toDouble(),
            weatherCode: hourlyCodes[i].toInt(),
            emoji: WeatherData._getWeatherEmoji(hourlyCodes[i].toInt()),
            description: WeatherData._getWeatherDescription(
              hourlyCodes[i].toInt(),
            ),
          ),
        );
      }
    }
    final daily = json['daily'] as Map<String, dynamic>;
    final dailyTimes = List<String>.from(daily['time'] as List);
    final dailyCodes = List<num>.from(daily['weathercode'] as List);
    final dailyMaxes = List<num>.from(daily['temperature_2m_max'] as List);
    final dailyMines = List<num>.from(daily['temperature_2m_min'] as List);

    final List<DailyForecast> dailyList = [];
    for (int i = 0; i < dailyTimes.length; i++) {
      dailyList.add(
        DailyForecast(
          date: DateTime.parse(dailyTimes[i]),
          weatherCode: dailyCodes[i].toInt(),
          tempMax: dailyMaxes[i].toDouble(),
          tempMin: dailyMines[i].toDouble(),
          emoji: WeatherData._getWeatherEmoji(dailyCodes[i].toInt()),
          description: WeatherData._getWeatherDescription(
            dailyCodes[i].toInt(),
          ),
        ),
      );
    }

    return DetailedWeatherData(
      currentTemp: temp,
      currentWeatherCode: code,
      windSpeed: wind,
      windDirection: windDir,
      humidity: currentHumidity,
      emoji: WeatherData._getWeatherEmoji(code),
      description: WeatherData._getWeatherDescription(code),
      time: currentTime,
      hourlyForecasts: hourlyList,
      dailyForecasts: dailyList,
    );
  }
}

class WeatherService {
  static const double _latitude = -12.04318;
  static const double _longitude = -77.02824;

  Future<WeatherData?> fetchWeather() async {
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast?latitude=$_latitude&longitude=$_longitude&current_weather=true',
    );

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return WeatherData.fromJson(data);
      }
    } catch (e, stackTrace) {
      developer.log('Error al obtener clima', error: e, stackTrace: stackTrace);
    }
    return null;
  }

  Future<DetailedWeatherData?> fetchDetailedWeather() async {
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast?latitude=$_latitude&longitude=$_longitude&current_weather=true&hourly=temperature_2m,weathercode,relative_humidity_2m&daily=weathercode,temperature_2m_max,temperature_2m_min&timezone=auto',
    );

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return DetailedWeatherData.fromJson(data);
      }
    } catch (e, stackTrace) {
      developer.log(
        'Error al obtener clima detallado',
        error: e,
        stackTrace: stackTrace,
      );
    }
    return null;
  }
}
