import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TytApp());
}

class TytApp extends StatelessWidget {
  const TytApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TYT Türkçe Merdiven',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)),
        scaffoldBackgroundColor: const Color(0xFFF7F5FB),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<String> topics = const [
    'Kök ve Gövde',
    'Yapım Ekleri ve Çekim Ekleri',
    'Sözcükte Yapı',
    'Ses Bilgisi',
    'Sözcük Türlerine Giriş',
    'İsimler',
    'Sıfatlar',
    'Zamirler',
    'Zarflar',
    'Edat, Bağlaç ve Ünlem',
    'Fiiller',
    'Ek Fiil',
    'Fiilimsiler',
    'Fiilde Çatı',
    'Cümlenin Ögeleri',
    'Cümle Türleri',
    'Yazım Kuralları',
    'Noktalama İşaretleri',
    'Anlatım Bozuklukları',
  ];

  List<bool> completed = [];
  int paragraphCount = 0;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('completed_topics');
    setState(() {
      completed = saved == null
          ? List<bool>.filled(topics.length, false)
          : List<bool>.generate(
              topics.length,
              (i) => i < saved.length && saved[i] == '1',
            );
      paragraphCount = prefs.getInt('paragraph_count') ?? 0;
      loading = false;
    });
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'completed_topics',
      completed.map((e) => e ? '1' : '0').toList(),
    );
    await prefs.setInt('paragraph_count', paragraphCount);
  }

  int get doneCount => completed.where((e) => e).length;
  int get nextTopic => completed.indexOf(false);
  double get progress => topics.isEmpty ? 0 : doneCount / topics.length;

  void toggleTopic(int index) {
    if (index > 0 && !completed[index - 1]) return;
    setState(() => completed[index] = !completed[index]);
    saveData();
  }

  void changeParagraphs(int amount) {
    setState(() {
      paragraphCount = (paragraphCount + amount).clamp(0, 9999);
    });
    saveData();
  }

  void resetProgress() async {
    final answer = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('İlerleme sıfırlansın mı?'),
        content: const Text('Tamamlanan konular ve paragraf sayacı sıfırlanacak.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sıfırla'),
          ),
        ],
      ),
    );
    if (answer == true) {
      setState(() {
        completed = List<bool>.filled(topics.length, false);
        paragraphCount = 0;
      });
      saveData();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('TYT Türkçe Merdiven', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: 'İlerlemeyi sıfırla',
            onPressed: resetProgress,
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6750A4), Color(0xFF8B78C7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ADIM ADIM İLERLE', style: TextStyle(color: Colors.white70, letterSpacing: 1.2, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text('$doneCount / ${topics.length} konu tamamlandı',
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    backgroundColor: Colors.white24,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text('%${(progress * 100).round()} tamamlandı',
                    style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Günlük paragraf takibi', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Her gün paragraf pratiğini de sürdür.'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      IconButton.filledTonal(
                        onPressed: () => changeParagraphs(-5),
                        icon: const Icon(Icons.remove),
                      ),
                      Expanded(
                        child: Center(
                          child: Text('$paragraphCount soru',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      IconButton.filled(
                        onPressed: () => changeParagraphs(5),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  const Text('Sayaç 5’er soru artırılıp azaltılır. Her gün başında sıfırlayabilirsin.',
                      style: TextStyle(fontSize: 12, color: Colors.black54)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Text('Konu merdiveni', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          ...List.generate(topics.length, (index) {
            final done = completed[index];
            final locked = index > 0 && !completed[index - 1];
            final isNext = index == nextTopic;
            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: locked ? null : () => toggleTopic(index),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: done ? const Color(0xFFE6F4EA) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isNext ? const Color(0xFF6750A4) : Colors.black12,
                      width: isNext ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: done ? Colors.green.shade100 : const Color(0xFFEDE8F7),
                          shape: BoxShape.circle,
                        ),
                        child: Text('${index + 1}',
                            style: TextStyle(fontWeight: FontWeight.bold, color: done ? Colors.green.shade800 : const Color(0xFF6750A4))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(topics[index], style: const TextStyle(fontWeight: FontWeight.w600)),
                            if (isNext && !done)
                              const Text('Sıradaki konu', style: TextStyle(fontSize: 12, color: Color(0xFF6750A4))),
                            if (done)
                              const Text('Tamamlandı', style: TextStyle(fontSize: 12, color: Colors.green)),
                          ],
                        ),
                      ),
                      Icon(
                        done ? Icons.check_circle : locked ? Icons.lock_outline : Icons.radio_button_unchecked,
                        color: done ? Colors.green : locked ? Colors.black38 : const Color(0xFF6750A4),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          const Text(
            'Not: Bir konuyu tamamlandı olarak işaretlediğinde sonraki konu açılır. Konuyu gerçekten öğrendiğinden emin olduktan sonra işaretle.',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
