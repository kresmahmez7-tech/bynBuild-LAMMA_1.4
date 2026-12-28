import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color ink = Color(0xFF101321);
const Color surface = Color(0xFF1B2034);
const Color violet = Color(0xFF9273FF);
const Color aqua = Color(0xFF55E0C0);
const Color gold = Color(0xFFFFD66B);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LammaApp());
}

class LammaApp extends StatelessWidget {
  const LammaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'لَمّة',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: ink,
        colorScheme: ColorScheme.fromSeed(seedColor: violet, brightness: Brightness.dark),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const SplashScreen(),
    );
  }
}

class Store {
  static Future<SharedPreferences> get prefs => SharedPreferences.getInstance();

  static Future<String> nickname() async => (await prefs).getString('nickname') ?? '';

  static Future<int> score(String name) async => (await prefs).getInt('score_$name') ?? 0;

  static Future<void> setNickname(String name) async {
    final p = await prefs;
    await p.setString('nickname', name);
    await p.setInt('score_$name', p.getInt('score_$name') ?? 0);
  }

  static Future<void> addPoints(String name, int points) async {
    final p = await prefs;
    final key = 'score_$name';
    await p.setInt(key, (p.getInt(key) ?? 0) + points);
  }

  static Future<List<MapEntry<String, int>>> leaderboard() async {
    final p = await prefs;
    final rows = <MapEntry<String, int>>[];
    for (final key in p.getKeys()) {
      if (key.startsWith('score_')) {
        rows.add(MapEntry(key.substring(6), p.getInt(key) ?? 0));
      }
    }
    rows.sort((a, b) => b.value.compareTo(a.value));
    return rows;
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..forward();
  late final Animation<double> scale = CurvedAnimation(parent: controller, curve: Curves.elasticOut);
  late final Animation<double> fade = CurvedAnimation(parent: controller, curve: Curves.easeIn);
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    await Future.delayed(const Duration(milliseconds: 2300));
    final name = await Store.nickname();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => name.isEmpty ? const LoginScreen() : MainShell(nickname: name),
    ));
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
          gradient: RadialGradient(center: Alignment(0, -.3), radius: 1.2, colors: [Color(0xFF33275F), ink]),
        ))),
        Center(child: FadeTransition(
          opacity: fade,
          child: ScaleTransition(scale: scale, child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 112, height: 112,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(35),
                gradient: const LinearGradient(colors: [violet, Color(0xFF5944C8)]),
                boxShadow: [BoxShadow(color: violet.withValues(alpha: .4), blurRadius: 40, spreadRadius: 3)],
              ),
              child: const Icon(Icons.groups_rounded, size: 62, color: Colors.white),
            ),
            const SizedBox(height: 22),
            const Text('لَمّة', style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
            const SizedBox(height: 8),
            const Text('اللّمّة تحلى باللعب', style: TextStyle(color: Colors.white70, fontSize: 15)),
            const SizedBox(height: 34),
            const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 2.5, color: aqua)),
          ])),
        )),
        const Positioned(bottom: 28, left: 0, right: 0,
          child: Text('LAMMA • PARTY GAMES', textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white30, letterSpacing: 3, fontSize: 10))),
      ]),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final field = TextEditingController();
  bool saving = false;

  Future<void> enter() async {
    final name = field.text.trim();
    if (name.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اكتب لقب من حرفين على الأقل')));
      return;
    }
    setState(() => saving = true);
    await Store.setNickname(name);
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => MainShell(nickname: name)));
  }

  @override
  void dispose() {
    field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(25),
      child: Column(children: [
        const BrandIcon(size: 88),
        const SizedBox(height: 24),
        const Text('يلا نبدأ اللّمّة!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
        const SizedBox(height: 9),
        const Text('اختار لقب يظهر لأصحابك في اللعب', style: TextStyle(color: Colors.white60)),
        const SizedBox(height: 30),
        TextField(
          controller: field, maxLength: 18, textAlign: TextAlign.center,
          decoration: InputDecoration(
            hintText: 'اكتب لقبك',
            filled: true, fillColor: surface,
            prefixIcon: const Icon(Icons.person_outline),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, height: 56, child: FilledButton(
          onPressed: saving ? null : enter,
          style: FilledButton.styleFrom(backgroundColor: violet, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17))),
          child: saving ? const CircularProgressIndicator() : const Text('دخول كضيف  ←', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        )),
        const SizedBox(height: 14),
        const Text('وضع الضيف يحفظ لقبك ونقاطك على نفس الجهاز.', style: TextStyle(color: Colors.white38, fontSize: 12)),
      ]),
    ))),
  );
}

class BrandIcon extends StatelessWidget {
  final double size;
  const BrandIcon({super.key, this.size = 54});
  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(size * .32),
      gradient: const LinearGradient(colors: [violet, Color(0xFF5944C8)]),
      boxShadow: [BoxShadow(color: violet.withValues(alpha: .25), blurRadius: 22)],
    ),
    child: Icon(Icons.groups_rounded, color: Colors.white, size: size * .56),
  );
}

class MainShell extends StatefulWidget {
  final String nickname;
  const MainShell({super.key, required this.nickname});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int tab = 0;
  int points = 0;
  @override
  void initState() { super.initState(); refresh(); }
  Future<void> refresh() async {
    final value = await Store.score(widget.nickname);
    if (mounted) setState(() => points = value);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeTab(nickname: widget.nickname, points: points, onPlayFinished: refresh, onGo: (v) => setState(() => tab = v)),
      GamesTab(nickname: widget.nickname, onPlayFinished: refresh),
      LeaderboardTab(current: widget.nickname),
      const ShopTab(),
      ProfileTab(nickname: widget.nickname, points: points, onChanged: (name) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => MainShell(nickname: name)));
      }),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        backgroundColor: const Color(0xFF171B2C),
        indicatorColor: violet.withValues(alpha: .22),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.sports_esports_outlined), selectedIcon: Icon(Icons.sports_esports), label: 'الألعاب'),
          NavigationDestination(icon: Icon(Icons.emoji_events_outlined), selectedIcon: Icon(Icons.emoji_events), label: 'المتصدرين'),
          NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: 'المتجر'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
        ],
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  final String nickname;
  final int points;
  final VoidCallback onPlayFinished;
  final ValueChanged<int> onGo;
  const HomeTab({super.key, required this.nickname, required this.points, required this.onPlayFinished, required this.onGo});

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(18, 16, 18, 24), children: [
    Row(children: [
      const BrandIcon(),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('لَمّة', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
        Text('أهلاً يا $nickname 👋', style: const TextStyle(color: Colors.white60)),
      ])),
      IconButton(onPressed: () => onGo(4), icon: const Icon(Icons.settings_outlined)),
    ]),
    const SizedBox(height: 20),
    Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: const LinearGradient(colors: [Color(0xFF5946B8), Color(0xFF29234F)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('جاهز للتحدّي؟', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        const Text('العب، اجمع نقاط، ونافس أصحابك', style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 18),
        Row(children: [
          const Icon(Icons.stars_rounded, color: gold, size: 32),
          const SizedBox(width: 8),
          Text('$points نقطة', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          const Spacer(),
          FilledButton.tonal(onPressed: () => onGo(2), child: const Text('ترتيبي')),
        ]),
      ]),
    ),
    const SizedBox(height: 25),
    const Heading('ابدأ اللّمّة', 'اختار لعبة وابدأ التحدّي'),
    const SizedBox(height: 13),
    FeatureTile(icon: Icons.psychology_alt_rounded, title: 'تحدّي المعلومات', subtitle: 'أسئلة متنوعة واجمع نقاط', color: violet,
      onTap: () async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => QuizScreen(nickname: nickname)));
        onPlayFinished();
      }),
    FeatureTile(icon: Icons.check_circle_outline, title: 'صح ولا غلط', subtitle: 'اختبر معلوماتك في جولة سريعة', color: aqua,
      onTap: () async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => TrueFalseScreen(nickname: nickname)));
        onPlayFinished();
      }),
    FeatureTile(icon: Icons.chat_bubble_outline, title: 'أسئلة اللّمّة', subtitle: 'أسئلة خفيفة تفتح الكلام بين الصحاب', color: gold,
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ConversationScreen()))),
    const SizedBox(height: 12),
    OutlinedButton.icon(onPressed: () => onGo(1), icon: const Icon(Icons.grid_view_rounded), label: const Text('عرض كل الألعاب')),
  ]);
}

class GamesTab extends StatelessWidget {
  final String nickname;
  final VoidCallback onPlayFinished;
  const GamesTab({super.key, required this.nickname, required this.onPlayFinished});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('الألعاب', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
    const SizedBox(height: 5),
    const Text('اختار نوع التحدّي اللي يناسب لَمّتكم', style: TextStyle(color: Colors.white60)),
    const SizedBox(height: 20),
    FeatureTile(icon: Icons.psychology_alt_rounded, title: 'تحدّي المعلومات', subtitle: '10 أسئلة • 10 نقاط لكل إجابة صحيحة', color: violet, onTap: () async {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => QuizScreen(nickname: nickname)));
      onPlayFinished();
    }),
    FeatureTile(icon: Icons.check_circle_outline, title: 'صح ولا غلط', subtitle: '10 عبارات واحكم بنفسك', color: aqua, onTap: () async {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => TrueFalseScreen(nickname: nickname)));
      onPlayFinished();
    }),
    FeatureTile(icon: Icons.chat_bubble_outline, title: 'أسئلة اللّمّة', subtitle: 'بطاقات أسئلة للنقاش والضحك', color: gold, onTap: () {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ConversationScreen()));
    }),
  ]);
}

class Heading extends StatelessWidget {
  final String title, subtitle;
  const Heading(this.title, this.subtitle, {super.key});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
    const SizedBox(height: 4),
    Text(subtitle, style: const TextStyle(color: Colors.white54)),
  ]);
}

class FeatureTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final Color color;
  final VoidCallback onTap;
  const FeatureTile({super.key, required this.icon, required this.title, required this.subtitle, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Material(
      color: surface, borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(20),
        child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
          Container(width: 54, height: 54, decoration: BoxDecoration(color: color.withValues(alpha: .15), borderRadius: BorderRadius.circular(17)),
            child: Icon(icon, color: color, size: 29)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 5),
            Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ])),
          const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.white38),
        ])),
      ),
    ),
  );
}

class QuizQuestion {
  final String text;
  final List<String> choices;
  final int answer;
  const QuizQuestion(this.text, this.choices, this.answer);
}

const List<QuizQuestion> quizBank = [
  QuizQuestion('ما عاصمة مصر؟', ['الإسكندرية', 'القاهرة', 'الأقصر', 'أسوان'], 1),
  QuizQuestion('كم عدد أضلاع المثلث؟', ['3', '4', '5', '6'], 0),
  QuizQuestion('أي كوكب يُعرف بالكوكب الأحمر؟', ['الزهرة', 'المشتري', 'المريخ', 'زحل'], 2),
  QuizQuestion('ما الحيوان المعروف بسفينة الصحراء؟', ['الحصان', 'الجمل', 'الفيل', 'الغزال'], 1),
  QuizQuestion('كم دقيقة في الساعة؟', ['30', '45', '60', '90'], 2),
  QuizQuestion('ما أكبر محيط على الأرض؟', ['الأطلسي', 'الهندي', 'المتجمد', 'الهادئ'], 3),
  QuizQuestion('ما ناتج 9 × 7؟', ['56', '63', '72', '79'], 1),
  QuizQuestion('ما العضو الذي يضخ الدم؟', ['الرئة', 'الكبد', 'القلب', 'المعدة'], 2),
  QuizQuestion('ما اللغة الأساسية في البرازيل؟', ['الإسبانية', 'البرتغالية', 'الفرنسية', 'الإنجليزية'], 1),
  QuizQuestion('كم عدد أيام الأسبوع؟', ['5', '6', '7', '8'], 2),
  QuizQuestion('ما الغاز الذي تمتصه النباتات في البناء الضوئي؟', ['الأكسجين', 'النيتروجين', 'ثاني أكسيد الكربون', 'الهيدروجين'], 2),
  QuizQuestion('أي شكل له أربعة أضلاع متساوية وزوايا قائمة؟', ['مستطيل', 'مربع', 'مثلث', 'دائرة'], 1),
  QuizQuestion('ما أقرب نجم إلى الأرض؟', ['الشمس', 'الشعرى', 'النسر', 'سيريوس'], 0),
  QuizQuestion('كم يساوي نصف 150؟', ['50', '65', '75', '80'], 2),
];

class QuizScreen extends StatefulWidget {
  final String nickname;
  const QuizScreen({super.key, required this.nickname});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}
class _QuizScreenState extends State<QuizScreen> {
  late final List<QuizQuestion> questions;
  int index = 0, earned = 0;
  int? selected;
  bool locked = false, finished = false;
  @override
  void initState() {
    super.initState();
    questions = [...quizBank]..shuffle(Random());
  }
  Future<void> answer(int value) async {
    if (locked) return;
    setState(() {
      selected = value;
      locked = true;
      if (value == questions[index].answer) earned += 10;
    });
    await Future.delayed(const Duration(milliseconds: 750));
    if (!mounted) return;
    if (index == questions.length - 1) {
      await Store.addPoints(widget.nickname, earned);
      if (mounted) setState(() => finished = true);
    } else {
      setState(() { index++; selected = null; locked = false; });
    }
  }
  @override
  Widget build(BuildContext context) {
    if (finished) return ResultScreen(title: 'خلصت التحدّي!', points: earned, message: 'إجاباتك الصح اتحولت لنقاط في حسابك.');
    final q = questions[index];
    return Scaffold(
      appBar: AppBar(title: const Text('تحدّي المعلومات'), actions: [Padding(padding: const EdgeInsets.all(16), child: Text('${index + 1}/${questions.length}'))]),
      body: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: (index + 1) / questions.length, minHeight: 8, color: aqua, backgroundColor: surface)),
        const SizedBox(height: 28),
        Text('السؤال ${index + 1}', style: const TextStyle(color: aqua, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(23), decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(22)),
          child: Text(q.text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800))),
        const SizedBox(height: 22),
        ...List.generate(q.choices.length, (i) {
          Color color = surface;
          if (locked && i == q.answer) color = Colors.green.shade800;
          if (locked && i == selected && i != q.answer) color = Colors.red.shade800;
          return Padding(padding: const EdgeInsets.only(bottom: 10), child: SizedBox(height: 54, child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: color, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
            onPressed: () => answer(i), child: Text(q.choices[i], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          )));
        }),
        const Spacer(),
        Text('نقاط الجولة: $earned', textAlign: TextAlign.center, style: const TextStyle(color: aqua, fontWeight: FontWeight.bold)),
      ])),
    );
  }
}

class TrueFalseItem {
  final String statement;
  final bool truth;
  const TrueFalseItem(this.statement, this.truth);
}
const tfBank = [
  TrueFalseItem('الشمس نجم وليست كوكباً.', true),
  TrueFalseItem('عدد أيام السنة العادية 360 يوماً.', false),
  TrueFalseItem('الأخطبوط له ثلاثة قلوب.', true),
  TrueFalseItem('القمر يصدر ضوءه بنفسه.', false),
  TrueFalseItem('الماء يتكون من الهيدروجين والأكسجين.', true),
  TrueFalseItem('الخفاش من الثدييات.', true),
  TrueFalseItem('أكبر قارات العالم هي أوروبا.', false),
  TrueFalseItem('الصوت ينتقل في الفراغ.', false),
  TrueFalseItem('للإنسان خمس حواس تقليدية.', true),
  TrueFalseItem('العدد 1 عدد أولي.', false),
];

class TrueFalseScreen extends StatefulWidget {
  final String nickname;
  const TrueFalseScreen({super.key, required this.nickname});
  @override
  State<TrueFalseScreen> createState() => _TrueFalseScreenState();
}
class _TrueFalseScreenState extends State<TrueFalseScreen> {
  late final List<TrueFalseItem> items;
  int index = 0, earned = 0;
  bool? selected;
  bool locked = false, finished = false;
  @override
  void initState() { super.initState(); items = [...tfBank]..shuffle(Random()); }
  Future<void> choose(bool value) async {
    if (locked) return;
    setState(() { selected = value; locked = true; if (value == items[index].truth) earned += 10; });
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    if (index == items.length - 1) {
      await Store.addPoints(widget.nickname, earned);
      if (mounted) setState(() => finished = true);
    } else {
      setState(() { index++; selected = null; locked = false; });
    }
  }
  @override
  Widget build(BuildContext context) {
    if (finished) return ResultScreen(title: 'جولة ممتازة!', points: earned, message: 'تم حفظ نقاطك في حساب الضيف.');
    final item = items[index];
    return Scaffold(
      appBar: AppBar(title: const Text('صح ولا غلط'), actions: [Padding(padding: const EdgeInsets.all(16), child: Text('${index + 1}/10'))]),
      body: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LinearProgressIndicator(value: (index + 1) / items.length, color: aqua, backgroundColor: surface, minHeight: 8),
        const SizedBox(height: 34),
        const Icon(Icons.rule_rounded, size: 55, color: aqua),
        const SizedBox(height: 22),
        Container(padding: const EdgeInsets.all(25), decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(23)),
          child: Text(item.statement, textAlign: TextAlign.center, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold))),
        const Spacer(),
        if (locked) Padding(padding: const EdgeInsets.only(bottom: 15), child: Text(
          selected == item.truth ? 'إجابة صحيحة! +10 نقاط' : 'مش مشكلة، كمل التحدّي!',
          textAlign: TextAlign.center, style: TextStyle(color: selected == item.truth ? aqua : Colors.orangeAccent, fontWeight: FontWeight.bold))),
        Row(children: [
          Expanded(child: SizedBox(height: 58, child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF247D69)),
            onPressed: () => choose(true), child: const Text('صح', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold))))),
          const SizedBox(width: 12),
          Expanded(child: SizedBox(height: 58, child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF8D3C59)),
            onPressed: () => choose(false), child: const Text('غلط', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold))))),
        ]),
        const SizedBox(height: 20),
        Text('نقاط الجولة: $earned', textAlign: TextAlign.center, style: const TextStyle(color: aqua, fontWeight: FontWeight.bold)),
      ])),
    );
  }
}

class ResultScreen extends StatelessWidget {
  final String title, message;
  final int points;
  const ResultScreen({super.key, required this.title, required this.points, required this.message});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('النتيجة')),
    body: Center(child: Padding(padding: const EdgeInsets.all(25), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.emoji_events_rounded, color: gold, size: 92),
      const SizedBox(height: 20),
      Text(title, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      Text('+$points نقطة', style: const TextStyle(fontSize: 28, color: aqua, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60)),
      const SizedBox(height: 28),
      SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pop(context), child: const Text('رجوع'))),
    ]))),
  );
}

const conversationPrompts = [
  'إيه أكتر مهارة نفسك تتعلمها؟',
  'لو تقدر تزور أي بلد، هتختار إيه؟',
  'إيه أكتر أكلة بتحبها؟',
  'إيه فيلم أو مسلسل تنصح الكل يشوفه؟',
  'إيه موقف مضحك عمرك ما نسيته؟',
  'لو عندك يوم فاضي تماماً، هتقضيه إزاي؟',
  'إيه اختراع شايف إنه غيّر حياتنا؟',
  'مين شخصية تاريخية نفسك تقابلها؟',
  'إيه لعبة كنت بتحبها وإنت صغير؟',
  'إيه حاجة بسيطة بتحسّن يومك؟',
  'لو هتختار قوة خارقة مفيدة، هتختار إيه؟',
  'إيه أكتر مكان بتحب تقعد فيه؟',
];

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key});
  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}
class _ConversationScreenState extends State<ConversationScreen> {
  int index = 0;
  final random = Random();
  void next() => setState(() => index = random.nextInt(conversationPrompts.length));
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('أسئلة اللّمّة')),
    body: Padding(padding: const EdgeInsets.all(22), child: Column(children: [
      const SizedBox(height: 20),
      const Icon(Icons.forum_rounded, color: gold, size: 62),
      const SizedBox(height: 18),
      const Text('اسحب سؤال وافتح موضوع جديد', style: TextStyle(color: Colors.white60)),
      const Spacer(),
      AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: Container(
        key: ValueKey(index), width: double.infinity, padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(25), border: Border.all(color: gold.withValues(alpha: .35))),
        child: Column(children: [
          const Text('سؤال اللّمّة', style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
          const SizedBox(height: 22),
          Text(conversationPrompts[index], textAlign: TextAlign.center, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
        ]),
      )),
      const Spacer(),
      SizedBox(width: double.infinity, height: 56, child: FilledButton.icon(
        onPressed: next, icon: const Icon(Icons.shuffle_rounded), label: const Text('سؤال جديد'),
        style: FilledButton.styleFrom(backgroundColor: violet),
      )),
      const SizedBox(height: 16),
    ])),
  );
}

class LeaderboardTab extends StatefulWidget {
  final String current;
  const LeaderboardTab({super.key, required this.current});
  @override
  State<LeaderboardTab> createState() => _LeaderboardTabState();
}
class _LeaderboardTabState extends State<LeaderboardTab> {
  late Future<List<MapEntry<String, int>>> future;
  @override
  void initState() { super.initState(); future = Store.leaderboard(); }
  Future<void> reload() async => setState(() => future = Store.leaderboard());
  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: reload,
    child: ListView(padding: const EdgeInsets.all(18), children: [
      const Text('المتصدرين', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
      const SizedBox(height: 5),
      const Text('مين جامع نقاط أكتر على الجهاز ده؟', style: TextStyle(color: Colors.white60)),
      const SizedBox(height: 20),
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(colors: [Color(0xFF5140A5), Color(0xFF272149)]),
      ), child: const Column(children: [
        Icon(Icons.emoji_events_rounded, color: gold, size: 48),
        SizedBox(height: 8),
        Text('كل نقطة بتفرق!', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
        Text('الترتيب بيتحدث بعد كل جولة', style: TextStyle(color: Colors.white70)),
      ])),
      const SizedBox(height: 16),
      FutureBuilder<List<MapEntry<String, int>>>(
        future: future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const Padding(padding: EdgeInsets.all(35), child: Center(child: CircularProgressIndicator()));
          if (snap.hasError) return const Text('حصل خطأ أثناء تحميل الترتيب.');
          final rows = snap.data ?? [];
          if (rows.isEmpty) return const Padding(padding: EdgeInsets.all(25), child: Text('لسه مفيش لاعبين. العب أول جولة!', textAlign: TextAlign.center));
          return Column(children: List.generate(rows.length, (i) => Card(
            color: rows[i].key == widget.current ? const Color(0xFF342D62) : surface,
            child: ListTile(
              leading: CircleAvatar(backgroundColor: i == 0 ? gold : violet, child: Text('${i + 1}', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
              title: Text(rows[i].key, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: rows[i].key == widget.current ? const Text('ده لقبك الحالي') : null,
              trailing: Text('${rows[i].value} نقطة', style: const TextStyle(color: aqua, fontWeight: FontWeight.bold)),
            ),
          )));
        },
      ),
      const SizedBox(height: 14),
      const Text('تنبيه: دي لوحة محلية بتعرض الألقاب والنقاط المسجلة على نفس الجهاز، مش ترتيب عالمي.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 11)),
    ]),
  );
}

class ProfileTab extends StatelessWidget {
  final String nickname;
  final int points;
  final ValueChanged<String> onChanged;
  const ProfileTab({super.key, required this.nickname, required this.points, required this.onChanged});

  Future<void> editName(BuildContext context) async {
    final controller = TextEditingController(text: nickname);
    final result = await showDialog<String>(context: context, builder: (_) => AlertDialog(
      title: const Text('تغيير اللقب'),
      content: TextField(controller: controller, maxLength: 18, decoration: const InputDecoration(hintText: 'اللقب الجديد')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('حفظ')),
      ],
    ));
    if (result == null || result.length < 2) return;
    await Store.setNickname(result);
    if (context.mounted) onChanged(result);
  }

  Future<void> logout(BuildContext context) async {
    final confirm = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: const Text('تسجيل الخروج؟'),
      content: const Text('هترجع لشاشة إدخال اللقب. نقاطك المحفوظة على الجهاز هتفضل موجودة.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('خروج')),
      ],
    ));
    if (confirm != true) return;
    final p = await SharedPreferences.getInstance();
    await p.remove('nickname');
    if (context.mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('حسابي', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
    const SizedBox(height: 20),
    Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(23)), child: Column(children: [
      const BrandIcon(size: 78),
      const SizedBox(height: 13),
      Text(nickname, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6),
      const Text('لاعب ضيف', style: TextStyle(color: Colors.white54)),
      const SizedBox(height: 16),
      Text('$points نقطة', style: const TextStyle(color: aqua, fontSize: 21, fontWeight: FontWeight.bold)),
    ])),
    const SizedBox(height: 18),
    Card(color: surface, child: ListTile(leading: const Icon(Icons.edit_outlined, color: violet), title: const Text('تغيير اللقب'), trailing: const Icon(Icons.chevron_right), onTap: () => editName(context))),
    Card(color: surface, child: ListTile(leading: const Icon(Icons.logout_rounded, color: Colors.orangeAccent), title: const Text('تسجيل الخروج'), trailing: const Icon(Icons.chevron_right), onTap: () => logout(context))),
    const SizedBox(height: 18),
    const Text('لَمّة • إصدار 1.0.0', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38)),
    const SizedBox(height: 7),
    const Text('بيانات وضع الضيف محفوظة على هذا الجهاز فقط.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white30, fontSize: 11)),
  ]);
}


class ShopTab extends StatelessWidget {
  const ShopTab({super.key});

  static const items = <_ShopItem>[
    _ShopItem('إطار نيون بنفسجي', 'إطار مضيء يلف صورة البروفايل', Icons.auto_awesome, Color(0xFFB58CFF), 'إطارات'),
    _ShopItem('إطار ملكي ذهبي', 'لمعة ذهبية مميزة حول صورتك', Icons.workspace_premium, gold, 'إطارات'),
    _ShopItem('صورة أفاتار فضائي', 'أفاتار بطابع مستقبلي', Icons.face_3_rounded, Color(0xFF63D7FF), 'أفاتارات'),
    _ShopItem('أفاتار سايبربانك', 'ستايل نيون بألوان جريئة', Icons.face_6_rounded, Color(0xFFFF75C8), 'أفاتارات'),
    _ShopItem('تأثير الاسم اللامع', 'اسمك يظهر بلمعة متحركة', Icons.flare_rounded, Color(0xFF70F0D0), 'تأثيرات'),
    _ShopItem('خلفية مجرّية', 'خلفية فضائية للبروفايل', Icons.blur_on_rounded, Color(0xFF9C8BFF), 'خلفيات'),
    _ShopItem('شارة الأسطورة', 'شارة مميزة بجوار لقبك', Icons.military_tech_rounded, gold, 'شارات'),
    _ShopItem('دخول برق', 'تأثير دخول بصري للبروفايل', Icons.bolt_rounded, Color(0xFFFFB45E), 'حركات'),
  ];

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      const Text('متجر لَمّة', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
      const SizedBox(height: 5),
      const Text('اختار الستايل اللي يعبّر عنك ✨', style: TextStyle(color: Colors.white60)),
      const SizedBox(height: 18),
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(colors: [Color(0xFF4C367F), Color(0xFF24213F)]),
        ),
        child: const Row(children: [
          Icon(Icons.shopping_bag_rounded, color: gold, size: 42),
          SizedBox(width: 13),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('خلّي بروفايلك مختلف', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            SizedBox(height: 4),
            Text('أفاتارات وإطارات وخلفيات وتأثيرات', style: TextStyle(color: Colors.white70, fontSize: 12)),
          ])),
        ]),
      ),
      const SizedBox(height: 17),
      const Row(children: [Icon(Icons.auto_awesome, color: violet), SizedBox(width: 8), Text('قريبًا في المتجر', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800))]),
      const SizedBox(height: 5),
      const Text('دي معاينة للعناصر اللي هتكون متاحة. الشراء والعملات هيتضافوا في تحديث لاحق.', style: TextStyle(color: Colors.white54, fontSize: 12)),
      const SizedBox(height: 14),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: .78,
        ),
        itemBuilder: (context, index) {
          final item = items[index];
          return Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(19), border: Border.all(color: item.color.withValues(alpha: .25))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Center(child: Container(
                width: 78, height: 78,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [item.color.withValues(alpha: .38), item.color.withValues(alpha: .06)]),
                  border: Border.all(color: item.color, width: 2.2),
                  boxShadow: [BoxShadow(color: item.color.withValues(alpha: .18), blurRadius: 18)],
                ),
                child: Icon(item.icon, color: item.color, size: 39),
              ))),
              Text(item.category, style: TextStyle(color: item.color, fontSize: 10, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
              const SizedBox(height: 3),
              Text(item.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white54, fontSize: 10)),
              const SizedBox(height: 9),
              SizedBox(width: double.infinity, height: 34, child: FilledButton.tonal(
                onPressed: null,
                style: FilledButton.styleFrom(disabledBackgroundColor: item.color.withValues(alpha: .13), disabledForegroundColor: item.color),
                child: const Text('قريبًا'),
              )),
            ]),
          );
        },
      ),
      const SizedBox(height: 12),
      const Text('ملاحظة: العناصر المعروضة حاليًا نماذج شكلية للمتجر، ولسه مش بتتشرى أو بتظهر في بروفايلات اللاعبين.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 11)),
      const SizedBox(height: 12),
    ],
  );
}

class _ShopItem {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String category;
  const _ShopItem(this.title, this.description, this.icon, this.color, this.category);
}
