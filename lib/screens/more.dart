import 'package:flutter/material.dart';
import '../core/i18n.dart';
import 'analytics.dart';
import 'assistant.dart';
import 'community.dart';
import 'irrigation_screen.dart';
import 'library.dart';
import 'model_info.dart';
import 'profile.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});
  @override
  Widget build(BuildContext context) {
    Widget item(IconData i, String t, String sub, Widget w) => ListTile(leading: Icon(i), title: Text(t), subtitle: Text(sub), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => w)));
    return Scaffold(appBar: AppBar(title: Text(context.tr('المزيد', 'More'))), body: ListView(children: [
      item(Icons.water_drop, context.tr('مخطط الري', 'Irrigation planner'), context.tr('تقدير احتياج الماء لمحاصيلك', 'Estimate water needs'), const IrrigationScreen()),
      item(Icons.menu_book, context.tr('المكتبة', 'Library'), context.tr('محاصيل ومقالات', 'Crops and articles'), const LibraryScreen()),
      item(Icons.chat_bubble_outline, context.tr('المساعد الزراعي', 'Farm assistant'), context.tr('بحث في معلومات التطبيق', 'Search the app knowledge'), const AssistantScreen()),
      item(Icons.bar_chart, context.tr('التحليلات والتقارير', 'Analytics and reports'), context.tr('رسوم وPDF', 'Charts and PDF'), const AnalyticsScreen()),
      item(Icons.forum_outlined, context.tr('المجتمع', 'Community'), context.tr('أسئلة وتجارب المزارعين', 'Farmer questions and experiences'), const CommunityScreen()),
      item(Icons.fact_check_outlined, context.tr('عن نموذج التشخيص', 'About the diagnosis model'), context.tr('الدقة الحقيقية وحدودها', 'Real accuracy and limits'), const ModelInfoScreen()),
      item(Icons.person_outline, context.tr('الملف والإعدادات', 'Profile and settings'), context.tr('الحساب واللغة والبيانات', 'Account, language, data'), const ProfileScreen()),
      ListTile(leading: const Icon(Icons.code), title: Text(context.tr('المطوّر', 'Developer')), subtitle: const Text('احمد عصام محمد توفيق حسن')),
    ]));
  }
}
