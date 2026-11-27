import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/i18n.dart';
import '../data/knowledge.dart';
import '../widgets/common.dart';
import '../core/theme.dart';
import 'doctor.dart' show conditionName;

class ModelInfoScreen extends StatelessWidget {
  const ModelInfoScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final m = Knowledge.modelCard;
    final t = Map<String, dynamic>.from(m['test']);
    final rw = Map<String, dynamic>.from(m['realWorld']);
    String pct(num v) => arDigits('${(v * 100).toStringAsFixed(2)}%', context.isAr);
    final per = List<Map<String, dynamic>>.from((m['perClass'] as List).map((e) => Map<String, dynamic>.from(e)));
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('النموذج والحدود', 'Model and limits'))),
      body: ListView(padding: Pad.page, children: [
        Banner2(context.tr('هذه الأرقام نشرها كاتب النموذج. لم ندرب النموذج ولم نعد الاختبار بأنفسنا.', 'These numbers were published by the model author. AgriVision did not train the model and did not re-run the evaluation.'), color: AppColors.info),
        Section(context.tr('المصدر', 'Origin'), Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(m['model']),
          const SizedBox(height: 6),
          Text('${context.tr('الترخيص', 'License')}: ${m['license']}  ·  ${context.tr('الأساس', 'Base')}: ${m['base']}'),
          Text('${context.tr('البيانات', 'Dataset')}: ${m['dataset']}'),
          const SizedBox(height: 6),
          Text(m['converted'], style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            ActionChip(label: Text(context.tr('صفحة النموذج', 'Model page')), onPressed: () => launchUrl(Uri.parse(m['url']), mode: LaunchMode.externalApplication)),
            ActionChip(label: Text('PlantVillage'), onPressed: () => launchUrl(Uri.parse(m['dataset_url']), mode: LaunchMode.externalApplication)),
          ]),
        ])))),
        Section(context.tr('نتائج اختبار المختبر (PlantVillage)', 'Lab test results (PlantVillage)'), Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(children: [
          _row(context.tr('الدقة', 'Accuracy'), pct(t['accuracy'])),
          _row('Macro precision', pct(t['macroPrecision'])),
          _row('Macro recall', pct(t['macroRecall'])),
          _row('Macro F1', pct(t['macroF1'])),
          _row('Top-3', pct(t['top3'])),
          _row(context.tr('صور الاختبار', 'Test images'), arDigits('${t['images']}', context.isAr)),
          const SizedBox(height: 6),
          Text(context.tr('الاختبار على جزء منفصل من نفس مجموعة المختبر، لذلك لا يمثل صور الحقول.', 'Tested on a held-out part of the same lab dataset, so it does not represent field photos.'), style: const TextStyle(fontSize: 12)),
        ])))),
        Section(context.tr('الواقع: صور حقل حقيقية', 'Reality check: real field photos'), Card(color: AppColors.danger.withValues(alpha: 0.08), child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _row(context.tr('أول نتيجة صحيحة', 'Top-1 correct'), '${arDigits('${(rw['top1'] * 100).round()}', context.isAr)}%  (4/25)'),
          _row('Top-3', '${arDigits('${(rw['top3'] * 100).round()}', context.isAr)}%  (8/25)'),
          _row(context.tr('إجابات واثقة', 'Confident answers'), '9, ${context.tr('الصحيح منها', 'correct')} 4'),
          const SizedBox(height: 6),
          Text(rw['source'], style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 6),
          Text(context.tr('عينة صغيرة جدا (25 صورة) فالرقم تقريبي، لكنه يوضح أن الأداء في الحقل أضعف بكثير من المختبر.', 'A very small sample (25 images), so the number is rough, but it shows performance in the field is far below the lab.'), style: const TextStyle(fontSize: 12)),
        ])))),
        Section(context.tr('حدود التطبيق', 'App limits'), Card(child: Padding(padding: const EdgeInsets.all(14), child: Text(context.tr(
            '• 14 محصولا و38 فئة فقط. لا يغطي القمح والأرز والقطن والبصل وغيرها.\n• يحتاج صورة ورقة واحدة واضحة. صور الحقل الواسعة أو الثمار لا تناسبه.\n• قد يخلط بين أمراض متشابهة، ولا يعرف نقص العناصر أو الملوحة أو أضرار الرياح.\n• لا يميز الأمراض التي لم يتدرب عليها، وسيعطي أقرب فئة معروفة.\n• التطبيق لا يعطي مبيدات أو جرعات.',
            '• Only 14 crops and 38 classes. It does not cover wheat, rice, cotton, onion and others.\n• Needs one clear leaf. Wide field photos or fruit do not suit it.\n• It can confuse similar diseases and does not know nutrient deficiency, salinity or wind damage.\n• It cannot flag diseases it was not trained on; it picks the closest known class.\n• The app does not give pesticides or doses.'), style: const TextStyle(height: 1.6))))),
        Section(context.tr('الفئات المدعومة وأداء كل فئة', 'Supported classes and per-class scores'), Card(child: Column(children: [
          for (final r in per)
            ListTile(
              dense: true,
              title: Text(conditionName(r['c'], context.isAr), style: const TextStyle(fontSize: 13)),
              subtitle: Text('P ${pct(r['p'])}  R ${pct(r['r'])}  F1 ${pct(r['f1'])}  n=${r['n']}', style: const TextStyle(fontSize: 11)),
            ),
        ]))),
        Section(context.tr('مصفوفة الالتباس (من كاتب النموذج)', 'Confusion matrix (from the model author)'),
            ClipRRect(borderRadius: BorderRadius.circular(12), child: InteractiveViewer(child: Image.asset('assets/ml/confusion_matrix.png')))),
      ]),
    );
  }

  Widget _row(String a, String b) => Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(children: [Expanded(child: Text(a)), Text(b, style: const TextStyle(fontWeight: FontWeight.w700))]));
}
