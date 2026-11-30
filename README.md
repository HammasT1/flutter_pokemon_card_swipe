<div align="center">

<img src="assets/readme/banner.svg" alt="Pokémon Swipe" width="100%">

<br>

<img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=600&size=20&duration=3000&pause=900&color=F9A825&center=true&vCenter=true&width=640&lines=Liquid+swipe+between+Pok%C3%A9mon+%E2%9A%A1;Animated+Pok%C3%A9dex+cards+%F0%9F%94%A5;Type+badges+and+base-stat+bars+%F0%9F%92%A7;Built+with+Flutter+%26+Dart+%F0%9F%8C%BF" alt="Typing animation">

<br><br>

[![CI](https://github.com/HammasT1/flutter_pokemon_card_swipe/actions/workflows/ci.yml/badge.svg)](https://github.com/HammasT1/flutter_pokemon_card_swipe/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.x-4FC3F7?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.6+-0288D1?style=for-the-badge&logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/Android%20%7C%20iOS-388E3C?style=for-the-badge&logo=android&logoColor=white)
![License](https://img.shields.io/badge/MIT-F9A825?style=for-the-badge)

[**⚡ View on GitHub**](https://github.com/HammasT1/flutter_pokemon_card_swipe) · [🐞 Report an issue](https://github.com/HammasT1/flutter_pokemon_card_swipe/issues)

<br>

<img src="assets/readme/divider.svg" width="100%" height="8" alt="">

<br>

<sub>
<img src="https://img.shields.io/badge/Electric-F9A825?style=flat-square" alt="Electric">
<img src="https://img.shields.io/badge/Fire-E64A19?style=flat-square" alt="Fire">
<img src="https://img.shields.io/badge/Water-1565C0?style=flat-square" alt="Water">
<img src="https://img.shields.io/badge/Grass-2E7D32?style=flat-square" alt="Grass">
<img src="https://img.shields.io/badge/Poison-7B1FA2?style=flat-square" alt="Poison">
</sub>

</div>

## 🎬 Preview

<div align="center">

<img src="assets/images/pokemon_flutter.gif" alt="Pokémon Swipe app preview" width="280">

</div>

## ✨ Features

| | Feature | Description |
|---|---|---|
| 🌊 | **Liquid swipe navigation** | Move between Pokémon with a fluid, liquid-reveal page transition and a Poké Ball swipe handle. |
| 🎬 | **Entry animations** | The name, badges, and image animate in when the app opens, and the button slides in on each new page. |
| 🪄 | **Swipe parallax** | The image, name, badges, button, and particles move at different speeds as you swipe, creating a sense of depth. |
| ✨ | **Type particles** | Sparks, embers, bubbles, leaves, and poison bubbles move behind each Pokémon to match its types. |
| 🏷️ | **Type badges** | Color-coded chips for each type, including dual types like Grass / Poison. |
| 📖 | **Pokédex dialog** | An animated card with type, ability, height, weight, and a short description. |
| 📊 | **Base-stat bars** | HP, Attack, Defense, and Speed bars that fill in when the Pokédex opens. |
| 🔘 | **Page indicator** | Dots show your position, and tapping one jumps straight to that Pokémon. |
| 🎨 | **Themed gradients** | Each Pokémon has its own background gradient that matches its type. |

## 📸 Screenshots

<div align="center">

<table>
  <tr>
    <td align="center"><b>Front Screen</b><br><img src="assets/images/pokemon_front_screen.png" alt="Front screen" width="200"></td>
    <td align="center"><b>Front Screen 2</b><br><img src="assets/images/pokemon_front_screen-2.png" alt="Front screen 2" width="200"></td>
    <td align="center"><b>Front Screen 3</b><br><img src="assets/images/pokemon_front_screen-3.png" alt="Front screen 3" width="200"></td>
    <td align="center"><b>Front Screen 4</b><br><img src="assets/images/pokemon_front_screen-4.png" alt="Front screen 4" width="200"></td>
  </tr>
  <tr>
    <td colspan="4" align="center"><b>Pokémon Card</b><br><img src="assets/images/pokemon_card-screen.png" alt="Pokémon card screen" width="200"></td>
  </tr>
</table>

</div>

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel)
- Android Studio with an Android emulator, or a physical device
- VS Code with the Flutter extension (optional)

### Run it

```bash
git clone https://github.com/HammasT1/flutter_pokemon_card_swipe.git
cd flutter_pokemon_card_swipe
flutter pub get
flutter run
```

In **VS Code**, pick your emulator in the status bar and press **F5** (or ▶ Run). The included `.vscode/launch.json` provides debug and profile configurations.

### Download the APK

Every push to `main` builds an APK, which you can download from the run's **Artifacts** on the [Actions](https://github.com/HammasT1/flutter_pokemon_card_swipe/actions) tab. Pushing a version tag (e.g. `v1.0.0`) publishes the APK on the [Releases](https://github.com/HammasT1/flutter_pokemon_card_swipe/releases) page.

## 🗂️ Project Structure

```
lib/
├── main.dart                  # App entry point
├── data/
│   └── pokemon_data.dart      # Pokémon list: info, stats, gradients
├── models/
│   └── pokemon_model.dart     # PokemonModel class
├── screens/
│   └── pokemon_screen.dart    # LiquidSwipe screen + page indicator
├── widgets/
│   ├── pokemon_page.dart      # Animated page for a single Pokémon
│   ├── parallax_layer.dart    # Moves a layer as you swipe
│   ├── type_badge.dart        # Color-coded type chip
│   ├── type_particles.dart    # Animated particles for each type
│   ├── stat_bar.dart          # Animated base-stat bar
│   └── page_indicator.dart    # Tappable page dots
├── dialogs/
│   └── pokemon_dialog.dart    # Pokédex info dialog
└── theme/
    └── app_colors.dart        # Gradients and type colors
```

## ➕ Adding a Pokémon

1. Put the image in `assets/images/`.
2. Add a `PokemonModel` entry to `lib/data/pokemon_data.dart`:

```dart
PokemonModel(
  name: "Eevee",
  image: "assets/images/eevee.png",
  type: "Normal",
  ability: "Run Away",
  height: "0.3 m",
  weight: "6.5 kg",
  description: "Eevee, the Evolution Pokémon. Its unstable genes let it evolve in many ways.",
  gradient: AppColors.yellowGradient,
  stats: {"HP": 55, "Attack": 55, "Defense": 50, "Speed": 55},
),
```

3. If it has a new type, add a color for it to `typeColors` in `lib/theme/app_colors.dart`. Otherwise its badge shows up grey. New types use soft glowing particles by default. To give one its own effect, add a style and paint method in `lib/widgets/type_particles.dart`.

## 🛠️ Built With

- [Flutter](https://flutter.dev) & [Dart](https://dart.dev)
- [liquid_swipe](https://pub.dev/packages/liquid_swipe) for the page transitions
- [provider](https://pub.dev/packages/provider) to read the swipe progress for the parallax

## 👤 Author

**Muhammad Hammas Rasheed**: [@HammasT1](https://github.com/HammasT1)

If you like this project, give it a ⭐ on [GitHub](https://github.com/HammasT1/flutter_pokemon_card_swipe)!

## 📄 License

The source code is released under the MIT License. See [LICENSE.md](LICENSE.md) for details.

> **Disclaimer:** This is a non-commercial fan project. Pokémon and all related names, characters, and images are trademarks and © of Nintendo, Game Freak, and The Pokémon Company. This project is not affiliated with or endorsed by them.
