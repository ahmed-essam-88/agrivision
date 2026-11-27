import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../core/i18n.dart';
import '../core/models.dart';
import '../core/store.dart';
import '../core/theme.dart';
import '../data/knowledge.dart';
import '../services/classifier.dart';
import '../widgets/common.dart';
import 'model_info.dart';

const plantParts = {
  'leaf': ['ورقة', 'Leaf'], 'fruit': ['ثمرة', 'Fruit'], 'stem': ['ساق', 'Stem'], 'whole': ['النبات كاملا', 'Whole plant'],
};

Future<String> saveImageCopy(String src, {int? rotate}) async {
  final dir = await getApplicationDocumentsDirectory();
  final folder = Directory('${dir.path}/photos')..createSync(recursive: true);
  final out = '${folder.path}/${newId()}.jpg';
  final bytes = await File(src).readAsBytes();
  var im = img.decodeImage(bytes);
  if (im == null) { await File(src).copy(out); return out; }
  im = img.bakeOrientation(im);
  if (im.width > 1600 || im.height > 1600) {
    im = img.copyResize(im, width: im.width >= im.height ? 1600 : null, height: im.height > im.width ? 1600 : null);
  }
  if (rotate != null && rotate != 0) im = img.copyRotate(im, angle: rotate);
  await File(out).writeAsBytes(img.encodeJpg(im, quality: 88));
  return out;
}

class DoctorScreen extends StatefulWidget {
  final String? presetFarmCropId;
  const DoctorScreen({super.key, this.presetFarmCropId});
  @override
  State<DoctorScreen> createState() => _DoctorState();
}

class _DoctorState extends State<DoctorScreen> {
  String? _path;
  int _rot = 0;
  double _zoom = 1.0; // 1 = full image, up to 2 = centre crop
  String _part = 'leaf';
  String _hint = '';
  String? _fcId;
  bool _busy = false;

  @override
  void initState() { super.initState(); _fcId = widget.presetFarmCropId; }

  Future<void> _pick(ImageSource src) async {
    try {
      final x = await ImagePicker().pickImage(source: src, maxWidth: 2400, imageQuality: 92);
      if (x == null) return;
      setState(() { _path = x.path; _rot = 0; _zoom = 1.0; });
    } catch (_) {
      if (mounted) snack(context, context.tr('تعذر فتح الكاميرا أو المعرض. تحقق من الصلاحيات.', 'Could not open camera or gallery. Check permissions.'));
    }
  }

  Future<String> _prepareFinal() async {
    // Apply rotation and centre-crop zoom, then save a working copy.
    final bytes = await File(_path!).readAsBytes();
    var im = img.decodeImage(bytes)!;
    im = img.bakeOrientation(im);
    if (_rot != 0) im = img.copyRotate(im, angle: _rot);
    if (_zoom > 1.01) {
      final cw = (im.width / _zoom).round(), ch = (im.height / _zoom).round();
      im = img.copyCrop(im, x: (im.width - cw) ~/ 2, y: (im.height - ch) ~/ 2, width: cw, height: ch);
    }
    if (im.width > 1600 || im.height > 1600) {
      im = img.copyResize(im, width: im.width >= im.height ? 1600 : null, height: im.height > im.width ? 1600 : null);
    }
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/photos')..createSync(recursive: true);
    final out = '${folder.path}/${newId()}.jpg';
    await File(out).writeAsBytes(img.encodeJpg(im, quality: 88));
    return out;
  }

  Future<void> _analyze() async {
    if (_path == null) return;
    setState(() => _busy = true);
    try {
      final saved = await _prepareFinal();
      final check = await PlantClassifier.check(saved);
      if (!mounted) return;
      var proceed = true;
      final issues = check.issues;
      if (issues.isNotEmpty) {
        proceed = await _issuesDialog(issues);
      }
      if (!proceed) {
        try { File(saved).deleteSync(); } catch (_) {}
        return;
      }
      if (!check.decoded) return;
      final res = await PlantClassifier.classify(check);
      final top = res.top.first;
      final status = top.conf >= 0.5 ? 'ok' : 'uncertain';
      final s = StoreScope.read(context);
      final a = Analysis(
        farmCropId: _fcId, imagePath: saved,
        status: issues.contains('noplant') ? 'uncertain' : status,
        topLabel: top.label, topConf: top.conf,
        top3: res.top.map((p) => [p.label, p.conf]).toList(),
        plantPart: _part, speciesHint: _hint,
      );
      s.analyses.insert(0, a);
      await s.saveAnalyses();
      if (!mounted) return;
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => ResultScreen(analysisId: a.id, issues: issues)));
    } catch (e) {
      if (mounted) snack(context, context.tr('تعذر تحليل الصورة. جرب صورة أخرى.', 'Could not analyse the photo. Try another one.'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _issuesDialog(List<String> issues) async {
    String m(String k) => switch (k) {
          'unreadable' => context.tr('تعذرت قراءة الصورة.', 'The image could not be read.'),
          'small' => context.tr('الصورة صغيرة جدا.', 'The image is too small.'),
          'blurry' => context.tr('الصورة غير واضحة (مهزوزة أو خارج التركيز).', 'The image looks blurry.'),
          'dark' => context.tr('الصورة مظلمة جدا.', 'The image is too dark.'),
          'bright' => context.tr('الصورة ساطعة جدا.', 'The image is too bright.'),
          'noplant' => context.tr('لم يظهر نبات واضح في الصورة.', 'No clear plant is visible in the image.'),
          _ => k,
        };
    final cont = issues.contains('unreadable') ? false : null;
    if (cont == false) {
      await showDialog(context: context, builder: (c) => AlertDialog(
        title: Text(c.tr('أعد التصوير', 'Please retake')),
        content: Text(issues.map(m).join('\n')),
        actions: [FilledButton(onPressed: () => Navigator.pop(c), child: Text(c.tr('حسنا', 'OK')))]));
      return false;
    }
    final r = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: Text(c.tr('الصورة قد لا تصلح للتحليل', 'This photo may not work well')),
      content: Text('${issues.map(m).join('\n')}\n\n${c.tr('يفضل إعادة التصوير في ضوء النهار مع ورقة واحدة واضحة.', 'Retaking it in daylight with one clear leaf is better.')}'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, true), child: Text(c.tr('تحليل رغم ذلك', 'Analyse anyway'))),
        FilledButton(onPressed: () => Navigator.pop(c, false), child: Text(c.tr('إعادة التصوير', 'Retake'))),
      ]));
    return r ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final supported = cropNames.entries.toList();
    final growing = s.crops.where((c) => c.status == 'growing').toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('طبيب النبات', 'AI Plant Doctor')),
        actions: [
          IconButton(
            tooltip: context.tr('السجل', 'History'),
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
          ),
          IconButton(
            tooltip: context.tr('عن النموذج', 'About the model'),
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ModelInfoScreen())),
          ),
        ],
      ),
      body: ListView(padding: Pad.page, children: [
        Banner2(context.tr('يتعرف النموذج على 14 محصولا فقط (مثل الطماطم والبطاطس والذرة والعنب). على صور الحقل الحقيقية دقته أقل بكثير من المختبر. النتيجة اقتراح وليست تشخيصا.',
            'The model knows 14 crops only (such as tomato, potato, maize, grape). On real field photos it is much less accurate than in the lab. A result is a suggestion, not a diagnosis.')),
        const SizedBox(height: 12),
        if (_path == null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                const Icon(Icons.add_a_photo_outlined, size: 56, color: AppColors.green),
                const SizedBox(height: 10),
                Text(context.tr('صور ورقة واحدة في ضوء النهار', 'Photograph one leaf in daylight'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 4),
                Text(context.tr('ضع الورقة تملأ الإطار بخلفية بسيطة', 'Fill the frame with the leaf on a plain background'), style: TextStyle(color: Theme.of(context).hintColor)),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: FilledButton.icon(onPressed: () => _pick(ImageSource.camera), icon: const Icon(Icons.photo_camera), label: Text(context.tr('الكاميرا', 'Camera')))),
                  const SizedBox(width: 10),
                  Expanded(child: OutlinedButton.icon(onPressed: () => _pick(ImageSource.gallery), icon: const Icon(Icons.photo_library), label: Text(context.tr('المعرض', 'Gallery')))),
                ]),
              ]),
            ),
          )
        else ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                color: Colors.black12,
                child: ClipRect(
                  child: RotatedBox(
                    quarterTurns: (_rot ~/ 90) % 4,
                    child: Transform.scale(scale: _zoom, child: Image.file(File(_path!), fit: BoxFit.contain)),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(children: [
            IconButton(onPressed: () => setState(() => _rot = (_rot + 270) % 360), icon: const Icon(Icons.rotate_left)),
            IconButton(onPressed: () => setState(() => _rot = (_rot + 90) % 360), icon: const Icon(Icons.rotate_right)),
            const Icon(Icons.crop, size: 20),
            Expanded(child: Slider(value: _zoom, min: 1, max: 2.5, onChanged: (v) => setState(() => _zoom = v))),
            IconButton(onPressed: () => setState(() { _path = null; }), icon: const Icon(Icons.delete_outline)),
          ]),
          Text(context.tr('القص: يقص من المنتصف عند التحليل.', 'Crop: centre crop applied on analysis.'), style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
        ],
        Section(context.tr('النبات المصور (اختياري)', 'Plant species (optional)'),
          DropdownButtonFormField<String>(
            initialValue: _hint.isEmpty ? '' : _hint,
            isExpanded: true,
            items: [
              DropdownMenuItem(value: '', child: Text(context.tr('لا أعرف', 'Not sure'))),
              for (final e in supported) DropdownMenuItem(value: e.key, child: Text(context.isAr ? e.value[0] : e.value[1])),
              DropdownMenuItem(value: 'other', child: Text(context.tr('محصول آخر غير مدعوم (قمح، أرز، قطن...)', 'Another crop not supported (wheat, rice, cotton...)'))),
            ],
            onChanged: (v) => setState(() => _hint = v ?? ''),
          ),
        ),
        if (_hint == 'other') ...[
          const SizedBox(height: 8),
          Banner2(context.tr('النموذج لا يعرف هذا المحصول وسيعطي اقتراحا خاطئا غالبا. استخدم دليل الأعراض في المكتبة أو اسأل مهندسا.',
              'The model does not know this crop and will likely suggest something wrong. Use the symptom guides in the library or ask an expert.'), color: AppColors.danger),
        ],
        Section(context.tr('الجزء المصاب', 'Affected part'),
          Wrap(spacing: 8, children: [
            for (final e in plantParts.entries)
              ChoiceChip(label: Text(context.isAr ? e.value[0] : e.value[1]), selected: _part == e.key, onSelected: (_) => setState(() => _part = e.key)),
          ]),
        ),
        if (growing.isNotEmpty) ...[
          Section(context.tr('ربط بمحصول مسجل (اختياري)', 'Link to a registered crop (optional)'),
            DropdownButtonFormField<String?>(
              initialValue: _fcId,
              isExpanded: true,
              items: [
                DropdownMenuItem(value: null, child: Text(context.tr('بدون ربط', 'No link'))),
                for (final c in growing) DropdownMenuItem(value: c.id, child: Text('${c.label} (${s.farmById(c.farmId)?.name ?? ''})')),
              ],
              onChanged: (v) => setState(() => _fcId = v),
            ),
          ),
        ],
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: (_path == null || _busy) ? null : _analyze,
          icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.biotech),
          label: Text(_busy ? context.tr('جار التحليل...', 'Analysing...') : context.tr('حلل الصورة', 'Analyse photo')),
        ),
        const SizedBox(height: 6),
        Text(context.tr('التحليل يتم على هاتفك دون إنترنت ولا ترفع الصورة.', 'Analysis runs on your phone without internet. The photo is not uploaded.'),
            textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
      ]),
    );
  }
}

String conditionName(String label, bool ar) {
  final i = LabelInfo.parse(label);
  final crop = cropNames[i.cropKey];
  final cn = crop == null ? i.cropKey : (ar ? crop[0] : crop[1]);
  final d = Knowledge.diseases[diseaseKey(label)] as Map?;
  final dn = d == null ? i.conditionKey : (ar ? d['ar'] : d['en']);
  return i.healthy ? (ar ? '$cn: تبدو سليمة' : '$cn: looks healthy') : '$cn: $dn';
}

class ResultScreen extends StatefulWidget {
  final String analysisId;
  final List<String> issues;
  const ResultScreen({super.key, required this.analysisId, this.issues = const []});
  @override
  State<ResultScreen> createState() => _ResultState();
}

class _ResultState extends State<ResultScreen> {
  final _note = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final a = s.analyses.firstWhere((x) => x.id == widget.analysisId, orElse: () => Analysis(imagePath: '', status: 'ok'));
    if (a.imagePath.isEmpty) return const Scaffold();
    final ar = context.isAr;
    final key = diseaseKey(a.topLabel);
    final info = Map<String, dynamic>.from(Knowledge.diseases[key] as Map);
    final conf = a.topConf;
    final band = conf >= 0.8 ? 'high' : (conf >= 0.5 ? 'mid' : 'low');
    final color = band == 'high' ? AppColors.green : (band == 'mid' ? AppColors.warn : AppColors.danger);
    final bandText = switch (band) {
      'high' => context.tr('ثقة أعلى (ما زالت مجرد اقتراح)', 'Higher confidence (still only a suggestion)'),
      'mid' => context.tr('ثقة متوسطة: اعتبرها احتمالا واحدا من عدة احتمالات', 'Medium confidence: treat it as one of several possibilities'),
      _ => context.tr('غير متأكد: لا تعتمد على هذه النتيجة', 'Not sure: do not rely on this result'),
    };
    final lab = LabelInfo.parse(a.topLabel);
    final mismatch = a.speciesHint.isNotEmpty && a.speciesHint != 'other' && a.speciesHint != lab.cropKey;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('نتيجة الفحص', 'Analysis result'))),
      body: ListView(padding: Pad.page, children: [
        ClipRRect(borderRadius: BorderRadius.circular(18), child: SizedBox(height: 220, child: Image.file(File(a.imagePath), fit: BoxFit.cover))),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(band == 'low' ? context.tr('نتيجة غير مؤكدة', 'Uncertain result') : context.tr('أقرب تطابق', 'Closest match'), style: TextStyle(color: Theme.of(context).hintColor)),
              const SizedBox(height: 4),
              Text(conditionName(a.topLabel, ar), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: LinearProgressIndicator(value: conf, minHeight: 10, borderRadius: BorderRadius.circular(8), color: color, backgroundColor: color.withValues(alpha: 0.15))),
                const SizedBox(width: 10),
                Text('${arDigits((conf * 100).toStringAsFixed(0), ar)}%', style: TextStyle(fontWeight: FontWeight.w800, color: color)),
              ]),
              const SizedBox(height: 6),
              Text(bandText, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('${context.tr('التاريخ', 'Date')}: ${fmtDate(context, a.date)}', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
            ]),
          ),
        ),
        const SizedBox(height: 10),
        if (info['urgent'] == true && band != 'low')
          Banner2(context.tr('هذا مرض خطير. إن كنت تشك فيه تواصل مع مهندس زراعي أو جهة الإرشاد سريعا.', 'This can be a serious disease. If you suspect it, contact an agronomist or extension service quickly.'), color: AppColors.danger, icon: Icons.warning_amber),
        if (widget.issues.isNotEmpty) ...[
          const SizedBox(height: 8),
          Banner2(context.tr('جودة الصورة ضعيفة، فالنتيجة أقل موثوقية.', 'Photo quality is low, so the result is less reliable.')),
        ],
        if (mismatch) ...[
          const SizedBox(height: 8),
          Banner2(context.tr('النتيجة لمحصول يختلف عما اخترته. هذا يعني أن النموذج غير متأكد.', 'The result is for a different crop than the one you selected. That suggests the model is unsure.'), color: AppColors.danger),
        ],
        if (a.speciesHint == 'other') ...[
          const SizedBox(height: 8),
          Banner2(context.tr('اخترت محصولا غير مدعوم، فتجاهل هذه النتيجة.', 'You chose a crop the model does not support, so ignore this result.'), color: AppColors.danger),
        ],
        const SizedBox(height: 8),
        Banner2(context.tr('النموذج تدرب على صور مختبر. في اختبار الكاتب على 25 صورة حقل حقيقية أصاب 4 فقط. لا تعتمد على النتيجة وحدها.',
            'The model was trained on lab photos. In its author\'s test on 25 real field photos it got only 4 right. Do not rely on this result alone.'), color: AppColors.info),
        Section(context.tr('احتمالات أخرى', 'Other possibilities'), Card(
          child: Column(children: [
            for (final t in a.top3)
              ListTile(
                dense: true,
                title: Text(conditionName(t[0] as String, ar)),
                trailing: Text('${arDigits(((t[1] as num) * 100).toStringAsFixed(0), ar)}%'),
              ),
          ]),
        )),
        _infoCard(context, context.tr('الأعراض الشائعة', 'Typical symptoms'), pick(ar, Map<String, dynamic>.from(info['symptoms']))),
        _infoCard(context, context.tr('عوامل مساهمة محتملة', 'Possible contributing factors'), pick(ar, Map<String, dynamic>.from(info['factors']))),
        _infoCard(context, context.tr('الخطوات المقترحة', 'Suggested next steps'), pick(ar, Map<String, dynamic>.from(info['steps']))),
        _infoCard(context, context.tr('الوقاية', 'Prevention'), pick(ar, Map<String, dynamic>.from(info['prevention']))),
        Section(context.tr('مراجع', 'References'), Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Text(context.tr('أوصاف الأمراض مكتوبة بمعرفة إرشادية عامة. للتأكد راجع الإرشاد الزراعي المحلي أو مراجع مثل FAO وجامعات الزراعة. نموذج التعرف: neghani/plantvillage-mobilenetv2 (Apache-2.0) على بيانات PlantVillage.',
                'Disease descriptions use general extension-level knowledge. To confirm, check local extension services or references such as FAO and agricultural universities. Recognition model: neghani/plantvillage-mobilenetv2 (Apache-2.0) trained on PlantVillage data.'),
                style: const TextStyle(height: 1.5, fontSize: 13)),
          ),
        )),
        Section(context.tr('ملاحظتك', 'Your observation'), TextField(
          controller: _note..text = a.userNote,
          maxLines: 3,
          decoration: InputDecoration(hintText: context.tr('ماذا لاحظت؟ (اختياري)', 'What did you notice? (optional)')),
          onChanged: (v) { a.userNote = v; },
        )),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: OutlinedButton.icon(
            onPressed: () async { await s.saveAnalyses(); if (context.mounted) snack(context, context.tr('تم الحفظ في السجل', 'Saved to history')); },
            icon: const Icon(Icons.save_outlined), label: Text(context.tr('حفظ الملاحظة', 'Save note')))),
          const SizedBox(width: 10),
          Expanded(child: FilledButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.check), label: Text(context.tr('تم', 'Done')))),
        ]),
      ]),
    );
  }

  Widget _infoCard(BuildContext c, String title, String body) => Section(title, Card(
        child: Padding(padding: const EdgeInsets.all(14), child: Text(body, style: const TextStyle(height: 1.55))),
      ));
}

class HistoryScreen extends StatelessWidget {
  final String? farmCropId;
  const HistoryScreen({super.key, this.farmCropId});
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final list = s.analyses.where((a) => farmCropId == null || a.farmCropId == farmCropId).toList();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('سجل الفحوصات', 'Check history'))),
      body: list.isEmpty
          ? Empty(Icons.history, context.tr('لا توجد فحوصات', 'No checks yet'), context.tr('ستظهر فحوصاتك هنا', 'Your plant checks will appear here'))
          : ListView.separated(
              padding: Pad.page, itemCount: list.length, separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final a = list[i];
                return Dismissible(
                  key: ValueKey(a.id),
                  background: Container(color: AppColors.danger, alignment: Alignment.center, child: const Icon(Icons.delete, color: Colors.white)),
                  onDismissed: (_) { s.analyses.removeWhere((x) => x.id == a.id); try { File(a.imagePath).deleteSync(); } catch (_) {} s.saveAnalyses(); },
                  child: Card(
                    child: ListTile(
                      leading: ClipRRect(borderRadius: BorderRadius.circular(10), child: SizedBox(width: 54, height: 54, child: Image.file(File(a.imagePath), fit: BoxFit.cover, errorBuilder: (_, _, _) => const Icon(Icons.image_not_supported)))),
                      title: Text(conditionName(a.topLabel, context.isAr), maxLines: 2, overflow: TextOverflow.ellipsis),
                      subtitle: Text('${fmtDate(context, a.date)}  ·  ${arDigits((a.topConf * 100).toStringAsFixed(0), context.isAr)}%'),
                      trailing: a.status == 'ok' ? null : Pill(context.tr('غير متأكد', 'Uncertain'), AppColors.warn),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ResultScreen(analysisId: a.id))),
                    ),
                  ),
                );
              }),
    );
  }
}
