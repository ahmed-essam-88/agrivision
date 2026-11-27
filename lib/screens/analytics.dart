import 'dart:io';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../core/i18n.dart';
import '../core/store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});
  @override
  State<AnalyticsScreen> createState() => _AnState();
}

class _AnState extends State<AnalyticsScreen> {
  int _days = 30;

  Future<void> _pdf(Store s, bool ar) async {
    final from = DateTime.now().subtract(Duration(days: _days));
    final an = s.analyses.where((a) => a.date.isAfter(from)).toList();
    final irr = s.irrigations.where((a) => a.date.isAfter(from)).toList();
    final acts = s.activities.where((a) => a.date.isAfter(from)).toList();
    final doc = pw.Document();
    // PDF uses the default Latin font. Arabic text is not shaped by the default font,
    // so the report is written in English.
    doc.addPage(pw.MultiPage(build: (c) => [
      pw.Header(level: 0, text: 'AgriVision report - last $_days days'),
      pw.Text('Generated ${DateTime.now().toIso8601String().substring(0, 10)}. Estimates only. Plant analyses come from an image model with limited field accuracy and are not a diagnosis.'),
      pw.SizedBox(height: 10),
      pw.Text('Farms: ${s.farms.length}   Active crops: ${s.crops.where((e) => e.status == 'growing').length}'),
      pw.Text('Plant analyses: ${an.length}   Irrigation records: ${irr.length}   Activities: ${acts.length}'),
      pw.Text('Water applied (logged): ${irr.fold<double>(0, (a, b) => a + b.liters).round()} L'),
      pw.SizedBox(height: 10),
      pw.Header(level: 1, text: 'Plant analyses'),
      for (final a in an) pw.Bullet(text: '${a.date.toIso8601String().substring(0, 10)}  ${a.status}  ${a.topLabel}  ${(a.topConf * 100).round()}%'),
      pw.Header(level: 1, text: 'Irrigation'),
      for (final r in irr) pw.Bullet(text: '${r.date.toIso8601String().substring(0, 10)}  ${r.mm.round()} mm  ${r.liters.round()} L'),
      pw.Header(level: 1, text: 'Activities'),
      for (final a in acts) pw.Bullet(text: '${a.date.toIso8601String().substring(0, 10)}  ${a.type}  ${a.note}'),
    ]));
    final dir = await getTemporaryDirectory();
    final f = File('${dir.path}/agrivision_report_$_days.pdf');
    await f.writeAsBytes(await doc.save());
    await Share.shareXFiles([XFile(f.path)], text: 'AgriVision report');
  }

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final ar = context.isAr;
    final from = DateTime.now().subtract(Duration(days: _days));
    final an = s.analyses.where((a) => a.date.isAfter(from) && a.status != 'rejected').toList();
    final counts = <String, int>{};
    for (final a in an) {
      final k = a.status == 'uncertain' ? context.tr('غير مؤكد', 'Uncertain') : (a.topLabel.contains('healthy') ? context.tr('سليم', 'Healthy') : context.tr('مرض محتمل', 'Possible disease'));
      counts[k] = (counts[k] ?? 0) + 1;
    }
    final irr = s.irrigations.where((r) => r.date.isAfter(from)).toList();
    final byWeek = <int, double>{};
    for (final r in irr) { final w = DateTime.now().difference(r.date).inDays ~/ 7; byWeek[w] = (byWeek[w] ?? 0) + r.liters; }
    final colors = [AppColors.green, AppColors.danger, AppColors.warn];
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('التحليلات والتقارير', 'Analytics and reports'))),
      body: ListView(padding: Pad.page, children: [
        SegmentedButton<int>(segments: [ButtonSegment(value: 7, label: Text(context.tr('أسبوع', 'Week'))), ButtonSegment(value: 30, label: Text(context.tr('شهر', 'Month'))), ButtonSegment(value: 120, label: Text(context.tr('موسم', 'Season')))], selected: {_days}, onSelectionChanged: (v) => setState(() => _days = v.first)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: Stat(Icons.biotech, arDigits('${an.length}', ar), context.tr('فحوصات نباتية', 'Plant checks'))),
          const SizedBox(width: 10),
          Expanded(child: Stat(Icons.water_drop, arDigits('${(irr.fold<double>(0, (a, b) => a + b.liters) / 1000).toStringAsFixed(1)}', ar), context.tr('م³ ري مسجل', 'm³ irrigation logged'), color: AppColors.info)),
        ]),
        Section(context.tr('نتائج الفحوصات', 'Check results'), counts.isEmpty ? Text(context.tr('لا بيانات في هذه الفترة', 'No data in this period')) : SizedBox(height: 180, child: PieChart(PieChartData(sections: [
          for (var i = 0; i < counts.length; i++) PieChartSectionData(value: counts.values.elementAt(i).toDouble(), title: '${counts.keys.elementAt(i)}\n${counts.values.elementAt(i)}', color: colors[i % 3], radius: 70, titleStyle: const TextStyle(color: Colors.white, fontSize: 11)),
        ])))),
        Section(context.tr('الري الأسبوعي (لتر)', 'Weekly irrigation (L)'), byWeek.isEmpty ? Text(context.tr('لا سجلات ري', 'No irrigation records')) : SizedBox(height: 180, child: BarChart(BarChartData(
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, _) => Text('-${v.toInt()}w', style: const TextStyle(fontSize: 10))))),
          barGroups: [for (final e in byWeek.entries) BarChartGroupData(x: e.key, barRods: [BarChartRodData(toY: e.value, color: AppColors.info, width: 14)])],
        )))),
        Text(context.tr('الرسوم تعتمد على ما سجلته أنت فقط. التقرير PDF يُكتب بالإنجليزية.', 'Charts use only what you logged. The PDF report is written in English.'), style: const TextStyle(fontSize: 11)),
        const SizedBox(height: 10),
        FilledButton.icon(onPressed: () => _pdf(s, ar), icon: const Icon(Icons.picture_as_pdf), label: Text(context.tr('إنشاء تقرير PDF ومشاركته', 'Create and share PDF report'))),
      ]),
    );
  }
}
