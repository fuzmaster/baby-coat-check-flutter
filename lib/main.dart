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
          seedColor: const Color(0xFFE88FA5),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFFFFAF7),
        textTheme: const TextTheme(
          displaySmall: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 34,
            height: 1.05,
          ),
          headlineMedium: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 30,
            height: 1.05,
          ),
          titleLarge: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 21,
            height: 1.15,
          ),
          titleMedium: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 17,
            height: 1.2,
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            height: 1.45,
            color: Color(0xFF5E6472),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: Color(0xFFFFE4DA)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: Color(0xFFE88FA5), width: 1.5),
          ),
          labelStyle: const TextStyle(color: Color(0xFF7A7283)),
          hintStyle: const TextStyle(color: Color(0xFFB0A7B7)),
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
    required this.reassurance,
    required this.badge,
    required this.checklist,
    required this.warning,
    required this.accentIcon,
  });

  final String title;
  final String subtitle;
  final String reassurance;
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
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFFAF7), Color(0xFFFFF1EB), Color(0xFFF9F5FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          children: [
            const Positioned(
              top: -80,
              left: -30,
              child: _BackdropOrb(
                size: 220,
                colors: [Color(0xFFFFD7C8), Color(0x00FFD7C8)],
              ),
            ),
            const Positioned(
              top: 180,
              right: -70,
              child: _BackdropOrb(
                size: 240,
                colors: [Color(0xFFE8D9FF), Color(0x00E8D9FF)],
              ),
            ),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                    children: [
                      const _HeroHeader(),
                      const SizedBox(height: 16),
                      if (_weather != null) ...[
                        _RecommendationCard(recommendation: recommendation!),
                        const SizedBox(height: 16),
                      ] else ...[
                        const _EmptyStateCard(),
                        const SizedBox(height: 16),
                      ],
                      _WeatherInputCard(
                        zipController: _zipController,
                        isLoading: _isLoading,
                        error: _error,
                        onCheckZip: _checkByZip,
                        onUseDemo: _checkDemoWeather,
                      ),
                      const SizedBox(height: 16),
                      _AgeSelector(
                        selectedAge: _selectedAge,
                        onChanged: (value) {
                          setState(() {
                            _selectedAge = value;
                          });
                        },
                      ),
                      if (_weather != null) ...[
                        const SizedBox(height: 16),
                        _WeatherSummaryCard(weather: _weather!),
                      ],
                      const SizedBox(height: 16),
                      const _SafetyCard(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackdropOrb extends StatelessWidget {
  const _BackdropOrb({
    required this.size,
    required this.colors,
  });

  final double size;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: colors),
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
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFFFF1E8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 28,
            offset: Offset(0, 14),
          ),
        ],
        border: Border.all(color: const Color(0xFFFFE4DA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE7DE),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Baby Coat Check',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF9C4F64),
                letterSpacing: 0.2,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Should baby wear a coat?',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: const Color(0xFF211C29),
                ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Quick stroller-walk guidance for tired parents: enter a ZIP code and get the simplest safe layer suggestion.',
            style: TextStyle(
              fontSize: 16,
              height: 1.5,
              color: Color(0xFF625A69),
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
                  color: selected
                      ? const Color(0xFF71293B)
                      : const Color(0xFF3A3343),
                ),
                selectedColor: const Color(0xFFFFD7C8),
                backgroundColor: const Color(0xFFFFF5F1),
                side: const BorderSide(color: Color(0xFFFFE4DA)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Text(
            selectedAge.helperText,
            style: Theme.of(context).textTheme.bodyLarge,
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
          Text('Check today\'s weather',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            'Use your ZIP code for a quick stroller-walk answer.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: zipController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'ZIP code',
              hintText: 'Example: 01960',
              prefixIcon: const Icon(Icons.location_on_outlined),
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
          FilledButton.icon(
            onPressed: isLoading ? null : onCheckZip,
            icon: isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_circle_outline),
            label: Text(isLoading ? 'Checking...' : 'Check outfit'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF211C29),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(56),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: isLoading ? null : onUseDemo,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF7A7283),
                minimumSize: const Size(88, 44),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Try demo weather'),
            ),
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
        gradient: const LinearGradient(
          colors: [Color(0xFF2D2438), Color(0xFF473451)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.stroller_outlined, color: Colors.white, size: 34),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'One quick answer for the walk.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Check the weather, glance at the outfit list, and keep the rest of your brainpower for the baby.',
                  style: TextStyle(
                    color: Color(0xFFE9DDF1),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0D9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.wb_cloudy_outlined,
                    size: 28, color: Color(0xFF8A5A12)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Right now: ${weather.temperatureF}°F',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _DetailPill(label: 'Feels like ${weather.feelsLikeF}°F'),
              _DetailPill(label: weather.condition),
              _DetailPill(label: 'Wind ${weather.windMph} mph'),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailPill extends StatelessWidget {
  const _DetailPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6F2),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFFFE4DA)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF625A69),
          fontWeight: FontWeight.w700,
        ),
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
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF8F4), Color(0xFFFFFFFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: const Color(0xFFFFDDCF)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 28,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Today\'s answer',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: const Color(0xFF9C4F64),
                ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE7DE),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(
                  recommendation.accentIcon,
                  size: 32,
                  color: const Color(0xFF71293B),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0EA),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        recommendation.badge,
                        style: const TextStyle(
                          color: Color(0xFF9C4F64),
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      recommendation.title,
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: const Color(0xFF211C29),
                              ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            recommendation.subtitle,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: 17,
                  color: const Color(0xFF4F4759),
                ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F2FF),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFDCD7FF)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.favorite_rounded,
                    size: 18,
                    color: Color(0xFF6D63C7),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    recommendation.reassurance,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF433D72),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('What to put on baby',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          ...recommendation.checklist.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_circle,
                      color: Color(0xFFDA6A7F), size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.32,
                        color: Color(0xFF2E2A36),
                      ),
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
              color: const Color(0xFFFFF4EC),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFFFD8C2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, color: Color(0xFFB85B24)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    recommendation.warning,
                    style: const TextStyle(
                      color: Color(0xFF7A3A19),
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
              Text('Safety notes',
                  style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: 12),
          const _SafetyLine('General guidance only, not medical advice.'),
          const _SafetyLine(
              'Do not buckle baby into a car seat wearing a bulky coat.'),
          const _SafetyLine(
              'Check baby\'s neck or chest after 10 minutes outside.'),
          const _SafetyLine(
              'Watch for sweating, shivering, cold skin, or low energy.'),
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
          const Text('• ',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Expanded(child: Text(text, style: const TextStyle(height: 1.35))),
        ],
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
        color: const Color(0xFFFFFEFD),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFFFE8DF)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 20,
            offset: Offset(0, 10),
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
    final windPenalty = max<int>(0, (wind / 4).round());
    final feelsLike = temp - windPenalty;
    final conditions = [
      'Clear',
      'Cloudy',
      'Light rain',
      'Breezy',
      'Snow flurries'
    ];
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
        badge: 'Warm and easy',
        title: 'Skip the coat',
        subtitle:
            'Baby likely does not need a coat for this walk. Keep clothes light and focus on staying cool.',
        reassurance: 'Good for a short stroller walk with shade and airflow.',
        accentIcon: Icons.wb_sunny_outlined,
        checklist: [
          'Light cotton outfit',
          'Sun hat if sunny',
          'Stroller shade or canopy',
          'Water for parent and breaks in shade',
        ],
        warning:
            'Heat can sneak up fast. Check baby’s neck or chest for sweat and avoid direct sun.',
      );
    }

    if (feels >= 65) {
      return OutfitRecommendation(
        badge: 'Mild weather',
        title: 'Bring one light layer',
        subtitle:
            'A simple extra layer should be enough if baby usually runs comfortable outside.',
        reassurance:
            'Good for a short stroller walk with one easy extra layer nearby.',
        accentIcon: Icons.checkroom_outlined,
        checklist: [
          'Short or long sleeve outfit',
          'Light sweater or thin hoodie if baby runs cool',
          'Socks or soft shoes',
          'Small blanket available, not necessarily on baby',
        ],
        warning:
            'Do not overbundle. If baby feels sweaty at the neck, remove a layer.',
      );
    }

    if (feels >= 55) {
      return OutfitRecommendation(
        badge: 'Cool outside',
        title: 'Baby should wear a light jacket today.',
        subtitle:
            'This is the range where most babies are happier with a light jacket or cozy sweater for the walk.',
        reassurance: 'Good for a short stroller walk with a light jacket on.',
        accentIcon: Icons.dry_cleaning_outlined,
        checklist: [
          'Long sleeve base layer',
          'Pants',
          'Socks',
          'Light jacket or fleece',
          'Thin hat if windy',
        ],
        warning:
            'Use the jacket for the walk, but remove bulky layers before buckling into a car seat.',
      );
    }

    if (feels >= 45) {
      return OutfitRecommendation(
        badge: 'Chilly weather',
        title: 'Yes, add a warm coat',
        subtitle:
            'It will feel chilly in the stroller, especially with wind. Add a warmer outer layer and bring a blanket.',
        reassurance:
            'Okay for a short stroller walk if baby stays bundled and dry.',
        accentIcon: Icons.ac_unit_outlined,
        checklist: [
          'Long sleeve base layer',
          'Warm pants',
          'Socks or booties',
          'Fleece or warm jacket',
          'Hat over ears',
          'Stroller blanket',
        ],
        warning:
            'Check baby’s chest or neck after 10 minutes. Hands and cheeks can feel cool before baby is actually too cold.',
      );
    }

    if (feels >= 32) {
      return OutfitRecommendation(
        badge: 'Cold weather',
        title: 'Definitely wear a warm coat',
        subtitle:
            'Use winter layers for the stroller and keep the walk on the shorter side, especially if it is windy or damp.',
        reassurance:
            'Short stroller walks only, with full cold-weather layers.',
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
        warning:
            'No bulky coat in the car seat. Buckle baby first, then place a blanket over the harness.',
      );
    }

    if (feels >= 15) {
      return OutfitRecommendation(
        badge: 'Very cold',
        title: 'Full winter gear only',
        subtitle:
            'Only do a short walk if you need to. Cover baby\'s head, hands, and feet carefully before heading out.',
        reassurance:
            'Best limited to a very short stroller walk only if necessary.',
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
        warning:
            'Keep the walk short and watch closely for cold skin, low energy, or discomfort.',
      );
    }

    return OutfitRecommendation(
      badge: 'Extreme cold',
      title: 'Skip the stroller walk',
      subtitle:
          'It feels too cold for a casual walk right now. Stay inside unless you truly need to go out.',
      reassurance: 'Better to wait for warmer weather if you can.',
      accentIcon: Icons.do_not_disturb_on_outlined,
      checklist: [
        'Stay inside if possible',
        'Use full winter gear only for necessary trips',
        'Cover head, hands, and feet',
        'Keep outdoor time very short',
      ],
      warning:
          'For newborns or medically fragile children, be extra cautious and follow your pediatrician’s guidance.',
    );
  }
}
