# Baby Coat Check

A lean Flutter Web MVP for a parent-focused microtool:

> Should baby wear a coat right now?

The app is intentionally simple. It has one main screen, an age selector, weather lookup, a recommendation card, an outfit checklist, and safety notes.

## How to run

1. Install Flutter:
   https://docs.flutter.dev/get-started/install

2. Create a Flutter project:

```powershell
cd C:\Sites
flutter create baby_coat_check
cd baby_coat_check
```

3. Copy these files over the generated project:

```text
pubspec.yaml
lib/main.dart
```

4. Install packages:

```powershell
flutter pub get
```

5. Run in Chrome:

```powershell
flutter run -d chrome
```

6. Build for web:

```powershell
flutter build web
```

The static website output will be in:

```text
build/web
```

## Important note

This MVP uses a mock weather fallback so the UI works immediately. The `WeatherService` class is written so you can connect a real weather API later.

Good future APIs:

- Open-Meteo
- Tomorrow.io
- WeatherAPI
- OpenWeather

## MVP rules

Keep it focused:

- No login
- No parenting feed
- No forums
- No baby tracker
- No AI chat
- No medical claims
- No bloated onboarding

The main value is fast translation:

> Weather says 47°F and windy. The app says light jacket, hat, and blanket.
