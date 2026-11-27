import 'package:flutter/material.dart';
import '../app_theme.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'TƏLİMAT VƏ QAYDALAR',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, color: AppTheme.gold),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [Color(0xFF1E2836), Color(0xFF111822), Color(0xFF080C12)],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            _buildSection(
              title: '🎮 İdarəetmə Qaydaları',
              color: AppTheme.gold,
              content: [
                '• Siçan Hərəkəti / Barmaq Toxunuşu: Mərkəzdəki daş qurbağanı 360 dərəcə istiqamətləndirir.',
                '• Sol Düymə / Toxunma: Qurbağanın ağzındakı qiymətli daşı hədəfə atır.',
                '• Sağ Düymə / Boşluq (Space) / Qurbağaya toxunma: Ağızdakı aktiv daşla arxadakı ehtiyat daşın yerini dəyişir.',
                '• P və ya Esc Düyməsi: Oyunu fasiləyə (pause) verir.',
              ],
            ),
            const SizedBox(height: 16),

            _buildSection(
              title: '💥 Zəncir və Maqnit Qaytarılması (Rollback)',
              color: AppTheme.jade,
              content: [
                '• Eyni rəngdən olan ən azı 3 daşı yan-yana gətirdikdə onlar partlayır və məhv olur.',
                '• Bir qrup partladıqda yaranan boşluğun hər iki tərəfində eyni rəng qalarsa, arxadakı zəncir maqnit kimi geri çəkilərək birləşir!',
                '• Birləşmə zamanı yenidən 3 və ya daha çox daş toqquşarsa, möhtəşəm ardıcıl KOMBO (Combo x2, x3...) partlayışları yaranır və xallarınız qatlanır.',
              ],
            ),
            const SizedBox(height: 16),

            _buildSection(
              title: '🔮 Gücləndirici Daşlar (Power-Ups)',
              color: AppTheme.sapphire,
              content: [
                '• 💣 Bomba (Qara Glyph): Partladıqda ətrafındakı bütün daşları dağıdır.',
                '• ⏪ Geri Çəkilmə (Oxlar): Bütün zənciri kəllədən uzaqlaşdıraraq geriyə itələyir.',
                '• ❄️ Yavaşlama (Qar dənəsi): Zəncirin hərəkət sürətini 40%-ə endirir.',
                '• 🎯 Lazer Dəqiqlik (Nişangah): Uzaq məsafəyə dəqiq zərbələr üçün parlaq şüa açır.',
              ],
            ),
            const SizedBox(height: 16),

            _buildSection(
              title: '⭐ ZUMA Rejimi və Qələbə',
              color: AppTheme.cyan,
              content: [
                '• Hər dəqiq zərbə və kombo yuxarıdakı qızıl ZUMA şkalasını doldurur.',
                '• Şkala 100% olanda ZUMA rejimi elan olunur və arxadan yeni daşların çıxışı dayanır!',
                '• Cığırda qalan bütün daşları təmizlədikdə mərhələni qələbə və ulduzlarla tamamlayırsınız.',
                '• ⚠️ Diqqət: Zəncirin ilk daşı Qədim Kəllənin ağzına çatarsa, mərhələ məğlubiyyətlə bitir!',
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required Color color,
    required List<String> content,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.panelBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withAlpha(140), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 10),
          for (final line in content) ...[
            Text(
              line,
              style: const TextStyle(fontSize: 14, color: Color(0xFFE2E8F0), height: 1.45),
            ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}
