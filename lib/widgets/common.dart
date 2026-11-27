import 'package:flutter/material.dart';
import '../core/i18n.dart';
import '../core/theme.dart';

class Pad {
  static const page = EdgeInsets.fromLTRB(16, 8, 16, 24);
}

class Section extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailing;
  const Section(this.title, this.child, {super.key, this.trailing});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
          child: Row(children: [
            Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17))),
            if (trailing != null) trailing!,
          ]),
        ),
        child,
      ]);
}

class Empty extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final Widget? action;
  const Empty(this.icon, this.title, this.subtitle, {super.key, this.action});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 84, height: 84,
              decoration: BoxDecoration(color: AppColors.fresh.withValues(alpha: 0.18), shape: BoxShape.circle),
              child: Icon(icon, size: 40, color: AppColors.green),
            ),
            const SizedBox(height: 16),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            const SizedBox(height: 6),
            Text(subtitle, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).hintColor)),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ]),
        ),
      );
}

class Banner2 extends StatelessWidget {
  final String text;
  final Color color;
  final IconData icon;
  const Banner2(this.text, {super.key, this.color = AppColors.warn, this.icon = Icons.info_outline});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.4))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13, height: 1.45))),
        ]),
      );
}

class EstimateNote extends StatelessWidget {
  const EstimateNote({super.key});
  @override
  Widget build(BuildContext context) => Banner2(
      context.tr('هذه تقديرات حسابية وليست قياسات حقيقية من حقلك.', 'These are calculated estimates, not measurements from your field.'));
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  const Pill(this.text, this.color, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
      );
}

class Stat extends StatelessWidget {
  final IconData icon;
  final String value, label;
  final Color color;
  const Stat(this.icon, this.value, this.label, {super.key, this.color = AppColors.green});
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 22)),
            Text(label, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
          ]),
        ),
      );
}

void snack(BuildContext c, String m) =>
    ScaffoldMessenger.of(c)..hideCurrentSnackBar()..showSnackBar(SnackBar(content: Text(m)));

Future<bool> confirm(BuildContext c, String title, String body) async {
  final r = await showDialog<bool>(
      context: c,
      builder: (ctx) => AlertDialog(title: Text(title), content: Text(body), actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.tr('إلغاء', 'Cancel'))),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(ctx.tr('تأكيد', 'Confirm'))),
          ]));
  return r ?? false;
}

class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 96});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.24),
        child: Image.asset('assets/icon/icon.png', width: size, height: size),
      );
}

String fmtDate(BuildContext c, DateTime d) {
  final s = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  return arDigits(s, c.isAr);
}

String fmtNum(BuildContext c, double v, [int dp = 1]) => arDigits(v.toStringAsFixed(dp), c.isAr);
