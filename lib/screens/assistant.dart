import 'package:flutter/material.dart';
import '../core/i18n.dart';
import '../core/theme.dart';
import '../data/knowledge.dart';
import '../core/store.dart';
import '../widgets/common.dart';

class Reply {
  final String text;
  final List<String> sources;
  Reply(this.text, this.sources);
}

String _norm(String s) => s.toLowerCase().replaceAll(RegExp(r'[\u064B-\u0652]'), '').replaceAll('أ', 'ا').replaceAll('إ', 'ا').replaceAll('ة', 'ه').replaceAll('ى', 'ي');

/// Rule-based retrieval over the bundled knowledge. Not a language model.
Reply answer(String q, Store s, bool ar) {
  final n = _norm(q);
  final words = n.split(RegExp(r'[\s\?\؟\.,،]+')).where((w) => w.length > 2).toList();
  final crops = Knowledge.allCrops(s);
  CropInfo? crop;
  for (final c in crops) {
    if (n.contains(_norm(c.name(true))) || n.contains(_norm(c.name(false)))) { crop = c; break; }
  }
  final out = StringBuffer();
  final src = <String>[];
  if (crop != null) {
    final wantsWater = RegExp(r'ري|سقي|مياه|water|irrigat').hasMatch(n);
    if (wantsWater) {
      out.writeln(ar ? '${crop.name(true)}: احتياج مائي تقريبي ${crop.waterMm} مم للموسم، وKc بين ${crop.kcIni} و${crop.kcMid}. استخدم مخطط الري لتقدير يومي حسب طقس مزرعتك.' : '${crop.name(false)}: roughly ${crop.waterMm} mm per season, Kc from ${crop.kcIni} to ${crop.kcMid}. Use the irrigation planner for a daily estimate from your farm weather.');
      src.add(ar ? 'ملف المحصول (قيم Kc من FAO-56)' : 'Crop profile (Kc values from FAO-56)');
    } else {
      out.writeln('${crop.name(ar)} · ${crop.cat}');
      for (final k in ['climate', 'soil', 'sun', 'diseases', 'pests', 'harvest']) {
        final v = (k == 'diseases' || k == 'pests') ? crop.list(k, ar).join(', ') : crop.field(k, ar);
        if (v.isNotEmpty) out.writeln('- $v');
      }
      src.add(ar ? 'ملف المحصول' : 'Crop profile');
    }
  }
  // diseases
  for (final e in Knowledge.diseases.entries) {
    final d = e.value as Map;
    final names = [_norm('${d['ar']}'), _norm('${d['en']}')];
    if (names.any((x) => x.length > 3 && n.contains(x)) || words.any((w) => w.length > 4 && names.any((x) => x.contains(w)))) {
      final m = d;
      out.writeln('\n${m[ar ? 'ar' : 'en']}');
      out.writeln(((m['symptoms'] as Map)[ar ? 'ar' : 'en']).toString());
      final steps = m['steps'];
      if (steps is Map && steps[ar ? 'ar' : 'en'] != null) out.writeln('${ar ? 'ماذا تفعل' : 'What to do'}: ${steps[ar ? 'ar' : 'en']}');
      src.add(ar ? 'قاعدة الأمراض داخل التطبيق' : 'In-app disease guide');
      break;
    }
  }
  // articles
  final scored = <MapEntry<Article, int>>[];
  for (final a in Knowledge.articles) {
    final hay = _norm('${a.title(true)} ${a.title(false)} ${a.desc(true)} ${a.desc(false)}');
    var sc = 0;
    for (final w in words) { if (hay.contains(w)) sc++; }
    if (sc > 0) scored.add(MapEntry(a, sc));
  }
  scored.sort((a, b) => b.value.compareTo(a.value));
  if (scored.isNotEmpty) {
    final a = scored.first.key;
    if (out.isEmpty) out.writeln(a.desc(ar));
    src.add(a.title(ar));
    if (a.source.isNotEmpty) src.add(a.source);
  }
  if (out.isEmpty) {
    return Reply(ar ? 'لم أجد إجابة موثوقة في المعلومات المخزنة داخل التطبيق. جرب كلمات أبسط مثل اسم المحصول أو المرض، أو اسأل مرشدا زراعيا.' : 'I could not find a reliable answer in the information stored in the app. Try simpler words such as a crop or disease name, or ask an agricultural extension officer.', []);
  }
  if (RegExp(r'مبيد|جرعه|جرعة|تركيز|pesticide|dose|spray').hasMatch(n)) {
    out.writeln(ar ? '\nلا يقدم التطبيق أسماء مبيدات أو جرعات. استشر مرشدا زراعيا مرخصا.' : '\nThe app does not give pesticide products or doses. Ask a licensed agricultural adviser.');
  }
  return Reply(out.toString().trim(), src.toSet().toList());
}

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});
  @override
  State<AssistantScreen> createState() => _AsState();
}

class _AsState extends State<AssistantScreen> {
  final _c = TextEditingController();
  final _msgs = <(bool, String, List<String>)>[];
  void _send(String t) {
    if (t.trim().isEmpty) return;
    final s = StoreScope.read(context);
    final r = answer(t, s, context.isAr);
    setState(() { _msgs.add((true, t, [])); _msgs.add((false, r.text, r.sources)); _c.clear(); });
  }

  @override
  Widget build(BuildContext context) {
    final sugg = [context.tr('كيف أروي الطماطم؟', 'How do I water tomato?'), context.tr('أعراض اللفحة المتأخرة', 'Late blight symptoms'), context.tr('متى أزرع البطاطس؟', 'When to plant potato?')];
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('المساعد الزراعي', 'Farm assistant'))),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: Banner2(context.tr('هذا مساعد بقواعد وبحث في معلومات التطبيق، وليس ذكاء اصطناعيا سحابيا. قد يخطئ. لا يعطي جرعات مبيدات.', 'This is a rule-based search over the app\'s own information, not a cloud AI. It can be wrong. It gives no pesticide doses.'), color: AppColors.info)),
        Expanded(child: _msgs.isEmpty
            ? ListView(padding: Pad.page, children: [for (final q in sugg) ActionChip(label: Text(q), onPressed: () => _send(q))])
            : ListView(padding: Pad.page, children: [
                for (final m in _msgs) Align(
                  alignment: m.$1 ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4), padding: const EdgeInsets.all(12), constraints: const BoxConstraints(maxWidth: 320),
                    decoration: BoxDecoration(color: m.$1 ? AppColors.green : Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16), border: m.$1 ? null : Border.all(color: Theme.of(context).dividerColor)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      SelectableText(m.$2, style: TextStyle(color: m.$1 ? Colors.white : null)),
                      if (m.$3.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text('${context.tr('المصادر', 'Sources')}: ${m.$3.join(' · ')}', style: const TextStyle(fontSize: 11))),
                    ]),
                  )),
              ])),
        SafeArea(child: Padding(padding: const EdgeInsets.all(10), child: Row(children: [
          Expanded(child: TextField(controller: _c, onSubmitted: _send, decoration: InputDecoration(hintText: context.tr('اسأل عن محصول أو مرض...', 'Ask about a crop or disease...')))),
          IconButton.filled(onPressed: () => _send(_c.text), icon: const Icon(Icons.send)),
        ]))),
      ]),
    );
  }
}
