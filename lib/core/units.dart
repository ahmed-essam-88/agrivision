import 'package:flutter/material.dart';
import 'i18n.dart';
import 'models.dart';

const feddanM2 = 4200.83;
const hectareM2 = 10000.0;

double areaToUnit(double m2, String unit) => switch (unit) { 'feddan' => m2 / feddanM2, 'hectare' => m2 / hectareM2, _ => m2 };
double areaFromUnit(double v, String unit) => switch (unit) { 'feddan' => v * feddanM2, 'hectare' => v * hectareM2, _ => v };
String areaLabel(BuildContext c, String unit) => switch (unit) { 'feddan' => c.tr('فدان', 'feddan'), 'hectare' => c.tr('هكتار', 'ha'), _ => c.tr('م²', 'm²') };
String fmtArea(BuildContext c, double m2, AppSettings s) => '${arDigits(areaToUnit(m2, s.areaUnit).toStringAsFixed(2), c.isAr)} ${areaLabel(c, s.areaUnit)}';
String fmtTemp(BuildContext c, double celsius, AppSettings s) {
  final v = s.tempUnit == 'f' ? celsius * 9 / 5 + 32 : celsius;
  return '${arDigits(v.toStringAsFixed(0), c.isAr)}°${s.tempUnit == 'f' ? 'F' : 'C'}';
}

const soils = {
  'sandy': ['رملية', 'Sandy'], 'loam': ['طميية', 'Loam'], 'clay': ['طينية', 'Clay'], 'silt': ['غرينية', 'Silt'],
};
const irrMethods = {
  'drip': ['تنقيط', 'Drip'], 'sprinkler': ['رش', 'Sprinkler'], 'surface': ['غمر / سطحي', 'Surface / flood'], 'manual': ['يدوي (خرطوم)', 'Manual (hose)'],
};
const activityTypes = {
  'irrigation': ['ري', 'Irrigation', Icons.water_drop],
  'fertilizing': ['تسميد', 'Fertilizing', Icons.science],
  'spraying': ['رش / مكافحة', 'Spraying / pest control', Icons.pest_control],
  'weeding': ['إزالة حشائش', 'Weeding', Icons.cleaning_services],
  'pruning': ['تقليم', 'Pruning', Icons.content_cut],
  'inspection': ['فحص', 'Inspection', Icons.visibility],
  'observation': ['ملاحظة', 'Observation', Icons.edit_note],
  'planting': ['زراعة', 'Planting', Icons.grass],
  'harvest': ['حصاد', 'Harvest', Icons.shopping_basket],
  'other': ['أخرى', 'Other', Icons.more_horiz],
};
