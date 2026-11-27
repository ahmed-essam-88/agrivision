import '../core/models.dart';
import '../data/knowledge.dart';
import 'weather.dart';

/// Simplified FAO-56 water balance. Everything here is an ESTIMATE.
/// ETc = ET0 x Kc. Effective rain = 80% of rain (simplification). Soil supplies a limited
/// amount of readily available water before the crop should be irrigated again.
class SoilProfile {
  final double raw; // readily available water in root zone, mm (typical, rough)
  const SoilProfile(this.raw);
}

const soilProfiles = <String, SoilProfile>{
  'sandy': SoilProfile(20),
  'loam': SoilProfile(35),
  'clay': SoilProfile(50),
  'silt': SoilProfile(40),
};

const irrigationEfficiency = <String, double>{
  'drip': 0.90, 'sprinkler': 0.75, 'surface': 0.60, 'manual': 0.70,
};

class IrrDay {
  final DateTime date;
  final double etc, rain, depletion;
  final bool irrigate;
  final double net, gross;
  IrrDay(this.date, this.etc, this.rain, this.depletion, this.irrigate, this.net, this.gross);
}

class IrrigationPlan {
  final List<IrrDay> days;
  final double kcToday;
  final String stage;
  final int ageDays;
  final double startDepletion;
  final double sevenDayNet, sevenDayGross, sevenDayLiters;
  IrrigationPlan(this.days, this.kcToday, this.stage, this.ageDays, this.startDepletion,
      this.sevenDayNet, this.sevenDayGross, this.sevenDayLiters);
}

class IrrigationEngine {
  static double _rain(DayWx d) => d.rain * 0.8;

  /// [manualMoisture] is the user's own estimate (0 = bone dry, 100 = field capacity).
  static IrrigationPlan plan({
    required CropInfo crop,
    required FarmCrop fc,
    required Farm farm,
    required WxBundle wx,
    double efficiencyOverride = 0,
    double? rawOverride,
  }) {
    final raw = rawOverride ?? soilProfiles[farm.soil]?.raw ?? 35;
    final eff = efficiencyOverride > 0 ? efficiencyOverride : (irrigationEfficiency[farm.irrigation] ?? 0.7);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final age = today.difference(DateTime(fc.planted.year, fc.planted.month, fc.planted.day)).inDays;

    // Starting depletion today.
    double depl;
    if (fc.manualMoisture != null) {
      depl = raw * (1 - (fc.manualMoisture!.clamp(0, 100)) / 100);
    } else if (fc.lastIrrigation != null) {
      final last = DateTime(fc.lastIrrigation!.year, fc.lastIrrigation!.month, fc.lastIrrigation!.day);
      depl = 0;
      for (final d in wx.days) {
        if (d.date.isAfter(last) && d.date.isBefore(today)) {
          final kc = crop.kcAt(d.date.difference(DateTime(fc.planted.year, fc.planted.month, fc.planted.day)).inDays);
          depl += (d.et0 * kc - _rain(d)).clamp(-raw, 99);
          if (depl < 0) depl = 0;
        }
      }
      depl = depl.clamp(0, raw * 1.5);
    } else {
      depl = raw * 0.5; // unknown: assume half used
    }
    final startDepl = depl;

    final out = <IrrDay>[];
    double net7 = 0, gross7 = 0;
    for (final d in wx.future.take(7)) {
      final dayAge = d.date.difference(DateTime(fc.planted.year, fc.planted.month, fc.planted.day)).inDays;
      final kc = crop.kcAt(dayAge);
      final etc = d.et0 * kc;
      final rain = _rain(d);
      depl += etc - rain;
      if (depl < 0) depl = 0;
      var irrigate = false;
      double net = 0, gross = 0;
      if (depl >= raw) {
        irrigate = true;
        net = depl;
        gross = net / eff;
        net7 += net;
        gross7 += gross;
        depl = 0;
      }
      out.add(IrrDay(d.date, etc, rain, depl, irrigate, net, gross));
    }
    final area = farm.areaM2;
    // 1 mm over 1 m2 = 1 liter.
    final liters = gross7 * area;
    return IrrigationPlan(out, crop.kcAt(age), crop.stageName(age, false), age, startDepl, net7, gross7, liters);
  }
}
