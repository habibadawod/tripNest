// Lab 7 Part 2 - animations playground
import 'package:flutter/material.dart';

// Lab 7 Part 2 - one small example of each animation
class AnimationsScreen extends StatefulWidget {
  const AnimationsScreen({super.key});

  @override
  State<AnimationsScreen> createState() => _AnimationsScreenState();
}

class _AnimationsScreenState extends State<AnimationsScreen> {
  bool _big = false; // AnimatedContainer
  bool _show = true; // AnimatedOpacity
  bool isFav = false; // AnimatedSwitcher

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Animations')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1) Implicit: AnimatedContainer - tap the box
          const Text('AnimatedContainer (tap the box)'),
          GestureDetector(
            onTap: () => setState(() => _big = !_big),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
              width: _big ? 220 : 110,
              height: _big ? 220 : 110,
              decoration: BoxDecoration(
                color: _big ? Colors.teal : Colors.orange,
                borderRadius: BorderRadius.circular(_big ? 40 : 12),
              ),
            ),
          ),
          const Divider(),

          // 2) Implicit: AnimatedOpacity
          const Text('AnimatedOpacity'),
          Row(
            children: [
              AnimatedOpacity(
                opacity: _show ? 1 : 0,
                duration: const Duration(milliseconds: 300),
                child: const Icon(Icons.star, size: 50, color: Colors.amber),
              ),
              TextButton(
                onPressed: () => setState(() => _show = !_show),
                child: const Text('Toggle'),
              ),
            ],
          ),
          const Divider(),

          // 3) Implicit: AnimatedSwitcher - heart pops
          const Text('AnimatedSwitcher (tap the heart)'),
          IconButton(
            iconSize: 50,
            onPressed: () => setState(() => isFav = !isFav),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Icon(
                isFav ? Icons.favorite : Icons.favorite_border,
                key: ValueKey(isFav), // a new key = a new child
                color: Colors.red,
              ),
            ),
          ),
          const Divider(),

          // 4) Hero - the flag flies to the next screen
          const Text('Hero (tap the flag)'),
          ListTile(
            leading: Hero(
              tag: 'flag-Egypt',
              child: Image.network('https://flagcdn.com/w80/eg.png', width: 40),
            ),
            title: const Text('Egypt'),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const FlagDetailsScreen())),
          ),
          const Divider(),

          // 5) Explicit: AnimationController
          const Text('AnimationController (repeats)'),
          const Pulse(),
        ],
      ),
    );
  }
}

class FlagDetailsScreen extends StatelessWidget {
  const FlagDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Egypt')),
      body: Center(
        child: Hero(
          tag: 'flag-Egypt', // the SAME tag
          child: Image.network('https://flagcdn.com/w320/eg.png', width: 240),
        ),
      ),
    );
  }
}

// Explicit animation: vsync + dispose + a Transition widget
class Pulse extends StatefulWidget {
  const Pulse({super.key});

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..repeat(reverse: true);

  late final Animation<double> _scale = Tween(begin: 1.0, end: 1.4)
      .animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: const Icon(Icons.favorite, size: 50, color: Colors.red),
    );
  }
}
