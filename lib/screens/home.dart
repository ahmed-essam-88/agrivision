import 'package:flutter/material.dart';
import '../core/i18n.dart';
import '../core/store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class HomeScreen extends StatelessWidget {
  final void Function(int) onGo;
  const HomeScreen({super.key, required this.onGo});
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final name = s.userName.isEmpty ? '' : ' ${s.userName}';
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: Pad.page, children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.forest, AppColors.green]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(context.tr('أهلا$name', 'Hello$name'), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(context.tr('ماذا تريد أن تفعل اليوم؟', 'What would you like to do today?'), style: const TextStyle(color: Color(0xFFD6EBC6))),
                ]),
              ),
              const AppLogo(size: 64),
            ]),
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.45,
            children: [
              Stat(Icons.landscape, '${s.farms.length}', context.tr('مزارع', 'Farms')),
              Stat(Icons.grass, '${s.crops.where((c) => c.status == 'growing').length}', context.tr('محاصيل نشطة', 'Active crops'), color: AppColors.fresh),
              Stat(Icons.document_scanner, '${s.analyses.length}', context.tr('فحوصات', 'Plant checks'), color: AppColors.clay),
              Stat(Icons.water_drop, '${s.irrigations.length}', context.tr('ريات مسجلة', 'Irrigations logged'), color: AppColors.info),
            ],
          ),
          Section(context.tr('إجراءات سريعة', 'Quick actions'), Column(children: [
            _action(context, Icons.document_scanner, context.tr('افحص نباتا', 'Check a plant'), context.tr('صور ورقة واحصل على اقتراح', 'Photograph a leaf and get a suggestion'), () => onGo(1)),
            const SizedBox(height: 8),
            _action(context, Icons.landscape, context.tr('مزارعي ومحاصيلي', 'My farms and crops'), context.tr('أضف مزرعة وسجل الأنشطة', 'Add a farm and log activities'), () => onGo(2)),
            const SizedBox(height: 8),
            _action(context, Icons.wb_sunny, context.tr('الطقس والري', 'Weather and irrigation'), context.tr('توقعات 7 أيام وخطة ري تقديرية', '7-day forecast and an estimated irrigation plan'), () => onGo(3)),
          ])),
          const SizedBox(height: 12),
          Banner2(context.tr('AgriVision أداة مساعدة للتعلم واتخاذ القرار وليست بديلا عن المهندس الزراعي.',
              'AgriVision is a learning and decision-support tool. It does not replace an agricultural expert.'), color: AppColors.info),
        ]),
      ),
    );
  }

  Widget _action(BuildContext c, IconData i, String t, String sub, VoidCallback f) => Card(
        child: ListTile(
          leading: CircleAvatar(backgroundColor: AppColors.fresh.withValues(alpha: 0.2), child: Icon(i, color: AppColors.green)),
          title: Text(t, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(sub),
          trailing: Icon(c.isAr ? Icons.chevron_left : Icons.chevron_right),
          onTap: f,
        ),
      );
}
