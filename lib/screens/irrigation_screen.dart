import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../core/i18n.dart';
import '../core/models.dart';
import '../core/store.dart';
import '../core/theme.dart';
import '../data/knowledge.dart';
import '../services/irrigation.dart';
import '../services/notifications.dart';
import '../services/weather.dart';
import '../widgets/common.dart';

class IrrigationScreen extends StatefulWidget {
  const IrrigationScreen({super.key});
  @override
  State<IrrigationScreen> createState() => _IrrState();
}

class _IrrState extends State<IrrigationScreen> {
  String? _fcId;
  WxBundle? _wx;
  String? _err;
  double _eff = 0;
  double? _raw;

  Future<void> _load(Farm f) async {
    setState(() { _wx = null; _err = null; });
    try {
      final w = await WeatherService.fetch(StoreScope.read(context), f.lat, f.lon);
      if (mounted) setState(() => _wx = w);
    } catch (_) {
      if (mounted) setState(() => _err = context.tr('تعذر تحميل الطقس', 'Could not load weather'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final ar = context.isAr;
    final growing = s.crops.where((c) => c.status == 'growing').toList();
    FarmCrop? fc;
    for (final c in growing) { if (c.id == _fcId) fc = c; }
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('مخطط الري', 'Irrigation planner'))),
      body: growing.isEmpty
          ? Empty(Icons.water_drop_outlined, context.tr('لا توجد محاصيل', 'No crops yet'), context.tr('أضف مزرعة ومحصولا أولا', 'Add a farm and a crop first'))
          : ListView(padding: Pad.page, children: [
              Banner2(context.tr('الخطة تقدير مبني على معادلة FAO-56 المبسطة (ETc = ET0 × Kc). ليست قياس رطوبة حقيقيا. افحص التربة بنفسك.', 'The plan is an estimate from simplified FAO-56 (ETc = ET0 x Kc). It is not a real soil-moisture reading. Check the soil yourself.')),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _fcId,
                decoration: InputDecoration(labelText: context.tr('المحصول', 'Crop')),
                items: [for (final c in growing) DropdownMenuItem(value: c.id, child: Text('${c.label} · ${s.farmById(c.farmId)?.name ?? ''}'))],
                onChanged: (v) {
                  setState(() => _fcId = v);
                  final c = growing.firstWhere((e) => e.id == v);
                  final f = s.farmById(c.farmId);
                  if (f != null) _load(f);
                },
              ),
              if (fc != null) ..._plan(context, s, fc, ar),
            ]),
    );
  }

  List<Widget> _plan(BuildContext context, Store s, FarmCrop fc, bool ar) {
    final farm = s.farmById(fc.farmId);
    final crop = Knowledge.crop(s, fc.cropId);
    if (farm == null || crop == null) return [const SizedBox()];
    if (_wx == null) return [Padding(padding: const EdgeInsets.all(30), child: Center(child: _err != null ? Text(_err!) : const CircularProgressIndicator()))];
    final p = IrrigationEngine.plan(crop: crop, fc: fc, farm: farm, wx: _wx!, efficiencyOverride: _eff, rawOverride: _raw);
    final soilRaw = _raw ?? soilProfiles[farm.soil]?.raw ?? 35;
    return [
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: Stat(Icons.grass, fmtNum(context, p.kcToday, 2), context.tr('معامل المحصول Kc', 'Crop coefficient Kc'))),
        const SizedBox(width: 10),
        Expanded(child: Stat(Icons.water_drop, '${fmtNum(context, p.sevenDayGross, 0)} ${context.tr('مم', 'mm')}', context.tr('ري 7 أيام (إجمالي)', '7-day gross irrigation'), color: AppColors.info)),
      ]),
      const SizedBox(height: 6),
      Text('${context.tr('المرحلة', 'Stage')}: ${crop.stageName(p.ageDays, ar)} · ${context.tr('عمر المحصول', 'Age')} ${arDigits('${p.ageDays}', ar)} ${context.tr('يوم', 'days')}'),
      Text('${context.tr('حجم المياه التقديري', 'Estimated water volume')}: ${fmtNum(context, p.sevenDayLiters / 1000, 1)} m³ (${fmtNum(context, p.sevenDayLiters, 0)} ${context.tr('لتر', 'L')})'),
      Section(context.tr('الأيام السبعة القادمة', 'Next 7 days'), Card(child: Column(children: [
        for (final d in p.days)
          ListTile(dense: true,
            leading: Icon(d.irrigate ? Icons.water_drop : Icons.check_circle_outline, color: d.irrigate ? AppColors.info : AppColors.green),
            title: Text('${d.date.day}/${d.date.month}  ·  ETc ${fmtNum(context, d.etc)} ${context.tr('مم', 'mm')}'),
            subtitle: Text('${context.tr('مطر فعال', 'Effective rain')} ${fmtNum(context, d.rain)} ${context.tr('مم', 'mm')}  ·  ${context.tr('استنزاف', 'Depletion')} ${fmtNum(context, d.depletion, 0)}'),
            trailing: d.irrigate ? Pill('${context.tr('اسق', 'Irrigate')} ${fmtNum(context, d.gross, 0)} ${context.tr('مم', 'mm')}', AppColors.info) : Pill(context.tr('لا ري', 'Skip'), AppColors.green)),
      ]))),
      SizedBox(height: 160, child: BarChart(BarChartData(
        borderData: FlBorderData(show: false), gridData: const FlGridData(drawVerticalLine: false),
        titlesData: FlTitlesData(topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, _) => Text('${p.days[v.toInt()].date.day}', style: const TextStyle(fontSize: 10))))),
        barGroups: [for (var i = 0; i < p.days.length; i++) BarChartGroupData(x: i, barRods: [
          BarChartRodData(toY: p.days[i].etc, color: AppColors.clay, width: 8),
          BarChartRodData(toY: p.days[i].rain, color: AppColors.info, width: 8)])],
      ))),
      Text(context.tr('بني = احتياج المحصول ETc، أزرق = مطر فعال (مم)', 'Brown = crop demand ETc, blue = effective rain (mm)'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)),
      Section(context.tr('عدّل الافتراضات', 'Adjust assumptions'), Column(children: [
        Text('${context.tr('كفاءة الري', 'Irrigation efficiency')}: ${_eff == 0 ? context.tr('حسب النظام', 'by system') : '${(_eff * 100).round()}%'}'),
        Slider(value: _eff == 0 ? (irrigationEfficiency[farm.irrigation] ?? 0.7) : _eff, min: 0.4, max: 0.95, onChanged: (v) => setState(() => _eff = v)),
        Text('${context.tr('الماء المتاح بسهولة في التربة', 'Readily available soil water')}: ${soilRaw.round()} ${context.tr('مم', 'mm')}'),
        Slider(value: soilRaw.clamp(10, 70), min: 10, max: 70, onChanged: (v) => setState(() => _raw = v)),
        Text('${context.tr('تقديرك لرطوبة التربة الآن', 'Your own soil moisture guess now')}: ${fc.manualMoisture == null ? context.tr('غير محدد', 'not set') : '${fc.manualMoisture!.round()}%'}'),
        Slider(value: (fc.manualMoisture ?? 50).clamp(0, 100), min: 0, max: 100, divisions: 20, onChanged: (v) async { fc.manualMoisture = v; await s.saveCrops(); }),
      ])),
      FilledButton.icon(
        onPressed: () async {
          final mm = p.days.firstWhere((d) => d.irrigate, orElse: () => p.days.first);
          final rec = IrrigationRecord(farmCropId: fc.id, mm: mm.net, liters: mm.net * farm.areaM2, source: 'plan');
          s.irrigations.add(rec);
          fc.lastIrrigation = DateTime.now();
          fc.manualMoisture = null;
          await s.saveIrrigations();
          await s.saveCrops();
          if (context.mounted) snack(context, context.tr('تم تسجيل الري', 'Irrigation logged'));
        },
        icon: const Icon(Icons.add_task), label: Text(context.tr('سجّل أنني رويت اليوم', 'Log that I irrigated today'))),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () async {
          final next = p.days.where((d) => d.irrigate).toList();
          if (next.isEmpty) { snack(context, context.tr('لا ري مطلوب خلال 7 أيام', 'No irrigation needed in 7 days')); return; }
          await Notifier.requestPermission();
          final d = next.first.date;
          final ok = await Notifier.schedule(7000 + fc.id.hashCode % 900, 'AgriVision', '${context.tr('موعد ري', 'Irrigation due')}: ${fc.label}', DateTime(d.year, d.month, d.day, 6, 30));
          if (context.mounted) snack(context, ok ? context.tr('تم ضبط التذكير', 'Reminder set') : context.tr('تعذر ضبط التذكير (الإذن؟)', 'Could not set reminder (permission?)'));
        },
        icon: const Icon(Icons.alarm), label: Text(context.tr('ذكّرني بموعد الري القادم', 'Remind me of the next irrigation'))),
      Section(context.tr('سجل الري', 'Irrigation log'), Column(children: [
        for (final r in s.irrigations.where((r) => r.farmCropId == fc.id).toList().reversed.take(10))
          ListTile(dense: true, leading: const Icon(Icons.water_drop_outlined), title: Text('${fmtNum(context, r.mm, 0)} ${context.tr('مم', 'mm')} · ${fmtNum(context, r.liters, 0)} ${context.tr('لتر', 'L')}'), subtitle: Text(fmtDate(context, r.date))),
        if (!s.irrigations.any((r) => r.farmCropId == fc.id)) Text(context.tr('لا سجلات بعد', 'No records yet')),
      ])),
    ];
  }
}
