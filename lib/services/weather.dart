import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/store.dart';

class DayWx {
  final DateTime date;
  final double tmax, tmin, rain, rainProb, et0, wind, humidity;
  final int code;
  final bool forecast; // false = past day (model reanalysis), true = forecast
  DayWx(this.date, this.tmax, this.tmin, this.rain, this.rainProb, this.et0, this.wind, this.humidity, this.code, this.forecast);
}

class CurrentWx {
  final double temp, feels, humidity, wind, rain;
  final int code;
  final DateTime time;
  CurrentWx(this.temp, this.feels, this.humidity, this.wind, this.rain, this.code, this.time);
}

class WxBundle {
  final CurrentWx current;
  final List<DayWx> days; // past 7 + today + forecast 6
  final bool cached;
  final DateTime fetched;
  WxBundle(this.current, this.days, this.cached, this.fetched);
  DayWx? get today {
    final n = DateTime.now();
    for (final d in days) { if (d.date.year == n.year && d.date.month == n.month && d.date.day == n.day) return d; }
    return days.isEmpty ? null : days.last;
  }
  List<DayWx> get future {
    final n = DateTime.now();
    final t = DateTime(n.year, n.month, n.day);
    return days.where((d) => !d.date.isBefore(t)).toList();
  }
  List<DayWx> get past {
    final n = DateTime.now();
    final t = DateTime(n.year, n.month, n.day);
    return days.where((d) => d.date.isBefore(t)).toList();
  }
}

class Place {
  final String name, region, country;
  final double lat, lon;
  Place(this.name, this.region, this.country, this.lat, this.lon);
}

class WeatherService {
  /// Open-Meteo is free for non-commercial use without an API key (fair-use daily limits).
  static Future<WxBundle> fetch(Store store, double lat, double lon) async {
    final key = '${lat.toStringAsFixed(2)}_${lon.toStringAsFixed(2)}';
    final url = Uri.parse('https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon'
        '&current=temperature_2m,relative_humidity_2m,apparent_temperature,precipitation,wind_speed_10m,weather_code'
        '&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max,et0_fao_evapotranspiration,wind_speed_10m_max,relative_humidity_2m_mean'
        '&past_days=7&forecast_days=7&timezone=auto');
    try {
      final r = await http.get(url).timeout(const Duration(seconds: 15));
      if (r.statusCode != 200) throw Exception('http ${r.statusCode}');
      await store.setWeatherCache(key, jsonEncode({'t': DateTime.now().toIso8601String(), 'b': r.body}));
      return _parse(r.body, false, DateTime.now());
    } catch (_) {
      final c = store.weatherCache(key);
      if (c != null) {
        final m = jsonDecode(c);
        return _parse(m['b'], true, DateTime.tryParse(m['t']) ?? DateTime.now());
      }
      rethrow;
    }
  }

  static double _d(dynamic v) => (v as num?)?.toDouble() ?? 0;

  static WxBundle _parse(String body, bool cached, DateTime fetched) {
    final j = jsonDecode(body);
    final c = j['current'];
    final cur = CurrentWx(_d(c['temperature_2m']), _d(c['apparent_temperature']), _d(c['relative_humidity_2m']),
        _d(c['wind_speed_10m']), _d(c['precipitation']), (c['weather_code'] as num?)?.toInt() ?? 0,
        DateTime.tryParse(c['time'] ?? '') ?? DateTime.now());
    final d = j['daily'];
    final times = List<String>.from(d['time']);
    final n = DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    final days = <DayWx>[];
    for (var i = 0; i < times.length; i++) {
      final dt = DateTime.parse(times[i]);
      double g(String k) => _d((d[k] as List)[i]);
      days.add(DayWx(dt, g('temperature_2m_max'), g('temperature_2m_min'), g('precipitation_sum'),
          g('precipitation_probability_max'), g('et0_fao_evapotranspiration'), g('wind_speed_10m_max'),
          g('relative_humidity_2m_mean'), ((d['weather_code'] as List)[i] as num?)?.toInt() ?? 0, !dt.isBefore(today)));
    }
    return WxBundle(cur, days, cached, fetched);
  }

  static Future<List<Place>> search(String q, bool ar) async {
    final u = Uri.parse('https://geocoding-api.open-meteo.com/v1/search?name=${Uri.encodeQueryComponent(q)}&count=8&language=${ar ? 'ar' : 'en'}');
    final r = await http.get(u).timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) throw Exception('http ${r.statusCode}');
    final j = jsonDecode(r.body);
    return [for (final x in (j['results'] as List? ?? []))
      Place(x['name'] ?? '', x['admin1'] ?? '', x['country'] ?? '', _d(x['latitude']), _d(x['longitude']))];
  }

  /// Weather history for the analytics screen (Open-Meteo archive, free).
  static Future<List<DayWx>> history(double lat, double lon, int days) async {
    final end = DateTime.now().subtract(const Duration(days: 3));
    final start = end.subtract(Duration(days: days));
    String f(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final u = Uri.parse('https://archive-api.open-meteo.com/v1/archive?latitude=$lat&longitude=$lon&start_date=${f(start)}&end_date=${f(end)}'
        '&daily=temperature_2m_max,temperature_2m_min,precipitation_sum,et0_fao_evapotranspiration&timezone=auto');
    final r = await http.get(u).timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) throw Exception('http ${r.statusCode}');
    final d = jsonDecode(r.body)['daily'];
    final t = List<String>.from(d['time']);
    return [for (var i = 0; i < t.length; i++)
      DayWx(DateTime.parse(t[i]), _d((d['temperature_2m_max'] as List)[i]), _d((d['temperature_2m_min'] as List)[i]),
          _d((d['precipitation_sum'] as List)[i]), 0, _d((d['et0_fao_evapotranspiration'] as List)[i]), 0, 0, 0, false)];
  }

  static String describe(int code, bool ar) {
    String p(String a, String e) => ar ? a : e;
    if (code == 0) return p('صافي', 'Clear');
    if (code <= 2) return p('غائم جزئيا', 'Partly cloudy');
    if (code == 3) return p('غائم', 'Overcast');
    if (code == 45 || code == 48) return p('ضباب', 'Fog');
    if (code >= 51 && code <= 57) return p('رذاذ', 'Drizzle');
    if (code >= 61 && code <= 67) return p('مطر', 'Rain');
    if (code >= 71 && code <= 77) return p('ثلج', 'Snow');
    if (code >= 80 && code <= 82) return p('زخات مطر', 'Rain showers');
    if (code >= 95) return p('عاصفة رعدية', 'Thunderstorm');
    return p('متقلب', 'Mixed');
  }
}
