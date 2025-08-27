import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(ProviderScope(child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: HomePage(),
    );
  }
}

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );

    // Home এ ঢোকার পর 1 ফ্রেম পরে dialog দেখাই (layout ready)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // amount dynamic করতে পারেন (e.g., backend থেকে)
      const bonusAmount = 50.0;
      ref
          .read(welcomeBonusControllerProvider.notifier)
          .maybeShowWelcomeBonus(
            context,
            amount: bonusAmount,
            confettiController: _confettiController,
          );
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: const Center(child: Text('Home content here')),
    );
  }
}

final welcomeBonusControllerProvider =
    StateNotifierProvider<WelcomeBonusController, bool>(
      (ref) => WelcomeBonusController(),
    );

class WelcomeBonusController extends StateNotifier<bool> {
  // state == hasShown (cached in memory for the session)
  WelcomeBonusController() : super(false);

  static const _kWelcomeBonusShownKey = 'welcome_bonus_shown';

  Future<bool> _isAlreadyShown() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool(_kWelcomeBonusShownKey) ?? false;
  }

  Future<void> _markShown() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(_kWelcomeBonusShownKey, true);
    state = true;
  }

  /// Call this from Home screen after layout.
  Future<void> maybeShowWelcomeBonus(
    BuildContext context, {
    required double amount,
    required ConfettiController confettiController,
  }) async {
    final shown = await _isAlreadyShown();
    // if (shown) return;

    // Play confetti just before opening dialog
    confettiController.play();

    // Show the dialog (non-dismissible)
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _WelcomeBonusDialog(
        amount: amount,
        onOk: () {
          Navigator.of(context).pop();
        },
        confettiController: confettiController,
      ),
    );

    // Stop confetti after dialog closes
    confettiController.stop();

    // Persist that we showed it once
    await _markShown();
  }

  /// Optional: reset (for testing)
  Future<void> reset() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_kWelcomeBonusShownKey);
    state = false;
  }
}

class _WelcomeBonusDialog extends StatelessWidget {
  final double amount;
  final VoidCallback onOk;
  final ConfettiController confettiController;
  const _WelcomeBonusDialog({
    super.key,
    required this.amount,
    required this.onOk,
    required this.confettiController,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        AlertDialog(
          title: const Text("🎉 Welcome Bonus"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Congratulations!"),
              const SizedBox(height: 8),
              Text(
                "You’ve received ৳${amount.toStringAsFixed(0)} as a signup gift.",
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              const Text("Use it on your next purchase. Happy shopping! 🛍️"),
            ],
          ),
          actions: [
            TextButton(onPressed: onOk, child: const Text("OK, Thanks")),
          ],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        IgnorePointer(
          child: SizedBox(
            height: 400,
            width: double.infinity,
            child: Center(
              child: ConfettiWidget(
                confettiController: confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                numberOfParticles: 30,
                maxBlastForce: 25,
                minBlastForce: 5,
                emissionFrequency: 0.1,
                gravity: 0.3,
                colors: const [
                  Colors.red,
                  Colors.blue,
                  Colors.green,
                  Colors.orange,
                  Colors.purple,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
