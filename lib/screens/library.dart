import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/i18n.dart';
import '../core/store.dart';
import '../core/theme.dart';
import '../data/knowledge.dart';
import '../widgets/common.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});
  @override
  State<LibraryScreen> createState() => _LibState();
}

class _LibState extends State<LibraryScreen> {
  String _q = '';
  String _cat = 'all';
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final ar = context.isAr;
    return DefaultTabController(length: 3, child: Scaffold(
      appBar: AppBar(title: Text(context.tr('المكتبة', 'Library')), bottom: TabBar(tabs: [
        Tab(text: context.tr('المحاصيل', 'Crops')), Tab(text: context.tr('مقالات', 'Articles')), Tab(text: context.tr('محفوظات', 'Saved')),
      ])),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: TextField(decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: context.tr('بحث...', 'Search...')), onChanged: (v) => setState(() => _q = v.toLowerCase()))),
        Expanded(child: TabBarView(children: [_crops(context, s, ar), _articles(context, s, ar, false), _articles(context, s, ar, true)])),
      ]),
      floatingActionButton: Builder(builder: (c) => FloatingActionButton.extended(
        onPressed: () => Navigator.push(c, MaterialPageRoute(builder: (_) => const CustomCropForm())),
        icon: const Icon(Icons.add), label: Text(c.tr('محصول مخصص', 'Custom crop')))),
    ));
  }

  Widget _crops(BuildContext context, Store s, bool ar) {
    final all = Knowledge.allCrops(s);
    final cats = {'all', ...all.map((c) => c.cat)}.toList();
    final list = all.where((c) => (_cat == 'all' || c.cat == _cat) && (_q.isEmpty || c.name(ar).toLowerCase().contains(_q) || c.name(!ar).toLowerCase().contains(_q))).toList();
    return Column(children: [
      SizedBox(height: 42, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
        for (final c in cats) Padding(padding: const EdgeInsetsDirectional.only(end: 6), child: ChoiceChip(label: Text(c == 'all' ? context.tr('الكل', 'All') : c), selected: _cat == c, onSelected: (_) => setState(() => _cat = c))),
      ])),
      Expanded(child: ListView(children: [
        for (final c in list) ListTile(
          leading: CircleAvatar(backgroundColor: AppColors.green.withValues(alpha: 0.15), child: const Icon(Icons.eco, color: AppColors.green)),
          title: Text(c.name(ar)), subtitle: Text('${c.cat} · ${c.days} ${context.tr('يوم', 'days')}'),
          trailing: c.custom ? Pill(context.tr('مخصص', 'Custom'), AppColors.clay) : null,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CropProfile(crop: c)))),
      ])),
    ]);
  }

  Widget _articles(BuildContext context, Store s, bool ar, bool saved) {
    final list = Knowledge.articles.where((a) => (!saved || s.bookmarks.contains(a.id)) && (_q.isEmpty || a.title(ar).toLowerCase().contains(_q) || a.desc(ar).toLowerCase().contains(_q))).toList();
    if (list.isEmpty) return Empty(Icons.menu_book_outlined, context.tr('لا نتائج', 'Nothing here'), saved ? context.tr('احفظ مقالات لتجدها هنا', 'Bookmark articles to see them here') : '');
    return ListView(children: [
      for (final a in list) ListTile(
        title: Text(a.title(ar)), subtitle: Text(a.desc(ar), maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: Icon(s.bookmarks.contains(a.id) ? Icons.bookmark : Icons.bookmark_border),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ArticleScreen(article: a)))),
    ]);
  }
}

class CropProfile extends StatelessWidget {
  final CropInfo crop;
  const CropProfile({super.key, required this.crop});
  @override
  Widget build(BuildContext context) {
    final ar = context.isAr;
    Widget row(String l, String v) => v.isEmpty ? const SizedBox() : Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 120, child: Text(l, style: const TextStyle(fontWeight: FontWeight.w700))), Expanded(child: Text(v))]));
    return Scaffold(appBar: AppBar(title: Text(crop.name(ar))), body: ListView(padding: Pad.page, children: [
      if (crop.sci.isNotEmpty) Text(crop.sci, style: const TextStyle(fontStyle: FontStyle.italic)),
      row(context.tr('الفئة', 'Category'), crop.cat),
      row(context.tr('دورة النمو', 'Season length'), '${crop.days} ${context.tr('يوم', 'days')}'),
      row(context.tr('احتياج مائي', 'Water need'), '~${crop.waterMm} ${context.tr('مم/موسم (تقريبي)', 'mm/season (rough)')}'),
      row('Kc', '${crop.kcIni} / ${crop.kcMid} / ${crop.kcEnd}'),
      row(context.tr('المناخ', 'Climate'), crop.field('climate', ar)),
      row(context.tr('التربة', 'Soil'), crop.field('soil', ar)),
      row(context.tr('الشمس', 'Sun'), crop.field('sun', ar)),
      row(context.tr('أمراض شائعة', 'Common diseases'), crop.list('diseases', ar).join('، ')),
      row(context.tr('آفات شائعة', 'Common pests'), crop.list('pests', ar).join('، ')),
      row(context.tr('الحصاد', 'Harvest'), crop.field('harvest', ar)),
      const SizedBox(height: 8),
      EstimateNote(),
    ]));
  }
}

class ArticleScreen extends StatelessWidget {
  final Article article;
  const ArticleScreen({super.key, required this.article});
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final ar = context.isAr;
    if (!s.history.contains(article.id)) { s.history.insert(0, article.id); if (s.history.length > 30) s.history.removeLast(); s.saveLists(); }
    final rel = article.related.map(Knowledge.article).whereType<Article>().toList();
    return Scaffold(
      appBar: AppBar(title: Text(article.title(ar), style: const TextStyle(fontSize: 16)), actions: [
        IconButton(icon: Icon(s.bookmarks.contains(article.id) ? Icons.bookmark : Icons.bookmark_border), onPressed: () { s.bookmarks.contains(article.id) ? s.bookmarks.remove(article.id) : s.bookmarks.add(article.id); s.saveLists(); }),
      ]),
      body: ListView(padding: Pad.page, children: [
        Text(article.body(ar), style: const TextStyle(height: 1.7, fontSize: 15)),
        const SizedBox(height: 14),
        if (article.source.isNotEmpty) Text('${context.tr('المصدر', 'Source')}: ${article.source.replaceAll(RegExp(r'https?://\S+'), '').trim()}', style: const TextStyle(fontSize: 12)),
        if (RegExp(r'https?://\S+').hasMatch(article.source)) OutlinedButton.icon(onPressed: () => launchUrl(Uri.parse(RegExp(r'https?://\S+').firstMatch(article.source)!.group(0)!), mode: LaunchMode.externalApplication), icon: const Icon(Icons.open_in_new), label: Text(context.tr('افتح المصدر', 'Open source'))),
        if (article.updated.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text('${context.tr('آخر مراجعة', 'Last reviewed')}: ${article.updated}', style: const TextStyle(fontSize: 11))),
        if (rel.isNotEmpty) Section(context.tr('مقالات ذات صلة', 'Related'), Column(children: [for (final r in rel) ListTile(title: Text(r.title(ar)), onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ArticleScreen(article: r))))])),
      ]),
    );
  }
}

class CustomCropForm extends StatefulWidget {
  const CustomCropForm({super.key});
  @override
  State<CustomCropForm> createState() => _CCState();
}

class _CCState extends State<CustomCropForm> {
  final _n = TextEditingController(), _days = TextEditingController(text: '100'), _kc = TextEditingController(text: '1.0');
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.read(context);
    return Scaffold(appBar: AppBar(title: Text(context.tr('محصول مخصص', 'Custom crop'))), body: ListView(padding: Pad.page, children: [
      TextField(controller: _n, decoration: InputDecoration(labelText: context.tr('اسم المحصول', 'Crop name'))),
      const SizedBox(height: 10),
      TextField(controller: _days, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: context.tr('طول الموسم (يوم)', 'Season length (days)'))),
      const SizedBox(height: 10),
      TextField(controller: _kc, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Kc (mid-season)')),
      const SizedBox(height: 8),
      Text(context.tr('قيم Kc للمراحل الأخرى تُشتق منها. هذه قيم تقريبية من إدخالك.', 'Other-stage Kc values are derived from it. These are rough values from your input.'), style: const TextStyle(fontSize: 12)),
      const SizedBox(height: 16),
      FilledButton(onPressed: () async {
        final name = _n.text.trim();
        final kc = double.tryParse(_kc.text) ?? 1.0;
        final d = int.tryParse(_days.text) ?? 100;
        if (name.isEmpty) return;
        s.customCrops.add({'id': 'custom_${DateTime.now().millisecondsSinceEpoch}', 'ar': name, 'en': name, 'cat': 'Custom', 'kcIni': (kc * 0.45).clamp(0.2, 1.0), 'kcMid': kc, 'kcEnd': kc * 0.8, 'days': d, 'waterMm': (d * kc * 5).round(), 'stages': [(d * 0.2).round(), (d * 0.3).round(), (d * 0.3).round(), (d * 0.2).round()]});
        await s.saveCustomCrops();
        if (context.mounted) Navigator.pop(context);
      }, child: Text(context.tr('حفظ', 'Save'))),
    ]));
  }
}
