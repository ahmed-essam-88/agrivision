import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/i18n.dart';
import '../core/models.dart';
import '../core/store.dart';
import '../core/theme.dart';
import '../core/units.dart';
import '../data/knowledge.dart';
import '../services/notifications.dart';
import '../services/weather.dart';
import '../widgets/common.dart';
import 'doctor.dart';
import 'doctor.dart' as doc;

class FarmsScreen extends StatelessWidget {
  const FarmsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('مزارعي', 'My Farms'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FarmForm())),
        icon: const Icon(Icons.add), label: Text(context.tr('مزرعة جديدة', 'New farm')),
      ),
      body: s.farms.isEmpty
          ? Empty(Icons.landscape, context.tr('لا توجد مزارع بعد', 'No farms yet'),
              context.tr('أضف مزرعتك أو حديقتك لتتبع المحاصيل والري والأنشطة', 'Add your farm or garden to track crops, irrigation and activities'))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
              itemCount: s.farms.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final f = s.farms[i];
                final cs = s.crops.where((c) => c.farmId == f.id && c.status == 'growing').length;
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FarmDetail(farmId: f.id))),
                    child: Row(children: [
                      Container(
                        width: 96, height: 96,
                        color: AppColors.fresh.withValues(alpha: 0.2),
                        child: f.images.isNotEmpty && File(f.images.first).existsSync()
                            ? Image.file(File(f.images.first), fit: BoxFit.cover)
                            : const Icon(Icons.landscape, size: 40, color: AppColors.green),
                      ),
                      Expanded(child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(f.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text('${fmtArea(context, f.areaM2, s.settings)}  ·  ${context.isAr ? soils[f.soil]![0] : soils[f.soil]![1]}', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
                          Text(f.placeName.isEmpty ? '' : f.placeName, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
                          const SizedBox(height: 4),
                          Pill('${arDigits('$cs', context.isAr)} ${context.tr('محصول نشط', 'active crops')}', AppColors.green),
                        ]),
                      )),
                    ]),
                  ),
                );
              }),
    );
  }
}

class FarmForm extends StatefulWidget {
  final Farm? farm;
  const FarmForm({super.key, this.farm});
  @override
  State<FarmForm> createState() => _FarmFormState();
}

class _FarmFormState extends State<FarmForm> {
  late final _name = TextEditingController(text: widget.farm?.name ?? '');
  late final _notes = TextEditingController(text: widget.farm?.notes ?? '');
  late final _area = TextEditingController();
  late final _place = TextEditingController(text: widget.farm?.placeName ?? '');
  late String _soil = widget.farm?.soil ?? 'loam';
  late String _irr = widget.farm?.irrigation ?? 'drip';
  late double _lat = widget.farm?.lat ?? 30.0444;
  late double _lon = widget.farm?.lon ?? 31.2357;
  late List<String> _images = [...(widget.farm?.images ?? [])];
  List<Place> _results = [];
  bool _searching = false;
  bool _placeChosen = false;
  bool _init = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_init) {
      _init = true;
      final s = StoreScope.read(context);
      final m2 = widget.farm?.areaM2 ?? feddanM2;
      _area.text = areaToUnit(m2, s.settings.areaUnit).toStringAsFixed(2);
      _placeChosen = widget.farm != null;
    }
  }

  Future<void> _search() async {
    final q = _place.text.trim();
    if (q.length < 2) return;
    setState(() => _searching = true);
    try {
      final r = await WeatherService.search(q, context.isAr);
      setState(() => _results = r);
      if (r.isEmpty && mounted) snack(context, context.tr('لم يتم العثور على المكان', 'Place not found'));
    } catch (_) {
      if (mounted) snack(context, context.tr('تعذر البحث. تحقق من الإنترنت.', 'Search failed. Check your internet.'));
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _addImage() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
    if (x == null) return;
    final saved = await doc.saveImageCopy(x.path);
    setState(() => _images.add(saved));
  }

  Future<void> _save() async {
    final s = StoreScope.read(context);
    if (_name.text.trim().isEmpty) { snack(context, context.tr('اكتب اسم المزرعة', 'Enter a farm name')); return; }
    final a = double.tryParse(_area.text.replaceAll(',', '.')) ?? 0;
    if (a <= 0) { snack(context, context.tr('أدخل مساحة صحيحة', 'Enter a valid area')); return; }
    if (!_placeChosen) { snack(context, context.tr('ابحث عن موقع المزرعة واخترها لنحصل على الطقس', 'Search and choose the farm location so we can get weather')); return; }
    final m2 = areaFromUnit(a, s.settings.areaUnit);
    if (widget.farm == null) {
      s.farms.add(Farm(name: _name.text.trim(), placeName: _place.text.trim(), soil: _soil, irrigation: _irr, notes: _notes.text.trim(), lat: _lat, lon: _lon, areaM2: m2, images: _images));
    } else {
      final f = widget.farm!;
      f..name = _name.text.trim()..placeName = _place.text.trim()..soil = _soil..irrigation = _irr
        ..notes = _notes.text.trim()..lat = _lat..lon = _lon..areaM2 = m2..images = _images;
    }
    await s.saveFarms();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.farm == null ? context.tr('مزرعة جديدة', 'New farm') : context.tr('تعديل المزرعة', 'Edit farm'))),
      body: ListView(padding: Pad.page, children: [
        TextField(controller: _name, decoration: InputDecoration(labelText: context.tr('اسم المزرعة', 'Farm name'))),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: TextField(controller: _place, decoration: InputDecoration(labelText: context.tr('الموقع (مدينة أو قرية)', 'Location (city or village)')), onSubmitted: (_) => _search())),
          const SizedBox(width: 8),
          IconButton.filled(onPressed: _searching ? null : _search, icon: _searching ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.search)),
        ]),
        for (final r in _results)
          ListTile(
            dense: true, leading: const Icon(Icons.place_outlined),
            title: Text(r.name), subtitle: Text('${r.region} ${r.country}'),
            onTap: () => setState(() { _lat = r.lat; _lon = r.lon; _place.text = '${r.name}${r.region.isEmpty ? '' : ', ${r.region}'}'; _results = []; _placeChosen = true; }),
          ),
        if (_placeChosen) Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text('${context.tr('الإحداثيات', 'Coordinates')}: ${_lat.toStringAsFixed(3)}, ${_lon.toStringAsFixed(3)}', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
        ),
        const SizedBox(height: 12),
        TextField(controller: _area, keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: '${context.tr('المساحة', 'Area')} (${areaLabel(context, s.settings.areaUnit)})')),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(initialValue: _soil, decoration: InputDecoration(labelText: context.tr('نوع التربة', 'Soil type')),
          items: [for (final e in soils.entries) DropdownMenuItem(value: e.key, child: Text(context.isAr ? e.value[0] : e.value[1]))],
          onChanged: (v) => setState(() => _soil = v!)),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(initialValue: _irr, decoration: InputDecoration(labelText: context.tr('طريقة الري', 'Irrigation method')),
          items: [for (final e in irrMethods.entries) DropdownMenuItem(value: e.key, child: Text(context.isAr ? e.value[0] : e.value[1]))],
          onChanged: (v) => setState(() => _irr = v!)),
        const SizedBox(height: 12),
        TextField(controller: _notes, maxLines: 3, decoration: InputDecoration(labelText: context.tr('ملاحظات زراعية', 'Agricultural notes'))),
        Section(context.tr('صور المزرعة', 'Farm photos'), Wrap(spacing: 8, runSpacing: 8, children: [
          for (final p in _images)
            Stack(children: [
              ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(File(p), width: 80, height: 80, fit: BoxFit.cover)),
              Positioned(top: 0, right: 0, child: InkWell(onTap: () => setState(() => _images.remove(p)), child: const CircleAvatar(radius: 11, backgroundColor: Colors.black54, child: Icon(Icons.close, size: 14, color: Colors.white)))),
            ]),
          InkWell(onTap: _addImage, child: Container(width: 80, height: 80, decoration: BoxDecoration(border: Border.all(color: AppColors.green), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.add_photo_alternate_outlined, color: AppColors.green))),
        ])),
        const SizedBox(height: 20),
        FilledButton(onPressed: _save, child: Text(context.tr('حفظ', 'Save'))),
      ]),
    );
  }
}

class FarmDetail extends StatelessWidget {
  final String farmId;
  const FarmDetail({super.key, required this.farmId});
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final f = s.farmById(farmId);
    if (f == null) return const Scaffold();
    final crops = s.crops.where((c) => c.farmId == f.id).toList();
    final acts = s.activities.where((a) => a.farmId == f.id).toList()..sort((a, b) => b.date.compareTo(a.date));
    final ar = context.isAr;
    return Scaffold(
      appBar: AppBar(title: Text(f.name), actions: [
        IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FarmForm(farm: f)))),
        IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async {
          if (await confirm(context, context.tr('حذف المزرعة؟', 'Delete farm?'), context.tr('سيتم حذف المحاصيل والسجلات المرتبطة بها.', 'Its crops and records will be deleted too.'))) {
            final ids = s.crops.where((c) => c.farmId == f.id).map((c) => c.id).toSet();
            s.crops.removeWhere((c) => c.farmId == f.id);
            s.activities.removeWhere((a) => a.farmId == f.id);
            s.irrigations.removeWhere((i) => ids.contains(i.farmCropId));
            for (final id in ids) { s.analyses.removeWhere((a) => a.farmCropId == id); }
            s.farms.removeWhere((x) => x.id == f.id);
            await s.saveCrops(); await s.saveActivities(); await s.saveIrrigations(); await s.saveAnalyses(); await s.saveFarms();
            if (context.mounted) Navigator.pop(context);
          }
        }),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet(context: context, isScrollControlled: true, builder: (_) => AddCropSheet(farmId: f.id)),
        icon: const Icon(Icons.add), label: Text(context.tr('أضف محصولا', 'Add crop')),
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 90), children: [
        Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _kv(context.tr('الموقع', 'Location'), f.placeName.isEmpty ? '-' : f.placeName),
          _kv(context.tr('المساحة', 'Area'), fmtArea(context, f.areaM2, s.settings)),
          _kv(context.tr('التربة', 'Soil'), ar ? soils[f.soil]![0] : soils[f.soil]![1]),
          _kv(context.tr('الري', 'Irrigation'), ar ? irrMethods[f.irrigation]![0] : irrMethods[f.irrigation]![1]),
          if (f.notes.isNotEmpty) _kv(context.tr('ملاحظات', 'Notes'), f.notes),
        ]))),
        if (f.images.isNotEmpty) SizedBox(height: 90, child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final p in f.images) Padding(padding: const EdgeInsetsDirectional.only(end: 8, top: 10), child: ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(File(p), width: 80, height: 80, fit: BoxFit.cover))),
        ])),
        Section(context.tr('المحاصيل', 'Crops'), crops.isEmpty
            ? Card(child: Padding(padding: const EdgeInsets.all(18), child: Text(context.tr('لا توجد محاصيل. اضغط "أضف محصولا".', 'No crops yet. Tap "Add crop".'))))
            : Column(children: [for (final c in crops) Padding(padding: const EdgeInsets.only(bottom: 8), child: _cropTile(context, s, c))])),
        Section(context.tr('سجل المزرعة', 'Farm history'),
            acts.isEmpty ? Text(context.tr('لا توجد أنشطة.', 'No activities yet.')) : Column(children: [
              for (final a in acts.take(20)) Card(child: ListTile(
                dense: true,
                leading: Icon((activityTypes[a.type] ?? activityTypes['other']!)[2] as IconData, color: AppColors.green),
                title: Text(ar ? (activityTypes[a.type] ?? activityTypes['other']!)[0] as String : (activityTypes[a.type] ?? activityTypes['other']!)[1] as String),
                subtitle: Text('${fmtDate(context, a.date)}${a.note.isEmpty ? '' : '\n${a.note}'}'),
                trailing: IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () { s.activities.removeWhere((x) => x.id == a.id); s.saveActivities(); }),
              )),
            ])),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => showModalBottomSheet(context: context, isScrollControlled: true, builder: (_) => AddActivitySheet(farmId: f.id)),
          icon: const Icon(Icons.add_task), label: Text(context.tr('سجل نشاطا', 'Log an activity'))),
      ]),
    );
  }

  Widget _kv(String k, String v) => Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 90, child: Text(k, style: const TextStyle(color: Colors.grey))), Expanded(child: Text(v, style: const TextStyle(fontWeight: FontWeight.w600)))]));

  Widget _cropTile(BuildContext context, Store s, FarmCrop c) {
    final info = Knowledge.crop(s, c.cropId);
    final age = DateTime.now().difference(c.planted).inDays;
    final ar = context.isAr;
    return Card(child: ListTile(
      leading: const CircleAvatar(backgroundColor: Color(0x337CC242), child: Icon(Icons.grass, color: AppColors.green)),
      title: Text(c.label, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text('${context.tr('مزروع منذ', 'Planted')} ${arDigits('$age', ar)} ${context.tr('يوم', 'days ago')}'
          '${info != null && c.status == 'growing' ? '  ·  ${info.stageName(age, ar)}' : ''}'),
      trailing: c.status == 'growing' ? null : Pill(c.status == 'harvested' ? context.tr('محصود', 'Harvested') : context.tr('فشل', 'Failed'), AppColors.earth),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CropDetail(farmCropId: c.id))),
    ));
  }
}

class AddCropSheet extends StatefulWidget {
  final String farmId;
  const AddCropSheet({super.key, required this.farmId});
  @override
  State<AddCropSheet> createState() => _AddCropState();
}

class _AddCropState extends State<AddCropSheet> {
  String? _cropId;
  DateTime _planted = DateTime.now();
  final _note = TextEditingController();
  final _label = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final all = Knowledge.allCrops(s);
    final ar = context.isAr;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.tr('إضافة محصول', 'Add crop'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _cropId, isExpanded: true,
          decoration: InputDecoration(labelText: context.tr('المحصول', 'Crop')),
          items: [for (final c in all) DropdownMenuItem(value: c.id, child: Text('${c.name(ar)}${c.custom ? ' *' : ''}'))],
          onChanged: (v) => setState(() { _cropId = v; _label.text = all.firstWhere((c) => c.id == v).name(ar); }),
        ),
        const SizedBox(height: 10),
        TextField(controller: _label, decoration: InputDecoration(labelText: context.tr('اسم للقطعة (مثل: قطعة 1)', 'Label (e.g. Plot 1)'))),
        const SizedBox(height: 10),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.tr('تاريخ الزراعة', 'Planting date')),
          subtitle: Text(fmtDate(context, _planted)),
          trailing: const Icon(Icons.calendar_today),
          onTap: () async {
            final d = await showDatePicker(context: context, initialDate: _planted, firstDate: DateTime(2000), lastDate: DateTime.now().add(const Duration(days: 365)));
            if (d != null) setState(() => _planted = d);
          },
        ),
        TextField(controller: _note, decoration: InputDecoration(labelText: context.tr('ملاحظات', 'Notes'))),
        const SizedBox(height: 14),
        SizedBox(width: double.infinity, child: FilledButton(
          onPressed: _cropId == null ? null : () async {
            s.crops.add(FarmCrop(farmId: widget.farmId, cropId: _cropId!, label: _label.text.trim().isEmpty ? all.firstWhere((c) => c.id == _cropId).name(ar) : _label.text.trim(), planted: _planted, notes: _note.text.trim()));
            s.activities.add(Activity(farmId: widget.farmId, type: 'planting', note: _label.text.trim(), date: _planted));
            await s.saveCrops(); await s.saveActivities();
            if (context.mounted) Navigator.pop(context);
          },
          child: Text(context.tr('إضافة', 'Add')))),
      ])),
    );
  }
}

class AddActivitySheet extends StatefulWidget {
  final String farmId;
  final String? farmCropId;
  const AddActivitySheet({super.key, required this.farmId, this.farmCropId});
  @override
  State<AddActivitySheet> createState() => _AddActState();
}

class _AddActState extends State<AddActivitySheet> {
  String _type = 'inspection';
  DateTime _date = DateTime.now();
  final _note = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.tr('تسجيل نشاط', 'Log activity'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 6, children: [
          for (final e in activityTypes.entries)
            ChoiceChip(label: Text(context.isAr ? e.value[0] as String : e.value[1] as String), selected: _type == e.key, onSelected: (_) => setState(() => _type = e.key)),
        ]),
        ListTile(contentPadding: EdgeInsets.zero, title: Text(context.tr('التاريخ', 'Date')), subtitle: Text(fmtDate(context, _date)), trailing: const Icon(Icons.calendar_today),
          onTap: () async {
            final d = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2020), lastDate: DateTime.now().add(const Duration(days: 365)));
            if (d != null) setState(() => _date = d);
          }),
        TextField(controller: _note, maxLines: 2, decoration: InputDecoration(labelText: context.tr('ملاحظة', 'Note'))),
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: () async {
          s.activities.add(Activity(farmId: widget.farmId, farmCropId: widget.farmCropId, type: _type, note: _note.text.trim(), date: _date));
          await s.saveActivities();
          if (context.mounted) Navigator.pop(context);
        }, child: Text(context.tr('حفظ', 'Save')))),
      ])),
    );
  }
}

class CropDetail extends StatelessWidget {
  final String farmCropId;
  const CropDetail({super.key, required this.farmCropId});
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final c = s.cropById(farmCropId);
    if (c == null) return const Scaffold();
    final info = Knowledge.crop(s, c.cropId);
    final farm = s.farmById(c.farmId);
    final ar = context.isAr;
    final age = DateTime.now().difference(c.planted).inDays;
    final shots = s.analyses.where((a) => a.farmCropId == c.id).toList()..sort((a, b) => b.date.compareTo(a.date));
    final notes = s.activities.where((a) => a.farmCropId == c.id).toList()..sort((a, b) => b.date.compareTo(a.date));
    // Merge timeline.
    final tl = <_TL>[
      for (final a in shots) _TL(a.date, 'shot', a),
      for (final n in notes) _TL(n.date, 'note', n),
    ]..sort((a, b) => b.date.compareTo(a.date));
    return Scaffold(
      appBar: AppBar(title: Text(c.label), actions: [
        IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async {
          if (await confirm(context, context.tr('حذف المحصول؟', 'Delete crop?'), context.tr('سيتم حذف سجلاته.', 'Its records will be deleted.'))) {
            s.crops.removeWhere((x) => x.id == c.id);
            s.irrigations.removeWhere((x) => x.farmCropId == c.id);
            s.analyses.removeWhere((x) => x.farmCropId == c.id);
            s.activities.removeWhere((x) => x.farmCropId == c.id);
            await s.saveCrops(); await s.saveIrrigations(); await s.saveAnalyses(); await s.saveActivities();
            if (context.mounted) Navigator.pop(context);
          }
        }),
      ]),
      body: ListView(padding: Pad.page, children: [
        Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(info?.name(ar) ?? c.label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          if (info != null) Text(info.sci, style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.grey)),
          const SizedBox(height: 8),
          Text('${context.tr('المزرعة', 'Farm')}: ${farm?.name ?? '-'}'),
          Text('${context.tr('الزراعة', 'Planted')}: ${fmtDate(context, c.planted)} (${arDigits('$age', ar)} ${context.tr('يوم', 'days')})'),
          if (info != null && c.status == 'growing') ...[
            Text('${context.tr('المرحلة (تقدير)', 'Stage (estimate)')}: ${info.stageName(age, ar)}'),
            Text('${context.tr('الحصاد المتوقع تقريبا', 'Typical harvest around')}: ${fmtDate(context, c.planted.add(Duration(days: info.days)))}'),
          ],
          if (c.harvested != null) Text('${context.tr('الحصاد', 'Harvested')}: ${fmtDate(context, c.harvested!)}'),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (final st in ['growing', 'harvested', 'failed'])
              ChoiceChip(
                label: Text(st == 'growing' ? context.tr('ينمو', 'Growing') : st == 'harvested' ? context.tr('محصود', 'Harvested') : context.tr('فشل', 'Failed')),
                selected: c.status == st,
                onSelected: (_) async {
                  c.status = st;
                  c.harvested = st == 'harvested' ? DateTime.now() : null;
                  if (st == 'harvested' && farm != null) { s.activities.add(Activity(farmId: farm.id, farmCropId: c.id, type: 'harvest')); await s.saveActivities(); }
                  await s.saveCrops();
                },
              ),
          ]),
        ]))),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: FilledButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(body: DoctorScreen(presetFarmCropId: c.id)))),
            icon: const Icon(Icons.document_scanner), label: Text(context.tr('فحص جديد', 'New check')))),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton.icon(
            onPressed: () => showModalBottomSheet(context: context, isScrollControlled: true, builder: (_) => AddActivitySheet(farmId: c.farmId, farmCropId: c.id)),
            icon: const Icon(Icons.edit_note), label: Text(context.tr('ملاحظة', 'Add note')))),
        ]),
        Section(context.tr('الخط الزمني لصحة المحصول', 'Crop health timeline'), tl.isEmpty
            ? Text(context.tr('لا توجد فحوصات أو ملاحظات بعد.', 'No checks or notes yet.'))
            : Column(children: [
                for (final t in tl) Card(child: t.kind == 'shot' ? _shot(context, t.obj as Analysis) : _note(context, t.obj as Activity)),
                const SizedBox(height: 6),
                Banner2(context.tr('اختلاف الصور بين فحص وآخر لا يعني بالضرورة تطور المرض. الإضاءة والزاوية تغير الشكل. اعتمد على ملاحظاتك وخبير زراعي.',
                    'Differences between photos do not necessarily mean the disease progressed. Light and angle change how a leaf looks. Rely on your own observation and an expert.'), color: AppColors.info),
              ])),
      ]),
    );
  }

  Widget _shot(BuildContext context, Analysis a) => ListTile(
        leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: SizedBox(width: 52, height: 52, child: Image.file(File(a.imagePath), fit: BoxFit.cover, errorBuilder: (_, _, _) => const Icon(Icons.image)))),
        title: Text(doc.conditionName(a.topLabel, context.isAr), maxLines: 2),
        subtitle: Text('${fmtDate(context, a.date)}  ·  ${arDigits((a.topConf * 100).toStringAsFixed(0), context.isAr)}%${a.userNote.isEmpty ? '' : '\n${a.userNote}'}'),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ResultScreen(analysisId: a.id))),
      );

  Widget _note(BuildContext context, Activity a) => ListTile(
        leading: Icon((activityTypes[a.type] ?? activityTypes['other']!)[2] as IconData, color: AppColors.green),
        title: Text(context.isAr ? (activityTypes[a.type] ?? activityTypes['other']!)[0] as String : (activityTypes[a.type] ?? activityTypes['other']!)[1] as String),
        subtitle: Text('${fmtDate(context, a.date)}${a.note.isEmpty ? '' : '\n${a.note}'}'),
      );
}

class _TL {
  final DateTime date;
  final String kind;
  final Object obj;
  _TL(this.date, this.kind, this.obj);
}

// Silence unused import when notifications are scheduled from other screens.
// ignore: unused_element
final _n = Notifier.ready;
