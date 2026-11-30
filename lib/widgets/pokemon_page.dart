import 'package:flutter/material.dart';
import '../dialogs/pokemon_dialog.dart';
import '../models/pokemon_model.dart';
import 'parallax_layer.dart';
import 'type_badge.dart';
import 'type_particles.dart';

class PokemonPage extends StatelessWidget {
  // How far each layer moves during a swipe. Higher values look closer.
  static const double _particleDepth = 0.08;
  static const double _buttonDepth = 0.15;
  static const double _badgeDepth = 0.2;
  static const double _nameDepth = 0.3;
  static const double _imageDepth = 0.5;

  final PokemonModel pokemon;
  final int pageIndex;
  final bool isActive;

  /// Plays once when the app opens. After that, the parallax brings pages in.
  final Animation<double> introAnimation;

  /// Plays each time this page becomes active.
  final Animation<double> buttonAnimation;

  const PokemonPage({
    super.key,
    required this.pokemon,
    required this.pageIndex,
    required this.isActive,
    required this.introAnimation,
    required this.buttonAnimation,
  });

  Widget _parallax({required double depth, required Widget child}) {
    return ParallaxLayer(pageIndex: pageIndex, depth: depth, child: child);
  }

  @override
  Widget build(BuildContext context) {
    final namePosition = introAnimation.drive(
      Tween(begin: const Offset(0, -0.4), end: Offset.zero)
          .chain(CurveTween(curve: Curves.easeOut)),
    );
    final imagePosition = introAnimation.drive(
      Tween(begin: const Offset(0, 0.5), end: Offset.zero)
          .chain(CurveTween(curve: Curves.easeOutBack)),
    );
    final buttonPosition = buttonAnimation.drive(
      Tween(begin: const Offset(0, 1), end: Offset.zero)
          .chain(CurveTween(curve: Curves.easeOut)),
    );

    // Extends the particles past the screen so their edges never show.
    final particleBleed = ParallaxLayer.maxOffset(context, _particleDepth);

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: pokemon.gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 0,
            bottom: 0,
            left: -particleBleed,
            right: -particleBleed,
            child: _parallax(
              depth: _particleDepth,
              child: TypeParticles(
                types: pokemon.types,
                isActive: isActive,
              ),
            ),
          ),
          Positioned(
            top: 60,
            left: 0,
            right: 0,
            child: Image.asset(
              "assets/images/pokemon.png",
              height: 70,
              fit: BoxFit.contain,
            ),
          ),
          Positioned(
            top: 150,
            child: _parallax(
              depth: _nameDepth,
              child: SlideTransition(
                position: namePosition,
                child: FadeTransition(
                  opacity: introAnimation,
                  child: Text(
                    pokemon.name,
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          blurRadius: 20,
                          color: Colors.black.withValues(alpha: 0.6),
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 210,
            child: _parallax(
              depth: _badgeDepth,
              child: FadeTransition(
                opacity: introAnimation,
                child: Row(
                  children: pokemon.types
                      .map((type) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: TypeBadge(type: type),
                          ))
                      .toList(),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.only(top: 250, bottom: 120),
              child: _parallax(
                depth: _imageDepth,
                child: SlideTransition(
                  position: imagePosition,
                  child: FadeTransition(
                    opacity: introAnimation,
                    child: Image.asset(
                      pokemon.image,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 50,
            child: _parallax(
              depth: _buttonDepth,
              child: SlideTransition(
                position: buttonPosition,
                child: FadeTransition(
                  opacity: buttonAnimation,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black.withValues(alpha: 0.7),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                    ),
                    onPressed: () {
                      PokemonDialog.show(context, pokemon);
                    },
                    child: Text(
                      pokemon.buttonText,
                      style: const TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
