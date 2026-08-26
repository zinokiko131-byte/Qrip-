import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty) {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  runApp(const QribApp());
}

class QribApp extends StatelessWidget {
  const QribApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'QRIB',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green,
        fontFamily: 'Arial',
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
  int selectedIndex = 0;

  // النص الذي يكتبه المستخدم في البحث
  String searchQuery = '';

  final List<Map<String, dynamic>> services = [
    {
      'name': 'صيدلية الشفاء',
      'category': 'صيدلية',
      'icon': Icons.local_pharmacy,
      'distance': '0.4 كم',
    },
    {
      'name': 'مخبزة النور',
      'category': 'مخبزة',
      'icon': Icons.bakery_dining,
      'distance': '0.7 كم',
    },
    {
      'name': 'مطعم البيت',
      'category': 'مطعم',
      'icon': Icons.restaurant,
      'distance': '1.1 كم',
    },
    {
      'name': 'سوبر ماركت المدينة',
      'category': 'متجر',
      'icon': Icons.shopping_cart,
      'distance': '1.3 كم',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'QRIB',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: selectedIndex == 0
          ? _buildHome()
          : selectedIndex == 1
              ? _buildSearch()
              : _buildProfile(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.search),
            label: 'بحث',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }

  Widget _buildHome() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Theme.of(context).colorScheme.primaryContainer,
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'أهلاً بك في QRIB 👋',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'اكتشف الخدمات والأماكن القريبة منك بسهولة.',
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // البحث الموجود في الصفحة الرئيسية
        TextField(
          onChanged: (value) {
            setState(() {
              searchQuery = value;
            });
          },
          onSubmitted: (value) {
            setState(() {
              searchQuery = value;
              selectedIndex = 1;
            });
          },
          decoration: InputDecoration(
            hintText: 'ماذا تبحث عنه؟',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),

        const SizedBox(height: 24),

        const Text(
          'التصنيفات',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        SizedBox(
          height: 100,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _category(Icons.local_pharmacy, 'صيدليات'),
              _category(Icons.restaurant, 'مطاعم'),
              _category(Icons.shopping_cart, 'متاجر'),
              _category(Icons.local_cafe, 'مقاهي'),
              _category(Icons.build, 'خدمات'),
            ],
          ),
        ),

        const SizedBox(height: 24),

        const Text(
          'أماكن قريبة منك',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        ...services.map(_serviceCard),
      ],
    );
  }

  Widget _category(IconData icon, String title) {
    return Container(
      width: 90,
      margin: const EdgeInsets.only(left: 8),
      child: Card(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 30),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _serviceCard(Map<String, dynamic> service) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: CircleAvatar(
          radius: 26,
          child: Icon(service['icon']),
        ),
        title: Text(
          service['name'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(service['category']),
        trailing: Text(
          service['distance'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('تم اختيار ${service['name']}'),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearch() {
    // تحويل البحث إلى حروف صغيرة للمقارنة
    final query = searchQuery.trim().toLowerCase();

    // البحث في الاسم والتصنيف
    final results = query.isEmpty
        ? <Map<String, dynamic>>[]
        : services.where((service) {
            final name = service['name'].toString().toLowerCase();
            final category = service['category'].toString().toLowerCase();

            return name.contains(query) || category.contains(query);
          }).toList();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: TextEditingController(text: searchQuery)
              ..selection = TextSelection.fromPosition(
                TextPosition(offset: searchQuery.length),
              ),
            textDirection: TextDirection.rtl,
            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'ابحث عن خدمة أو مكان...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),

          const SizedBox(height: 20),

          if (query.isEmpty)
            const Text(
              'اكتب اسم المكان أو نوع الخدمة',
              style: TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            )
          else if (results.isEmpty)
            const Column(
              children: [
                Icon(
                  Icons.search_off,
                  size: 60,
                ),
                SizedBox(height: 10),
                Text(
                  'لا توجد نتائج',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            )
          else
            Expanded(
              child: ListView(
                children: results.map(_serviceCard).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProfile() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const CircleAvatar(
          radius: 45,
          child: Icon(Icons.person, size: 45),
        ),
        const SizedBox(height: 15),
        const Center(
          child: Text(
            'حسابي',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 30),
        ListTile(
          leading: const Icon(Icons.favorite_outline),
          title: const Text('المفضلة'),
          onTap: () {},
        ),
        ListTile(
          leading: const Icon(Icons.settings_outlined),
          title: const Text('الإعدادات'),
          onTap: () {},
        ),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('حول QRIB'),
          onTap: () {},
        ),
      ],
    );
  }
}
