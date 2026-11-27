import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../core/i18n.dart';
import '../core/store.dart';
import '../widgets/common.dart';
import '../services/auth.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuState();
}

class _AuState extends State<AuthScreen> {
  final _e = TextEditingController(), _p = TextEditingController(), _n = TextEditingController();
  bool _reg = false, _busy = false;
  @override
  Widget build(BuildContext context) {
    final ar = context.isAr;
    Future<void> run(Future<void> Function() f) async {
      setState(() => _busy = true);
      try { await f(); if (mounted && AuthService.user != null) Navigator.pop(context); }
      catch (e) { if (mounted) snack(context, AuthService.message(e, ar)); }
      finally { if (mounted) setState(() => _busy = false); }
    }
    return Scaffold(appBar: AppBar(title: Text(_reg ? context.tr('إنشاء حساب', 'Create account') : context.tr('تسجيل الدخول', 'Sign in'))), body: ListView(padding: Pad.page, children: [
      if (!AuthService.available) Banner2(context.tr('الحساب غير متاح في هذه النسخة. التطبيق يعمل كضيف على هذا الهاتف.', 'Accounts are not available in this build. The app works as a guest on this phone.')),
      if (_reg) TextField(controller: _n, decoration: InputDecoration(labelText: context.tr('الاسم', 'Name'))),
      TextField(controller: _e, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: context.tr('البريد الإلكتروني', 'Email'))),
      TextField(controller: _p, obscureText: true, decoration: InputDecoration(labelText: context.tr('كلمة المرور (6 أحرف على الأقل)', 'Password (6+ chars)'))),
      const SizedBox(height: 14),
      FilledButton(onPressed: _busy || !AuthService.available ? null : () => run(() => _reg ? AuthService.register(_e.text.trim(), _p.text, _n.text.trim(), ar) : AuthService.login(_e.text.trim(), _p.text)), child: Text(_reg ? context.tr('تسجيل', 'Register') : context.tr('دخول', 'Sign in'))),
      TextButton(onPressed: () => setState(() => _reg = !_reg), child: Text(_reg ? context.tr('لدي حساب', 'I have an account') : context.tr('إنشاء حساب جديد', 'Create a new account'))),
      if (!_reg) TextButton(onPressed: !AuthService.available ? null : () async {
        try { await AuthService.reset(_e.text.trim(), ar); if (context.mounted) snack(context, context.tr('أُرسل رابط إعادة التعيين إن كان البريد مسجلا', 'Reset link sent if the email is registered')); } catch (e) { if (context.mounted) snack(context, AuthService.message(e, ar)); }
      }, child: Text(context.tr('نسيت كلمة المرور', 'Forgot password'))),
    ]));
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _PrState();
}

class _PrState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final st = s.settings;
    final u = AuthService.user;
    Future<void> save() => s.saveSettings();
    return Scaffold(appBar: AppBar(title: Text(context.tr('الملف والإعدادات', 'Profile and settings'))), body: ListView(padding: Pad.page, children: [
      Card(child: Padding(padding: const EdgeInsets.all(14), child: u == null
        ? Column(children: [Text(context.tr('أنت تستخدم التطبيق كضيف. بياناتك على هذا الهاتف فقط.', 'You are using the app as a guest. Your data stays on this phone.')), const SizedBox(height: 8), FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen())).then((_) => setState(() {})), child: Text(context.tr('تسجيل الدخول / إنشاء حساب', 'Sign in / Create account')))])
        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(u.displayName ?? '', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)), Text(u.email ?? ''),
            if (!u.emailVerified) Row(children: [Expanded(child: Text(context.tr('البريد غير مفعّل', 'Email not verified'))), TextButton(onPressed: () async { await AuthService.resendVerification(); if (context.mounted) snack(context, context.tr('أُرسل رابط التفعيل', 'Verification email sent')); }, child: Text(context.tr('أرسل', 'Send'))), TextButton(onPressed: () async { await AuthService.reload(); setState(() {}); }, child: Text(context.tr('تحديث', 'Refresh')))]),
            TextButton(onPressed: () async { await AuthService.logout(); setState(() {}); }, child: Text(context.tr('تسجيل الخروج', 'Sign out'))),
          ]))),
      Section(context.tr('التفضيلات', 'Preferences'), Column(children: [
        DropdownButtonFormField<String>(initialValue: st.lang, decoration: InputDecoration(labelText: context.tr('اللغة', 'Language')), items: const [DropdownMenuItem(value: 'ar', child: Text('العربية')), DropdownMenuItem(value: 'en', child: Text('English'))], onChanged: (v) { st.lang = v!; save(); }),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(initialValue: st.themeMode, decoration: InputDecoration(labelText: context.tr('المظهر', 'Theme')), items: [DropdownMenuItem(value: 'system', child: Text(context.tr('النظام', 'System'))), DropdownMenuItem(value: 'light', child: Text(context.tr('فاتح', 'Light'))), DropdownMenuItem(value: 'dark', child: Text(context.tr('داكن', 'Dark')))], onChanged: (v) { st.themeMode = v!; save(); }),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(initialValue: st.areaUnit, decoration: InputDecoration(labelText: context.tr('وحدة المساحة', 'Area unit')), items: [DropdownMenuItem(value: 'feddan', child: Text(context.tr('فدان', 'Feddan'))), DropdownMenuItem(value: 'hectare', child: Text(context.tr('هكتار', 'Hectare'))), DropdownMenuItem(value: 'm2', child: Text(context.tr('م²', 'm²')))], onChanged: (v) { st.areaUnit = v!; save(); }),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(initialValue: st.tempUnit, decoration: InputDecoration(labelText: context.tr('وحدة الحرارة', 'Temperature unit')), items: const [DropdownMenuItem(value: 'c', child: Text('°C')), DropdownMenuItem(value: 'f', child: Text('°F'))], onChanged: (v) { st.tempUnit = v!; save(); }),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(initialValue: st.role, decoration: InputDecoration(labelText: context.tr('دورك', 'Your role')), items: [for (final r in ['farmer', 'student', 'researcher', 'gardener', 'business', 'institution', 'other']) DropdownMenuItem(value: r, child: Text(r))], onChanged: (v) { st.role = v!; save(); }),
        Row(children: [Expanded(child: Text(context.tr('حجم الخط', 'Text size'))), Expanded(flex: 2, child: Slider(value: st.textScale, min: 0.85, max: 1.5, onChanged: (v) { st.textScale = v; save(); }))]),
        SwitchListTile(title: Text(context.tr('تباين عال', 'High contrast')), value: st.highContrast, onChanged: (v) { st.highContrast = v; save(); }),
      ])),
      Section(context.tr('الإشعارات', 'Notifications'), Column(children: [
        SwitchListTile(title: Text(context.tr('تذكير الري', 'Irrigation reminders')), value: st.notifIrrigation, onChanged: (v) { st.notifIrrigation = v; save(); }),
        SwitchListTile(title: Text(context.tr('تذكير الفحص', 'Inspection reminders')), value: st.notifInspection, onChanged: (v) { st.notifInspection = v; save(); }),
        SwitchListTile(title: Text(context.tr('تنبيهات الطقس', 'Weather alerts')), value: st.notifWeather, onChanged: (v) { st.notifWeather = v; save(); }),
        SwitchListTile(title: Text(context.tr('المهام', 'Tasks')), value: st.notifTasks, onChanged: (v) { st.notifTasks = v; save(); }),
      ])),
      Section(context.tr('بياناتك', 'Your data'), Column(children: [
        OutlinedButton.icon(onPressed: () async {
          final dir = await getTemporaryDirectory();
          final f = File('${dir.path}/agrivision_data.json');
          await f.writeAsString(s.exportJson());
          await Share.shareXFiles([XFile(f.path)]);
        }, icon: const Icon(Icons.download), label: Text(context.tr('تصدير بياناتي (JSON)', 'Export my data (JSON)'))),
        const SizedBox(height: 8),
        OutlinedButton.icon(onPressed: () async {
          final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: Text(c.tr('مسح كل البيانات؟', 'Wipe all data?')), content: Text(c.tr('سيُمسح كل شيء على هذا الهاتف.', 'Everything on this phone will be erased.')), actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.tr('إلغاء', 'Cancel'))), TextButton(onPressed: () => Navigator.pop(c, true), child: Text(c.tr('مسح', 'Wipe')))]));
          if (ok == true) await s.wipeAll();
        }, icon: const Icon(Icons.delete_sweep), label: Text(context.tr('مسح بيانات الهاتف', 'Wipe data on this phone'))),
        if (u != null) ...[const SizedBox(height: 8), OutlinedButton.icon(onPressed: () async {
          final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: Text(c.tr('حذف الحساب؟', 'Delete account?')), content: Text(c.tr('لا يمكن التراجع. قد يطلب منك تسجيل الدخول من جديد.', 'This cannot be undone. You may be asked to sign in again.')), actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.tr('إلغاء', 'Cancel'))), TextButton(onPressed: () => Navigator.pop(c, true), child: Text(c.tr('حذف', 'Delete')))]));
          if (ok != true) return;
          try { await AuthService.deleteAccount(); setState(() {}); } catch (e) { if (context.mounted) snack(context, AuthService.message(e, context.isAr)); }
        }, icon: const Icon(Icons.person_off), label: Text(context.tr('حذف الحساب', 'Delete account')))],
      ])),
    ]));
  }
}
