import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../core/i18n.dart';
import '../core/store.dart';
import '../core/theme.dart';
import '../core/units.dart';
import '../services/notifications.dart';
import '../services/weather.dart';
import '../widgets/common.dart';

class WxLocation {
  final String name;
  final double lat, lon;
  WxLocation(this.name, this.lat, this.lon);
}

IconData wxIcon(int c) {
  if (c == 0) return Icons.wb_sunny;
  if (c <= 2) return Icons.wb_cloudy_outlined;
  if (c == 3) return Icons.cloud;
  if (c == 45 || c == 48) return Icons.foggy;
  if (c >= 95) return Icons.thunderstorm;
  if (c >= 51 && c <= 82) return Icons.water_drop;
  return Icons.wb_cloudy;
}

/// Crop-related insights from the forecast. Forecasts can be wrong.
List<(String, String, Color)> wxInsights(WxBundle b, bool ar) {
  final out = <(String, String, Color)>[];
  final f = b.future.take(7).toList();
  if (f.isEmpty) return out;
  final hot = f.where((d) => d.tmax >= 35).toList();
  if (hot.isNotEmpty) {
    out.add((ar ? 'احتمال إجهاد حراري' : 'Possible heat stress',
        ar ? '${hot.length} أيام متوقع أن تبلغ فيها الحرارة 35°م أو أكثر. راقب الزهور والثمار واسق صباحا أو مساء.' : '${hot.length} day(s) forecast at 35°C or more. Watch flowers and fruit and irrigate early or late in the day.', AppColors.danger));
  }
  final cold = f.where((d) => d.tmin <= 4).toList();
  if (cold.isNotEmpty) {
    out.add((ar ? 'احتمال برد أو صقيع' : 'Possible cold or frost', ar ? 'حرارة صغرى 4°م أو أقل متوقعة. احم الشتلات الحساسة.' : 'Minimum temperature of 4°C or less forecast. Protect tender seedlings.', AppColors.info));
  }
  final wet = f.where((d) => d.rain >= 5 || d.rainProb >= 70).toList();
  if (wet.isNotEmpty) {
    out.add((ar ? 'أمطار قد تؤثر على الري' : 'Rain that may affect irrigation', ar ? 'أمطار محتملة خلال ${wet.length} أيام. قد تؤجل الري، لكن تحقق من الحقل أولا.' : 'Rain likely on ${wet.length} day(s). You may postpone irrigation, but check the field first.', AppColors.info));
  }
  final fungal = f.where((d) => d.humidity >= 80 && d.tmax >= 15 && d.tmax <= 28).toList();
  if (fungal.isNotEmpty || (wet.isNotEmpty && f.any((d) => d.tmax <= 28))) {
    out.add((ar ? 'ظروف تساعد على الأمراض الفطرية' : 'Conditions that favour fungal disease', ar ? 'رطوبة عالية مع حرارة معتدلة. افحص الأوراق بانتظام وتجنب الري بالرش في آخر اليوم.' : 'High humidity with mild temperatures. Scout leaves more often and avoid evening sprinkler watering.', AppColors.warn));
  }
  final windy = f.where((d) => d.wind >= 35).toList();
  if (windy.isNotEmpty) {
    out.add((ar ? 'رياح قوية' : 'Strong wind', ar ? 'رياح 35 كم/س أو أكثر. أجل الرش واربط النباتات الطويلة.' : 'Wind of 35 km/h or more. Postpone spraying and support tall plants.', AppColors.warn));
  }
  if (out.isEmpty) {
    out.add((ar ? 'لا تنبيهات' : 'No alerts', ar ? 'لا توجد ظروف غير عادية في توقعات 7 أيام.' : 'Nothing unusual in the 7-day forecast.', AppColors.green));
  }
  return out;
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});
  @override
  State<WeatherScreen> createState() => _WeatherState();
}

class _WeatherState extends State<WeatherScreen> {
  WxLocation? _loc;
  WxBundle? _wx;
  String? _err;
  bool _loading = false;
  final _q = TextEditingController();
  List<Place> _results = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loc == null) {
      final s = StoreScope.read(context);
      if (s.farms.isNotEmpty) {
        final f = s.farms.first;
        _loc = WxLocation(f.name, f.lat, f.lon);
        _load();
      }
    }
  }

  Future<void> _load() async {
    if (_loc == null) return;
    setState(() { _loading = true; _err = null; });
    try {
      final w = await WeatherService.fetch(StoreScope.read(context), _loc!.lat, _loc!.lon);
      if (mounted) setState(() => _wx = w);
    } catch (_) {
      if (mounted) setState(() { _err = context.tr('تعذر تحميل الطقس ولا توجد بيانات محفوظة.', 'Could not load weather and there is no saved data.'); _wx = null; });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _search() async {
    try {
      final r = await WeatherService.search(_q.text.trim(), context.isAr);
      setState(() => _results = r);
    } catch (_) {
      if (mounted) snack(context, context.tr('تعذر البحث', 'Search failed'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final ar = context.isAr;
    final wx = _wx;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('الطقس', 'Weather')), actions: [
        IconButton(onPressed: _loading ? null : _load, icon: const Icon(Icons.refresh)),
      ]),
      body: ListView(padding: Pad.page, children: [
        if (s.farms.isNotEmpty) SizedBox(height: 44, child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final f in s.farms)
            Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: ChoiceChip(
              label: Text(f.name), selected: _loc?.name == f.name && _loc?.lat == f.lat,
              onSelected: (_) { setState(() => _loc = WxLocation(f.name, f.lat, f.lon)); _load(); })),
        ])),
        Row(children: [
          Expanded(child: TextField(controller: _q, decoration: InputDecoration(hintText: context.tr('ابحث عن مدينة...', 'Search a city...'), prefixIcon: const Icon(Icons.search)), onSubmitted: (_) => _search())),
        ]),
        for (final r in _results)
          ListTile(dense: true, leading: const Icon(Icons.place_outlined), title: Text(r.name), subtitle: Text('${r.region} ${r.country}'),
            onTap: () { setState(() { _loc = WxLocation(r.name, r.lat, r.lon); _results = []; _q.clear(); }); _load(); }),
        if (_loc == null)
          SizedBox(height: 300, child: Empty(Icons.wb_sunny_outlined, context.tr('اختر موقعا', 'Choose a location'), context.tr('أضف مزرعة أو ابحث عن مدينة لعرض الطقس', 'Add a farm or search a city to see weather')))
        else if (_loading && wx == null)
          const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
        else if (wx == null)
          SizedBox(height: 260, child: Empty(Icons.cloud_off, context.tr('لا يوجد طقس', 'No weather'), _err ?? '', action: OutlinedButton(onPressed: _load, child: Text(context.tr('إعادة المحاولة', 'Retry')))))
        else ..._body(context, s, wx, ar),
      ]),
    );
  }

  List<Widget> _body(BuildContext context, Store s, WxBundle wx, bool ar) {
    final c = wx.current;
    final fut = wx.future.take(7).toList();
    return [
      const SizedBox(height: 10),
      if (wx.cached) Banner2(context.tr('لا يوجد اتصال. تعرض بيانات محفوظة من ${fmtDate(context, wx.fetched)}.', 'Offline. Showing saved data from ${fmtDate(context, wx.fetched)}.')),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.forest, Color(0xFF2E8B57)]), borderRadius: BorderRadius.circular(24)),
        child: Row(children: [
          Icon(wxIcon(c.code), color: Colors.white, size: 54),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_loc!.name, style: const TextStyle(color: Color(0xFFD6EBC6))),
            Text(fmtTemp(context, c.temp, s.settings), style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w800)),
            Text(WeatherService.describe(c.code, ar), style: const TextStyle(color: Colors.white)),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${context.tr('الرطوبة', 'Humidity')} ${arDigits(c.humidity.toStringAsFixed(0), ar)}%', style: const TextStyle(color: Colors.white)),
            Text('${context.tr('الرياح', 'Wind')} ${arDigits(c.wind.toStringAsFixed(0), ar)} ${context.tr('كم/س', 'km/h')}', style: const TextStyle(color: Colors.white)),
            Text('${context.tr('يحس كأنه', 'Feels')} ${fmtTemp(context, c.feels, s.settings)}', style: const TextStyle(color: Colors.white)),
          ]),
        ]),
      ),
      const SizedBox(height: 6),
      Text(context.tr('الطقس الحالي من نموذج Open-Meteo (قيمة مقدرة وليست من محطة في حقلك).', 'Current weather comes from the Open-Meteo model (an estimate, not a station in your field).'), style: TextStyle(color: Theme.of(context).hintColor, fontSize: 11)),
      Section(context.tr('تنبيهات للمحاصيل (من التوقعات)', 'Crop insights (from the forecast)'), Column(children: [
        for (final i in wxInsights(wx, ar)) Padding(padding: const EdgeInsets.only(bottom: 8), child: Banner2('${i.$1}: ${i.$2}', color: i.$3, icon: Icons.eco_outlined)),
        Text(context.tr('هذه توقعات وليست قياسات مؤكدة.', 'These are forecasts, not confirmed measurements.'), style: TextStyle(color: Theme.of(context).hintColor, fontSize: 11)),
      ])),
      Section(context.tr('توقعات 7 أيام', '7-day forecast'), Card(child: Column(children: [
        for (final d in fut)
          ListTile(
            dense: true,
            leading: Icon(wxIcon(d.code), color: AppColors.green),
            title: Text(_dayName(context, d.date)),
            subtitle: Text('${WeatherService.describe(d.code, ar)}  ·  ${context.tr('مطر', 'Rain')} ${arDigits(d.rain.toStringAsFixed(1), ar)} ${context.tr('مم', 'mm')} (${arDigits(d.rainProb.toStringAsFixed(0), ar)}%)'),
            trailing: Text('${fmtTemp(context, d.tmax, s.settings)} / ${fmtTemp(context, d.tmin, s.settings)}', style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
      ]))),
      Section(context.tr('درجات الحرارة والتبخر-نتح المرجعي', 'Temperature and reference ET0'), SizedBox(height: 200, child: _chart(context, wx))),
      Section(context.tr('آخر 7 أيام (بيانات نموذج)', 'Last 7 days (model data)'), Card(child: Column(children: [
        for (final d in wx.past.reversed)
          ListTile(dense: true, title: Text(_dayName(context, d.date)),
            subtitle: Text('${context.tr('مطر', 'Rain')} ${arDigits(d.rain.toStringAsFixed(1), ar)} ${context.tr('مم', 'mm')}  ·  ET0 ${arDigits(d.et0.toStringAsFixed(1), ar)}'),
            trailing: Text('${fmtTemp(context, d.tmax, s.settings)} / ${fmtTemp(context, d.tmin, s.settings)}')),
      ]))),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => WeatherHistory(loc: _loc!))),
        icon: const Icon(Icons.insights), label: Text(context.tr('سجل الطقس (60 يوما)', 'Weather history (60 days)'))),
      const SizedBox(height: 8),
      SwitchListTile(
        title: Text(context.tr('تنبيه طقس يومي صباحا', 'Daily weather alert in the morning')),
        subtitle: Text(context.tr('يفحص التطبيق عند فتحه ويجدول تذكيرا محليا.', 'Scheduled on this phone from the latest forecast you loaded.')),
        value: s.settings.notifWeather,
        onChanged: (v) async {
          s.settings.notifWeather = v;
          await s.saveSettings();
          if (v) {
            await Notifier.requestPermission();
            final al = wxInsights(wx, ar);
            final first = al.first;
            final tomorrow = DateTime.now().add(const Duration(days: 1));
            await Notifier.schedule(9001, 'AgriVision', '${first.$1}: ${first.$2}', DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 7, 30));
          } else {
            await Notifier.cancel(9001);
          }
        }),
    ];
  }

  String _dayName(BuildContext c, DateTime d) {
    const ar = ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
    const en = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${c.isAr ? ar[d.weekday - 1] : en[d.weekday - 1]}  ${arDigits('${d.day}/${d.month}', c.isAr)}';
  }

  Widget _chart(BuildContext context, WxBundle wx) {
    final d = wx.days;
    return LineChart(LineChartData(
      gridData: const FlGridData(show: true, drawVerticalLine: false),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, interval: 2, getTitlesWidget: (v, _) {
          final i = v.toInt();
          if (i < 0 || i >= d.length) return const SizedBox();
          return Text('${d[i].date.day}', style: const TextStyle(fontSize: 10));
        })),
      ),
      lineBarsData: [
        LineChartBarData(spots: [for (var i = 0; i < d.length; i++) FlSpot(i.toDouble(), d[i].tmax)], isCurved: true, color: AppColors.clay, dotData: const FlDotData(show: false)),
        LineChartBarData(spots: [for (var i = 0; i < d.length; i++) FlSpot(i.toDouble(), d[i].tmin)], isCurved: true, color: AppColors.info, dotData: const FlDotData(show: false)),
        LineChartBarData(spots: [for (var i = 0; i < d.length; i++) FlSpot(i.toDouble(), d[i].et0 * 4)], isCurved: true, color: AppColors.green, dashArray: [5, 4], dotData: const FlDotData(show: false)),
      ],
    ));
  }
}

class WeatherHistory extends StatelessWidget {
  final WxLocation loc;
  const WeatherHistory({super.key, required this.loc});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('سجل الطقس', 'Weather history'))),
      body: FutureBuilder<List<DayWx>>(
        future: WeatherService.history(loc.lat, loc.lon, 60),
        builder: (c, snap) {
          if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
          if (snap.hasError || snap.data == null) return Empty(Icons.cloud_off, c.tr('تعذر تحميل السجل', 'Could not load history'), c.tr('تحقق من الإنترنت', 'Check your internet'));
          final d = snap.data!;
          final rainTotal = d.fold<double>(0, (a, b) => a + b.rain);
          final etTotal = d.fold<double>(0, (a, b) => a + b.et0);
          return ListView(padding: Pad.page, children: [
            Banner2(c.tr('بيانات إعادة تحليل من Open-Meteo (نموذج) وليست قياسات محطة في حقلك. تتأخر بضعة أيام.', 'Reanalysis data from Open-Meteo (a model), not station measurements from your field. It lags by a few days.'), color: AppColors.info),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: Stat(Icons.water_drop, '${arDigits(rainTotal.toStringAsFixed(0), c.isAr)} ${c.tr('مم', 'mm')}', c.tr('إجمالي المطر', 'Total rain'), color: AppColors.info)),
              const SizedBox(width: 10),
              Expanded(child: Stat(Icons.thermostat, '${arDigits(etTotal.toStringAsFixed(0), c.isAr)} ${c.tr('مم', 'mm')}', c.tr('إجمالي ET0', 'Total ET0'), color: AppColors.clay)),
            ]),
            const SizedBox(height: 16),
            SizedBox(height: 220, child: BarChart(BarChartData(
              borderData: FlBorderData(show: false),
              gridData: const FlGridData(drawVerticalLine: false),
              titlesData: const FlTitlesData(topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)), rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)), bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false))),
              barGroups: [for (var i = 0; i < d.length; i++) BarChartGroupData(x: i, barRods: [BarChartRodData(toY: d[i].rain, color: AppColors.info, width: 3)])],
            ))),
            Text(c.tr('المطر اليومي (مم)', 'Daily rain (mm)'), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            SizedBox(height: 220, child: LineChart(LineChartData(
              borderData: FlBorderData(show: false),
              gridData: const FlGridData(drawVerticalLine: false),
              titlesData: const FlTitlesData(topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)), rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)), bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false))),
              lineBarsData: [LineChartBarData(spots: [for (var i = 0; i < d.length; i++) FlSpot(i.toDouble(), (d[i].tmax + d[i].tmin) / 2)], isCurved: true, color: AppColors.clay, dotData: const FlDotData(show: false))],
            ))),
            Text(c.tr('متوسط الحرارة اليومي (°م)', 'Daily mean temperature (°C)'), textAlign: TextAlign.center),
          ]);
        },
      ),
    );
  }
}
