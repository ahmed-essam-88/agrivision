import 'package:flutter/material.dart';
import '../core/i18n.dart';
import '../core/store.dart';
import '../core/theme.dart';
import '../services/notifications.dart';
import '../widgets/common.dart';
import 'shell.dart';

const roles = {
  'farmer': ['مزارع', 'Farmer', Icons.agriculture],
  'student': ['طالب زراعة', 'Agriculture student', Icons.school],
  'researcher': ['باحث', 'Researcher', Icons.science],
  'gardener': ['هاوي حدائق', 'Home gardener', Icons.yard],
  'business': ['شركة زراعية', 'Agri business', Icons.business],
  'institution': ['مؤسسة تعليمية', 'Institution', Icons.account_balance],
};

class Onboarding extends StatefulWidget {
  const Onboarding({super.key});
  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  final _pc = PageController();
  int _i = 0;
  bool _consent = false;
  bool _notif = true;
  static const _n = 6;

  void _next() {
    if (_i < _n - 1) {
      _pc.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    final s = StoreScope.read(context);
    s.settings.onboarded = true;
    s.settings.consent = _consent;
    if (_notif) { await Notifier.requestPermission(); }
    await s.saveSettings();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const Shell()));
  }

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final canNext = _i < _n - 1 || _consent;
    final pages = <Widget>[
      _slide(Icons.eco, context.tr('أهلا بك في AgriVision', 'Welcome to AgriVision'),
          context.tr('مساعدك الزراعي: افحص صحة النبات من صورة، أدر مزارعك، وخطط الري بحسب الطقس.',
              'Your farming companion: check plant health from a photo, manage your farms and plan irrigation from the weather.')),
      _slide(Icons.psychology_alt, context.tr('الذكاء الاصطناعي له حدود', 'AI has limits'),
          context.tr('نموذج التعرف على أمراض النبات تدرب على صور مخبرية لـ 14 محصولا (38 فئة) ودقته على صور الحقل الحقيقية أقل بكثير. النتيجة اقتراح وليست تشخيصا. أكد دائما مع مهندس زراعي.',
              'The plant disease model was trained on lab photos of 14 crops (38 classes). Its accuracy on real field photos is much lower. A result is a suggestion, not a diagnosis. Always confirm with an agricultural expert.')),
      _slide(Icons.lock_outline, context.tr('خصوصيتك', 'Your privacy'),
          context.tr('بياناتك (المزارع والصور والسجلات) تبقى على هاتفك. الصور تحلل على الجهاز دون رفعها. الحساب والمجتمع يستخدمان Firebase المجاني. تقدر تصدر أو تحذف بياناتك في أي وقت.',
              'Your data (farms, photos, records) stays on your phone. Photos are analysed on the device and not uploaded. Accounts and community use free Firebase. You can export or delete your data any time.')),
      ListView(padding: const EdgeInsets.all(24), children: [
        Icon(Icons.language, size: 56, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 12),
        Text(context.tr('اللغة والمظهر', 'Language and look'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        SegmentedButton<String>(
          segments: const [ButtonSegment(value: 'ar', label: Text('العربية')), ButtonSegment(value: 'en', label: Text('English'))],
          selected: {s.settings.lang},
          onSelectionChanged: (v) { s.settings.lang = v.first; s.saveSettings(); },
        ),
        const SizedBox(height: 16),
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'system', label: Text(context.tr('تلقائي', 'Auto'))),
            ButtonSegment(value: 'light', label: Text(context.tr('فاتح', 'Light'))),
            ButtonSegment(value: 'dark', label: Text(context.tr('داكن', 'Dark'))),
          ],
          selected: {s.settings.themeMode},
          onSelectionChanged: (v) { s.settings.themeMode = v.first; s.saveSettings(); },
        ),
        const SizedBox(height: 20),
        Text(context.tr('حجم الخط', 'Text size')),
        Slider(value: s.settings.textScale, min: 0.85, max: 1.4, divisions: 11,
            label: '${(s.settings.textScale * 100).round()}%',
            onChanged: (v) { s.settings.textScale = v; s.saveSettings(); }),
        const SizedBox(height: 8),
        Text(context.tr('وحدة المساحة', 'Area unit')),
        const SizedBox(height: 6),
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'feddan', label: Text(context.tr('فدان', 'Feddan'))),
            ButtonSegment(value: 'hectare', label: Text(context.tr('هكتار', 'Hectare'))),
            ButtonSegment(value: 'm2', label: Text(context.tr('م²', 'm²'))),
          ],
          selected: {s.settings.areaUnit},
          onSelectionChanged: (v) { s.settings.areaUnit = v.first; s.saveSettings(); },
        ),
        const SizedBox(height: 14),
        Text(context.tr('درجة الحرارة', 'Temperature')),
        const SizedBox(height: 6),
        SegmentedButton<String>(
          segments: const [ButtonSegment(value: 'c', label: Text('°C')), ButtonSegment(value: 'f', label: Text('°F'))],
          selected: {s.settings.tempUnit},
          onSelectionChanged: (v) { s.settings.tempUnit = v.first; s.saveSettings(); },
        ),
      ]),
      ListView(padding: const EdgeInsets.all(24), children: [
        Icon(Icons.people_outline, size: 56, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 12),
        Text(context.tr('ما وصفك؟', 'Who are you?'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(context.tr('نعرض لك محتوى يناسبك. يمكنك التغيير لاحقا.', 'We tailor tips to you. You can change this later.'),
            textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).hintColor)),
        const SizedBox(height: 16),
        for (final e in roles.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              color: s.settings.role == e.key ? AppColors.fresh.withValues(alpha: 0.25) : null,
              child: ListTile(
                leading: Icon(e.value[2] as IconData, color: AppColors.green),
                title: Text(context.isAr ? e.value[0] as String : e.value[1] as String),
                trailing: s.settings.role == e.key ? const Icon(Icons.check_circle, color: AppColors.green) : null,
                onTap: () { s.settings.role = e.key; s.saveSettings(); },
              ),
            ),
          ),
      ]),
      ListView(padding: const EdgeInsets.all(24), children: [
        Icon(Icons.verified_user_outlined, size: 56, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 12),
        Text(context.tr('الموافقة والتنبيهات', 'Consent and reminders'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        CheckboxListTile(
          value: _consent,
          onChanged: (v) => setState(() => _consent = v ?? false),
          title: Text(context.tr('أفهم أن نتائج الذكاء الاصطناعي اقتراحات وليست تشخيصا مؤكدا، وأوافق على سياسة الخصوصية.',
              'I understand AI results are suggestions, not a confirmed diagnosis, and I accept the privacy policy.')),
          controlAffinity: ListTileControlAffinity.leading,
        ),
        SwitchListTile(
          value: _notif,
          onChanged: (v) => setState(() => _notif = v),
          title: Text(context.tr('تذكيرات الري والمتابعة', 'Irrigation and inspection reminders')),
          subtitle: Text(context.tr('ستُطلب صلاحية الإشعارات.', 'Notification permission will be requested.')),
        ),
      ]),
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
                onPressed: () => _pc.animateToPage(_n - 1, duration: const Duration(milliseconds: 400), curve: Curves.easeOut),
                child: Text(context.tr('تخطي', 'Skip'))),
          ),
          Expanded(child: PageView(controller: _pc, onPageChanged: (i) => setState(() => _i = i), children: pages)),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < _n; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.all(4),
                width: i == _i ? 22 : 8, height: 8,
                decoration: BoxDecoration(color: i == _i ? AppColors.green : Colors.grey.shade400, borderRadius: BorderRadius.circular(8)),
              ),
          ]),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: canNext ? _next : null,
                child: Text(_i == _n - 1 ? context.tr('ابدأ', 'Get started') : context.tr('التالي', 'Next')),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _slide(IconData icon, String title, String body) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 130, height: 130,
            decoration: BoxDecoration(color: AppColors.fresh.withValues(alpha: 0.2), shape: BoxShape.circle),
            child: Icon(icon, size: 64, color: AppColors.green),
          ),
          const SizedBox(height: 28),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          Text(body, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.6)),
        ]),
      );
}
