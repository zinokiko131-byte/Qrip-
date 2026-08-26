import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty) {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  }
  runApp(const QribApp());
}

class QribApp extends StatelessWidget {
  const QribApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'QRIB',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF087F5B)),
    ),
    home: const HomePage(),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final categories = const [
    ('🔧','كهربائي'),('🚰','سباك'),('🚗','ميكانيكي'),('🏠','صيانة'),
    ('📦','نقل'),('💻','تقنية'),('💇','جمال'),('📸','تصوير'),
  ];

  Future<List<Map<String,dynamic>>> providers(String q) async {
    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      return [
        {'name':'محمد للكهرباء','service':'كهربائي','rating':4.8,'city':'باتنة'},
        {'name':'ورشة الأمان','service':'ميكانيكي','rating':4.7,'city':'باتنة'},
      ];
    }
    final data = await Supabase.instance.client
      .from('providers')
      .select('id,name,service,city,rating,verified')
      .ilike('service','%$q%')
      .order('rating', ascending:false);
    return List<Map<String,dynamic>>.from(data);
  }

  void search(String q) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => ResultsPage(query:q, loader:providers)));
  }

  @override Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('QRIB', style: TextStyle(fontWeight:FontWeight.bold))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('مرحبًا 👋', style: TextStyle(fontSize:26,fontWeight:FontWeight.bold)),
        const Text('كل خدمة قريبة منك.', style: TextStyle(color:Colors.black54)),
        const SizedBox(height:18),
        TextField(
          onSubmitted: search,
          decoration: InputDecoration(
            hintText:'ابحث عن خدمة...',
            prefixIcon:const Icon(Icons.search),
            filled:true,
            border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:BorderSide.none),
          ),
        ),
        const SizedBox(height:24),
        const Text('الخدمات', style: TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
        const SizedBox(height:10),
        GridView.builder(
          shrinkWrap:true, physics:const NeverScrollableScrollPhysics(),
          itemCount:categories.length,
          gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount:4,crossAxisSpacing:8,mainAxisSpacing:8,childAspectRatio:.9),
          itemBuilder:(c,i)=>InkWell(
            onTap:()=>search(categories[i].$2),
            child:Card(child:Column(mainAxisAlignment:MainAxisAlignment.center,
              children:[Text(categories[i].$1,style:const TextStyle(fontSize:27)),
              const SizedBox(height:5),Text(categories[i].$2,style:const TextStyle(fontSize:12))])),
          ),
        ),
        const SizedBox(height:24),
        FilledButton.icon(
          onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const AddProviderPage())),
          icon:const Icon(Icons.add_business), label:const Text('أضف خدمتك'),
        ),
      ]),
    ),
  );
}

class ResultsPage extends StatelessWidget {
  final String query;
  final Future<List<Map<String,dynamic>>> Function(String) loader;
  const ResultsPage({super.key,required this.query,required this.loader});

  @override Widget build(BuildContext context)=>Directionality(
    textDirection:TextDirection.rtl,
    child:Scaffold(
      appBar:AppBar(title:Text('نتائج: $query')),
      body:FutureBuilder<List<Map<String,dynamic>>>(
        future:loader(query),
        builder:(c,s){
          if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
          if(s.hasError)return Center(child:Text('حدث خطأ: ${s.error}'));
          final list=s.data??[];
          if(list.isEmpty)return const Center(child:Text('لا توجد خدمات حاليًا.'));
          return ListView.builder(
            padding:const EdgeInsets.all(16), itemCount:list.length,
            itemBuilder:(c,i){
              final p=list[i];
              return Card(child:ListTile(
                leading:const CircleAvatar(child:Icon(Icons.person)),
                title:Text('${p['name']}',style:const TextStyle(fontWeight:FontWeight.bold)),
                subtitle:Text('${p['service']} • 📍 ${p['city']}'),
                trailing:Text('⭐ ${p['rating']}'),
              ));
            });
        },
      ),
    ),
  );
}

class AddProviderPage extends StatefulWidget {
  const AddProviderPage({super.key});
  @override State<AddProviderPage> createState()=>_AddProviderPageState();
}
class _AddProviderPageState extends State<AddProviderPage>{
  final name=TextEditingController(),service=TextEditingController(),city=TextEditingController(),phone=TextEditingController();
  bool saving=false;
  Future<void> save() async {
    if(name.text.isEmpty||service.text.isEmpty||city.text.isEmpty)return;
    setState(()=>saving=true);
    try{
      if(supabaseUrl.isNotEmpty&&supabaseAnonKey.isNotEmpty){
        await Supabase.instance.client.from('providers').insert({
          'name':name.text.trim(),'service':service.text.trim(),'city':city.text.trim(),
          'phone':phone.text.trim(),'rating':0,'verified':false,
        });
      }
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم إرسال طلبك بنجاح')));
    }finally{if(mounted)setState(()=>saving=false);}
  }
  @override Widget build(BuildContext context)=>Directionality(
    textDirection:TextDirection.rtl,
    child:Scaffold(appBar:AppBar(title:const Text('أضف خدمتك')),
      body:ListView(padding:const EdgeInsets.all(20),children:[
        const Text('بيانات مقدم الخدمة',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
        const SizedBox(height:15),
        for(final x in [
          ('الاسم',name),('نوع الخدمة',service),('الولاية/المدينة',city),('رقم الهاتف',phone)
        ]) Padding(padding:const EdgeInsets.only(bottom:12),
          child:TextField(controller:x.$2,decoration:InputDecoration(labelText:x.$1,border:const OutlineInputBorder()))),
        FilledButton(onPressed:saving?null:save,child:Text(saving?'جارٍ الحفظ...':'إرسال الطلب')),
      ]),
    ),
  );
}
