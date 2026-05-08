import 'dart:math';

import 'package:flutter/material.dart';

void main() {
  runApp(const BabyCoatCheckApp());
}

class BabyCoatCheckApp extends StatelessWidget {
  const BabyCoatCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Baby Coat Check',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5B7CFA),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F4EF),
        textTheme: const TextTheme(
          displaySmall: TextStyle(fontWeight: FontWeight.w800),
          headlineMedium: TextStyle(fontWeight: FontWeight.w800),
          titleLarge: TextStyle(fontWeight: FontWeight.w800),
          titleMedium: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      home: const HomePage(),
    );
  }
}

enum BabyAgeGroup {
  newborn,
  infant,
  toddler,
}

extension BabyAgeGroupLabel on BabyAgeGroup {
  String get label {
    switch (this) {
      case BabyAgeGroup.newborn:
        return '0–3 months';
      case BabyAgeGroup.infant:
        return '3–12 months';
      case BabyAgeGroup.toddler:
        return '1–3 years';
    }
  }

  String get helperText {
    switch (this) {
      case BabyAgeGroup.newborn:
        return 'More cautious with wind, cold, and heat.';
      case BabyAgeGroup.infant:
        return 'Use simple layers and check comfort often.';
      case BabyAgeGroup.toddler:
        return 'Good for walking, but still check hands, neck, and energy.';
    }
  }
}

class WeatherSnapshot {
  const WeatherSnapshot({
    required this.temperatureF,
    required this.feelsLikeF,
    required this.windMph,
    required this.condition,
    required this.isPrecipitating,
  });

  final int temperatureF;
  final int feelsLikeF;
  final int windMph;
  final String condition;
  final bool isPrecipitating;
}

class OutfitRecommendation {
  const OutfitRecommendation({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.checklist,
    required this.warning,
    required this.accentIcon,
  });

  final String title;
  final String subtitle;
  final String badge;
  final List<String> checklist;
  final String warning;
  final IconData accentIcon;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _zipController = TextEditingController();
  BabyAgeGroup _selectedAge = BabyAgeGroup.infant;
  WeatherSnapshot? _weather;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _zipController.dispose();
    super.dispose();
  }

  Future<void> _checkByZip() async {
    final zip = _zipController.text.trim();
    if (zip.isEmpty) {
      setState(() {
        _error = 'Enter a ZIP code first.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    final weather = await WeatherService.fetchMockWeather(zip: zip);

    setState(() {
      _weather = weather;
      _isLoading = false;
    });
  }

  Future<void> _checkDemoWeather() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final weather = await WeatherService.fetchMockWeather(zip: '01960');

    setState(() {
      _weather = weather;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final recommendation = _weather == null
        ? null
        : RecommendationEngine.build(
            weather: _weather!,
            ageGroup: _selectedAge,
          );

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
              children: [
                const _HeroHeader(),
                const SizedBox(height: 20),
                _AgeSelector(
                  selectedAge: _selectedAge,
                  onChanged: (value) {
                    setState(() {
                      _selectedAge = value;
                    });
                  },
                ),
                const SizedBox(height: 16),
                _WeatherInputCard(
                  zipController: _zipController,
                  isLoading: _isLoading,
                  error: _error,
                  onCheckZip: _checkByZip,
                  onUseDemo: _checkDemoWeather,
                ),
                const SizedBox(height: 16),
                if (_weather == null)
                  const _EmptyStateCard()
                else ...[
                  _WeatherSummaryCard(weather: _weather!),
                  const SizedBox(height: 16),
                  _RecommendationCard(recommendation: recommendation!),
                ],
                const SizedBox(height: 16),
                const _SafetyCard(),
                const SizedBox(height: 16),
                const _ProductRuleCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFECEFFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFE5EAFF),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Baby Walk Weather Helper',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF3447A3),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Should baby wear a coat right now?',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  height: 1.02,
                  color: const Color(0xFF151827),
                ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Enter your ZIP code and get a simple outfit recommendation for a stroller walk. No account. No feed. Just the answer.',
            style: TextStyle(
              fontSize: 17,
              height: 1.45,
              color: Color(0xFF4B5563),
            ),
          ),
        ],
      ),
    );
  }
}

class _AgeSelector extends StatelessWidget {
  const _AgeSelector({
    required this.selectedAge,
    required this.onChanged,
  });

  final BabyAgeGroup selectedAge;
  final ValueChanged<BabyAgeGroup> onChanged;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Child age', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: BabyAgeGroup.values.map((age) {
              final selected = age == selectedAge;
              return ChoiceChip(
                label: Text(age.label),
                selected: selected,
                onSelected: (_) => onChanged(age),
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : const Color(0xFF1F2937),
                ),
                selectedColor: const Color(0xFF5B7CFA),
                backgroundColor: const Color(0xFFF3F4F6),
                side: BorderSide.none,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Text(
            selectedAge.helperText,
            style: const TextStyle(color: Color(0xFF6B7280), height: 1.35),
          ),
        ],
      ),
    );
  }
}

class _WeatherInputCard extends StatelessWidget {
  const _WeatherInputCard({
    required this.zipController,
    required this.isLoading,
    required this.error,
    required this.onCheckZip,
    required this.onUseDemo,
  });

  final TextEditingController zipController;
  final bool isLoading;
  final String? error;
  final VoidCallback onCheckZip;
  final VoidCallback onUseDemo;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Check outside', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: zipController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'ZIP code',
              hintText: 'Example: 01960',
              prefixIcon: const Icon(Icons.location_on_outlined),
              filled: true,
              fillColor: const Color(0xFFF9FAFB),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
            onSubmitted: (_) => onCheckZip(),
          ),
          if (error != null) ...[
            const SizedBox(height: 8),
            Text(
              error!,
              style: const TextStyle(
                color: Color(0xFFB42318),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: isLoading ? null : onCheckZip,
                  icon: isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check_circle_outline),
                  label: Text(isLoading ? 'Checking...' : 'Check outfit'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: isLoading ? null : onUseDemo,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Text('Demo'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  const _EmptyStateCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF151827),
        borderRadius: BorderRadius.circular(28),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.child_friendly, color: Colors.white, size: 34),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Fast answer, not a parenting lecture.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Use this before a stroller walk when you are not sure if baby needs a coat, hat, blanket, or lighter layer.',
                  style: TextStyle(
                    color: Color(0xFFD1D5DB),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherSummaryCard extends StatelessWidget {
  const _WeatherSummaryCard({required this.weather});

  final WeatherSnapshot weather;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF2CC),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(Icons.wb_cloudy_outlined, size: 32),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${weather.temperatureF}°F, feels like ${weather.feelsLikeF}°F',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  '${weather.condition} • Wind ${weather.windMph} mph',
                  style: const TextStyle(color: Color(0xFF6B7280)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.recommendation});

  final OutfitRecommendation recommendation;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 22,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F9EF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(recommendation.accentIcon, size: 30),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recommendation.badge.toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFF2563EB),
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      recommendation.title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            recommendation.subtitle,
            style: const TextStyle(
              fontSize: 16,
              height: 1.45,
              color: Color(0xFF4B5563),
            ),
          ),
          const SizedBox(height: 18),
          Text('What to wear', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          ...recommendation.checklist.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_circle, color: Color(0xFF16A34A), size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(fontSize: 16, height: 1.25),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFFED7AA)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, color: Color(0xFFC2410C)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    recommendation.warning,
                    style: const TextStyle(
                      color: Color(0xFF7C2D12),
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SafetyCard extends StatelessWidget {
  const _SafetyCard();

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.health_and_safety_outlined),
              const SizedBox(width: 8),
              Text('Safety notes', style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: 12),
          const _SafetyLine('Use this as general guidance, not medical advice.'),
          const _SafetyLine('Do not buckle baby into a car seat wearing a bulky coat.'),
          const _SafetyLine('Check baby’s neck or chest after 10 minutes.'),
          const _SafetyLine('Watch for overheating, low energy, shivering, or cold skin.'),
        ],
      ),
    );
  }
}

class _SafetyLine extends StatelessWidget {
  const _SafetyLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Expanded(child: Text(text, style: const TextStyle(height: 1.35))),
        ],
      ),
    );
  }
}

class _ProductRuleCard extends StatelessWidget {
  const _ProductRuleCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Text(
        'Product rule: this tool should stay focused on one job — translating today’s weather into a simple baby outfit suggestion.',
        style: TextStyle(
          color: Color(0xFF1E3A8A),
          height: 1.35,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class WeatherService {
  static Future<WeatherSnapshot> fetchMockWeather({required String zip}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));

    final seed = zip.codeUnits.fold<int>(0, (sum, code) => sum + code);
    final random = Random(seed);
    final temp = 28 + random.nextInt(48);
    final wind = 2 + random.nextInt(18);
    final feelsLike = temp - max(0, (wind / 4).round());
    final conditions = ['Clear', 'Cloudy', 'Light rain', 'Breezy', 'Snow flurries'];
    final condition = conditions[random.nextInt(conditions.length)];

    return WeatherSnapshot(
      temperatureF: temp,
      feelsLikeF: feelsLike,
      windMph: wind,
      condition: condition,
      isPrecipitating: condition.contains('rain') || condition.contains('Snow'),
    );
  }
}

class RecommendationEngine {
  static OutfitRecommendation build({
    required WeatherSnapshot weather,
    required BabyAgeGroup ageGroup,
  }) {
    var feels = weather.feelsLikeF;

    if (ageGroup == BabyAgeGroup.newborn) {
      feels -= 3;
    }

    if (weather.windMph >= 15) {
      feels -= 4;
    }

    if (weather.isPrecipitating) {
      feels -= 3;
    }

    if (feels >= 75) {
      return OutfitRecommendation(
        badge: 'Warm outside',
        title: 'No jacket',
        subtitle: 'It feels warm enough outside. Keep baby lightly dressed and avoid overheating.',
        accentIcon: Icons.wb_sunny_outlined,
        checklist: [
          'Light cotton outfit',
          'Sun hat if sunny',
          'Stroller shade or canopy',
          'Water for parent and breaks in shade',
        ],
        warning: 'Heat can sneak up fast. Check baby’s neck or chest for sweat and avoid direct sun.',
      );
    }

    if (feels >= 65) {
      return OutfitRecommendation(
        badge: 'Mild weather',
        title: 'Light layer',
        subtitle: 'A light extra layer should be enough for a comfortable stroller walk.',
        accentIcon: Icons.checkroom_outlined,
        checklist: [
          'Short or long sleeve outfit',
          'Light sweater or thin hoodie if baby runs cool',
          'Socks or soft shoes',
          'Small blanket available, not necessarily on baby',
        ],
        warning: 'Do not overbundle. If baby feels sweaty at the neck, remove a layer.',
      );
    }

    if (feels >= 55) {
      return OutfitRecommendation(
        badge: 'Cool weather',
        title: 'Light jacket',
        subtitle: 'It is cool enough that baby will likely be more comfortable with a light jacket or sweater.',
        accentIcon: Icons.dry_cleaning_outlined,
        checklist: [
          'Long sleeve base layer',
          'Pants',
          'Socks',
          'Light jacket or fleece',
          'Thin hat if windy',
        ],
        warning: 'Use the jacket for the walk, but remove bulky layers before buckling into a car seat.',
      );
    }

    if (feels >= 45) {
      return OutfitRecommendation(
        badge: 'Chilly weather',
        title: 'Warm layer',
        subtitle: 'This is chilly for a baby, especially in wind. Add a warm layer and bring a stroller blanket.',
        accentIcon: Icons.ac_unit_outlined,
        checklist: [
          'Long sleeve base layer',
          'Warm pants',
          'Socks or booties',
          'Fleece or warm jacket',
          'Hat over ears',
          'Stroller blanket',
        ],
        warning: 'Check baby’s chest or neck after 10 minutes. Hands and cheeks can feel cool before baby is actually too cold.',
      );
    }

    if (feels >= 32) {
      return OutfitRecommendation(
        badge: 'Cold weather',
        title: 'Warm coat',
        subtitle: 'Use winter layers and keep the walk shorter. Wind and damp weather matter more at this temperature.',
        accentIcon: Icons.severe_cold_outlined,
        checklist: [
          'Warm base layer',
          'Pants or fleece layer',
          'Warm coat for stroller walk',
          'Hat over ears',
          'Mittens',
          'Warm socks or booties',
          'Stroller blanket',
        ],
        warning: 'No bulky coat in the car seat. Buckle baby first, then place a blanket over the harness.',
      );
    }

    if (feels >= 15) {
      return OutfitRecommendation(
        badge: 'Very cold',
        title: 'Full winter gear',
        subtitle: 'Only do a short walk if needed. Cover head, hands, and feet carefully.',
        accentIcon: Icons.warning_amber_rounded,
        checklist: [
          'Warm base layer',
          'Fleece or insulated middle layer',
          'Winter coat or bunting for stroller only',
          'Hat over ears',
          'Mittens',
          'Warm socks or booties',
          'Heavy stroller blanket',
        ],
        warning: 'Keep the walk short and watch closely for cold skin, low energy, or discomfort.',
      );
    }

    return OutfitRecommendation(
      badge: 'Extreme cold',
      title: 'Skip walk',
      subtitle: 'It feels too cold for a casual baby walk. Stay inside unless the trip is necessary.',
      accentIcon: Icons.do_not_disturb_on_outlined,
      checklist: [
        'Stay inside if possible',
        'Use full winter gear only for necessary trips',
        'Cover head, hands, and feet',
        'Keep outdoor time very short',
      ],
      warning: 'For newborns or medically fragile children, be extra cautious and follow your pediatrician’s guidance.',
    );
  }
}
