import 'package:flutter/material.dart';
import 'package:liquid_swipe/liquid_swipe.dart';
import '../widgets/page_indicator.dart';
import '../widgets/pokemon_page.dart';
import '../data/pokemon_data.dart';

class PokemonScreen extends StatefulWidget {
  const PokemonScreen({super.key});

  @override
  State<PokemonScreen> createState() => _PokemonScreenState();
}

class _PokemonScreenState extends State<PokemonScreen>
    with TickerProviderStateMixin {
  final LiquidController liquidController = LiquidController();
  int currentPage = 0;

  // These are kept here because LiquidSwipe recreates pages during a swipe,
  // which would restart any animation stored in a page.
  late final AnimationController _introController;
  late final AnimationController _buttonController;

  @override
  void initState() {
    super.initState();
    const duration = Duration(milliseconds: 800);
    _introController = AnimationController(vsync: this, duration: duration)
      ..forward();
    _buttonController = AnimationController(vsync: this, duration: duration)
      ..forward();
  }

  @override
  void dispose() {
    _introController.dispose();
    _buttonController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    // LiquidSwipe also calls this when a swipe is cancelled.
    if (page == currentPage) return;
    setState(() => currentPage = page);
    _introController.value = 1;
    _buttonController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          LiquidSwipe(
            liquidController: liquidController,
            pages: List.generate(
              pokemons.length,
                  (index) => PokemonPage(
                key: ValueKey(pokemons[index].name),
                pokemon: pokemons[index],
                pageIndex: index,
                isActive: currentPage == index,
                introAnimation: _introController,
                buttonAnimation: currentPage == index
                    ? _buttonController
                    : kAlwaysDismissedAnimation,
              ),
            ),
            waveType: WaveType.liquidReveal,
            slideIconWidget: Image.asset(
              "assets/images/pokeball.png",
              height: 60,
              width: 60,
            ),
            onPageChangeCallback: _onPageChanged,
          ),
          Positioned(
            bottom: 18,
            left: 0,
            right: 0,
            child: PageIndicator(
              count: pokemons.length,
              currentIndex: currentPage,
              onDotTap: (index) {
                if (index != currentPage) {
                  liquidController.animateToPage(page: index);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
