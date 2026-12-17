import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const gold = Color(0xFFD6AD55);
const bg = Color(0xFF101010);
const wa = '967773332124';
const insta = 'https://www.instagram.com/sjn5t?gwpx=OTA0N2N1c250dGU3';

void main() => runApp(const TawseelApp());

class TawseelApp extends StatelessWidget {
  const TawseelApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'توصيل',
    theme: ThemeData(useMaterial3: true, brightness: Brightness.dark, scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: gold, brightness: Brightness.dark),
      appBarTheme: const AppBarTheme(backgroundColor: bg, foregroundColor: gold, centerTitle: true),
      inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: const Color(0xFF202020),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none))),
    home: const HomePage());
}

class Food {
  String name, category, desc; double price;
  Food(this.name,this.category,this.price,this.desc);
  Map<String,dynamic> toJson()=>{'name':name,'category':category,'price':price,'desc':desc};
  factory Food.fromJson(Map<String,dynamic> j)=>Food(j['name']??'',j['category']??'عام',((j['price'] as num?)??0).toDouble(),j['desc']??'');
}
class OrderItem { final String food; final int qty; final double price; OrderItem(this.food,this.qty,this.price); Map<String,dynamic> toJson()=>{'food':food,'qty':qty,'price':price}; }
class FoodOrder {
  final String id, customer, phone, address, notes, status; final List<OrderItem> items; final double total; final DateTime created;
  FoodOrder({required this.id,required this.customer,required this.phone,required this.address,required this.notes,required this.status,required this.items,required this.total,required this.created});
  Map<String,dynamic> toJson()=>{'id':id,'customer':customer,'phone':phone,'address':address,'notes':notes,'status':status,'items':items.map((e)=>e.toJson()).toList(),'total':total,'created':created.toIso8601String()};
  factory FoodOrder.fromJson(Map<String,dynamic> j)=>FoodOrder(id:j['id'],customer:j['customer'],phone:j['phone'],address:j['address'],notes:j['notes']??'',status:j['status']??'جديد',items:(j['items'] as List).map((e)=>OrderItem(e['food'],e['qty'],(e['price'] as num).toDouble())).toList(),total:(j['total'] as num).toDouble(),created:DateTime.tryParse(j['created']??'')??DateTime.now());
}

class Store extends ChangeNotifier {
  List<Food> foods=[]; List<FoodOrder> orders=[]; List<String> drivers=[]; bool loaded=false;
  Future<void> load() async { final p=await SharedPreferences.getInstance();
    foods=(jsonDecode(p.getString('foods')??'[]') as List).map((e)=>Food.fromJson(e)).toList();
    if(foods.isEmpty) foods=[Food('وجبة دجاج مشوي','وجبات',1800,'وجبة شهية مع الأرز'),Food('برجر لحم','برجر',1500,'برجر طازج مع الجبن'),Food('بيتزا خضار','بيتزا',2200,'بيتزا بالخضار والجبن'),Food('شاورما دجاج','ساندويتش',900,'شاورما مع الصوص'),Food('عصير مانجو','مشروبات',500,'عصير طازج')];
    orders=(jsonDecode(p.getString('orders')??'[]') as List).map((e)=>FoodOrder.fromJson(e)).toList();
    drivers=List<String>.from(jsonDecode(p.getString('drivers')??'[]')); loaded=true; notifyListeners(); }
  Future<void> save() async {final p=await SharedPreferences.getInstance(); await p.setString('foods',jsonEncode(foods.map((e)=>e.toJson()).toList())); await p.setString('orders',jsonEncode(orders.map((e)=>e.toJson()).toList())); await p.setString('drivers',jsonEncode(drivers)); notifyListeners();}
  Future<void> addOrder(FoodOrder o) async {orders.insert(0,o); await save();}
}
final store=Store();

class HomePage extends StatefulWidget {const HomePage({super.key}); @override State<HomePage> createState()=>_HomePageState();}
class _HomePageState extends State<HomePage> {
  final cart=<Food,int>{}; String category='الكل'; bool busy=true;
  @override void initState(){super.initState(); store.load().then((_){if(mounted)setState(()=>busy=false);});}
  List<String> get categories=>['الكل',...{...store.foods.map((e)=>e.category)}];
  double get total=>cart.entries.fold(0,(s,e)=>s+e.key.price*e.value);
  Future<void> openLink(String url) async {final u=Uri.parse(url); if(await canLaunchUrl(u)) await launchUrl(u,mode:LaunchMode.externalApplication);}
  void checkout(){if(cart.isEmpty)return; Navigator.push(context,MaterialPageRoute(builder:(_)=>CheckoutPage(items:cart,total:total,onDone:(o)async{await store.addOrder(o);cart.clear();if(mounted)setState((){});})));}
  @override Widget build(BuildContext context){if(busy)return const Scaffold(body:Center(child:CircularProgressIndicator(color:gold)));
    final shown=store.foods.where((f)=>category=='الكل'||f.category==category).toList();
    return Scaffold(appBar:AppBar(title:const Text('توصيل',style:TextStyle(fontWeight:FontWeight.bold,letterSpacing:2)),actions:[IconButton(tooltip:'لوحة الإدارة',icon:const Icon(Icons.admin_panel_settings_outlined),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const AdminLoginPage()))) ]),
      body:Directionality(textDirection:TextDirection.rtl,child:ListView(padding:const EdgeInsets.all(16),children:[
        Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF302513),Color(0xFF17130D)]),borderRadius:BorderRadius.circular(22),border:Border.all(color:gold.withOpacity(.5))),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('أهلاً بك في توصيل',style:TextStyle(color:gold,fontSize:24,fontWeight:FontWeight.bold)),SizedBox(height:8),Text('وجبتك المفضلة تصلك أينما كنت',style:TextStyle(color:Colors.white70)),SizedBox(height:12),Text('اطلب الآن واستمتع بالطعم',style:TextStyle(color:gold,fontWeight:FontWeight.w600))]),),
        const SizedBox(height:20),const Text('الأقسام',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold)),const SizedBox(height:10),SizedBox(height:44,child:ListView(scrollDirection:Axis.horizontal,children:categories.map((c)=>Padding(padding:const EdgeInsets.only(left:8),child:ChoiceChip(label:Text(c),selected:category==c,selectedColor:gold,onSelected:(_)=>setState(()=>category=c)))).toList())),
        const SizedBox(height:18),Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[const Text('قائمة الطعام',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold)),Text('${shown.length} أصناف',style:const TextStyle(color:Colors.white54))]),const SizedBox(height:10),
        if(shown.isEmpty) const Padding(padding:EdgeInsets.all(25),child:Center(child:Text('لا توجد أصناف في هذا القسم'))),
        ...shown.map((f)=>Card(color:const Color(0xFF1C1C1C),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16),side:BorderSide(color:gold.withOpacity(.18))),child:Padding(padding:const EdgeInsets.all(14),child:Row(children:[Container(width:62,height:62,decoration:BoxDecoration(color:gold.withOpacity(.12),borderRadius:BorderRadius.circular(14)),child:const Icon(Icons.restaurant,color:gold,size:32)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(f.name,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16)),Text(f.desc,style:const TextStyle(color:Colors.white54,fontSize:12)),const SizedBox(height:5),Text('${f.price.toStringAsFixed(0)} ريال',style:const TextStyle(color:gold,fontWeight:FontWeight.bold))])),IconButton(onPressed:()=>setState(()=>cart[f]=(cart[f]??0)+1),icon:const Icon(Icons.add_circle,color:gold,size:30))])))),
        const SizedBox(height:18),const Text('تواصل معنا',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const SizedBox(height:8),Row(children:[Expanded(child:OutlinedButton.icon(onPressed:()=>openLink('https://wa.me/$wa'),icon:const Icon(Icons.chat,color:gold),label:const Text('عبر واتساب'))),const SizedBox(width:10),Expanded(child:OutlinedButton.icon(onPressed:()=>openLink(insta),icon:const Icon(Icons.camera_alt,color:gold),label:const Text('إنستغرام')))]),const SizedBox(height:90)
      ])),
      bottomNavigationBar:cart.isEmpty?null:SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:FilledButton(style:FilledButton.styleFrom(backgroundColor:gold,foregroundColor:Colors.black,padding:const EdgeInsets.all(15)),onPressed:checkout,child:Text('السلة (${cart.values.fold(0,(a,b)=>a+b)})  •  ${total.toStringAsFixed(0)} ريال  •  إتمام الطلب')))));
  }
}

class CheckoutPage extends StatefulWidget {final Map<Food,int> items; final double total; final Future<void> Function(FoodOrder) onDone; const CheckoutPage({super.key,required this.items,required this.total,required this.onDone}); @override State<CheckoutPage> createState()=>_CheckoutPageState();}
class _CheckoutPageState extends State<CheckoutPage>{final name=TextEditingController(),phone=TextEditingController(),address=TextEditingController(),notes=TextEditingController();bool saving=false;
  @override void dispose(){name.dispose();phone.dispose();address.dispose();notes.dispose();super.dispose();}
  Future<void> submit() async {if(name.text.trim().isEmpty||phone.text.trim().isEmpty||address.text.trim().isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('أكمل الاسم ورقم الهاتف والعنوان')));return;}setState(()=>saving=true);final items=widget.items.entries.map((e)=>OrderItem(e.key.name,e.value,e.key.price)).toList();final o=FoodOrder(id:DateTime.now().millisecondsSinceEpoch.toString(),customer:name.text.trim(),phone:phone.text.trim(),address:address.text.trim(),notes:notes.text.trim(),status:'جديد',items:items,total:widget.total,created:DateTime.now());await widget.onDone(o);if(!mounted)return;final message='طلب جديد من تطبيق توصيل\nالاسم: ${o.customer}\nالهاتف: ${o.phone}\nالعنوان: ${o.address}\n${o.items.map((e)=>'${e.food} × ${e.qty}').join('\n')}\nالإجمالي: ${o.total} ريال\nملاحظات: ${o.notes}';final uri=Uri.parse('https://wa.me/$wa?text=${Uri.encodeComponent(message)}');if(await canLaunchUrl(uri))await launchUrl(uri,mode:LaunchMode.externalApplication);if(mounted){setState(()=>saving=false);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم حفظ الطلب على هذا الجهاز')));Navigator.pop(context);}}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('تأكيد الطلب')),body:Directionality(textDirection:TextDirection.rtl,child:ListView(padding:const EdgeInsets.all(18),children:[const Text('بيانات التوصيل',style:TextStyle(fontSize:21,color:gold,fontWeight:FontWeight.bold)),const SizedBox(height:15),TextField(controller:name,decoration:const InputDecoration(labelText:'اسم العميل',prefixIcon:Icon(Icons.person))),const SizedBox(height:12),TextField(controller:phone,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'رقم الهاتف',prefixIcon:Icon(Icons.phone))),const SizedBox(height:12),TextField(controller:address,maxLines:2,decoration:const InputDecoration(labelText:'العنوان بالتفصيل',prefixIcon:Icon(Icons.location_on))),const SizedBox(height:12),TextField(controller:notes,maxLines:2,decoration:const InputDecoration(labelText:'ملاحظات إضافية (اختياري)')),const SizedBox(height:20),Text('الإجمالي: ${widget.total.toStringAsFixed(0)} ريال',style:const TextStyle(color:gold,fontSize:20,fontWeight:FontWeight.bold)),const SizedBox(height:20),FilledButton(onPressed:saving?null:submit,style:FilledButton.styleFrom(backgroundColor:gold,foregroundColor:Colors.black,padding:const EdgeInsets.all(15)),child:saving?const CircularProgressIndicator():const Text('إرسال الطلب عبر واتساب'))])));
}

class AdminLoginPage extends StatefulWidget {const AdminLoginPage({super.key});@override State<AdminLoginPage> createState()=>_AdminLoginPageState();}
class _AdminLoginPageState extends State<AdminLoginPage>{final pin=TextEditingController();bool error=false;@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('دخول الإدارة')),body:Directionality(textDirection:TextDirection.rtl,child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Icon(Icons.lock_outline,color:gold,size:60),const SizedBox(height:20),const Text('لوحة تحكم صاحب التطبيق',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),const SizedBox(height:18),TextField(controller:pin,obscureText:true,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:'رمز الإدارة',errorText:error?'الرمز غير صحيح':null)),const SizedBox(height:16),FilledButton(onPressed:(){if(pin.text=='773331'){Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const AdminPage()));}else setState(()=>error=true);},style:FilledButton.styleFrom(backgroundColor:gold,foregroundColor:Colors.black),child:const Text('دخول'))]))));}}

class AdminPage extends StatefulWidget {const AdminPage({super.key});@override State<AdminPage> createState()=>_AdminPageState();}
class _AdminPageState extends State<AdminPage>{int tab=0;Future<void> refresh()async{await store.save();setState((){});}Future<void> addFood()async{final n=TextEditingController(),c=TextEditingController(text:'عام'),p=TextEditingController(),d=TextEditingController();final ok=await showDialog<bool>(context:context,builder:(_)=>AlertDialog(title:const Text('إضافة صنف'),content:SingleChildScrollView(child:Column(children:[TextField(controller:n,decoration:const InputDecoration(labelText:'اسم الطعام')),TextField(controller:c,decoration:const InputDecoration(labelText:'القسم')),TextField(controller:p,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'السعر بالريال')),TextField(controller:d,decoration:const InputDecoration(labelText:'الوصف'))])),actions:[TextButton(onPressed:()=>Navigator.pop(context,false),child:const Text('إلغاء')),TextButton(onPressed:()=>Navigator.pop(context,true),child:const Text('حفظ'))]));if(ok==true&&n.text.trim().isNotEmpty&&(double.tryParse(p.text)??-1)>=0){store.foods.add(Food(n.text.trim(),c.text.trim().isEmpty?'عام':c.text.trim(),double.parse(p.text),d.text.trim()));await refresh();}}
Future<void> addDriver()async{final c=TextEditingController();final ok=await showDialog<bool>(context:context,builder:(_)=>AlertDialog(title:const Text('إضافة مندوب'),content:TextField(controller:c,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'رقم هاتف المندوب')),actions:[TextButton(onPressed:()=>Navigator.pop(context,false),child:const Text('إلغاء')),TextButton(onPressed:()=>Navigator.pop(context,true),child:const Text('إضافة'))]));if(ok==true&&c.text.trim().isNotEmpty){store.drivers.add(c.text.trim());await refresh();}}
@override Widget build(BuildContext context){final titles=['الأطعمة','الطلبات','المندوبون'];return Scaffold(appBar:AppBar(title:Text('الإدارة • ${titles[tab]}')),body:Directionality(textDirection:TextDirection.rtl,child:IndexedStack(index:tab,children:[
ListView(padding:const EdgeInsets.all(14),children:[FilledButton.icon(onPressed:addFood,icon:const Icon(Icons.add),label:const Text('إضافة طعام جديد'),style:FilledButton.styleFrom(backgroundColor:gold,foregroundColor:Colors.black)),...store.foods.asMap().entries.map((e)=>Card(child:ListTile(title:Text(e.value.name),subtitle:Text('${e.value.category} • ${e.value.price} ريال'),trailing:IconButton(icon:const Icon(Icons.delete_outline,color:Colors.redAccent),onPressed:()async{store.foods.removeAt(e.key);await refresh();}))))]),
ListView(padding:const EdgeInsets.all(14),children:store.orders.isEmpty?[const Center(child:Padding(padding:EdgeInsets.all(40),child:Text('لا توجد طلبات حتى الآن')))]:store.orders.map((o)=>Card(child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('طلب #${o.id}',style:const TextStyle(color:gold,fontWeight:FontWeight.bold)),Text('${o.customer} • ${o.phone}'),Text(o.address),Text(o.items.map((e)=>'${e.food} × ${e.qty}').join('، ')),Text('الإجمالي: ${o.total} ريال'),DropdownButton<String>(value:['جديد','قيد التجهيز','خرج للتوصيل','تم التسليم','ملغي'].contains(o.status)?o.status:'جديد',items:['جديد','قيد التجهيز','خرج للتوصيل','تم التسليم','ملغي'].map((s)=>DropdownMenuItem(value:s,child:Text(s))).toList(),onChanged:(s)async{if(s!=null){final i=store.orders.indexOf(o);store.orders[i]=FoodOrder(id:o.id,customer:o.customer,phone:o.phone,address:o.address,notes:o.notes,status:s,items:o.items,total:o.total,created:o.created);await refresh();}})]))))),
ListView(padding:const EdgeInsets.all(14),children:[FilledButton.icon(onPressed:addDriver,icon:const Icon(Icons.person_add),label:const Text('إضافة رقم مندوب'),style:FilledButton.styleFrom(backgroundColor:gold,foregroundColor:Colors.black)),...store.drivers.asMap().entries.map((e)=>Card(child:ListTile(leading:const Icon(Icons.delivery_dining,color:gold),title:Text(e.value),trailing:IconButton(icon:const Icon(Icons.delete_outline,color:Colors.redAccent),onPressed:()async{store.drivers.removeAt(e.key);await refresh();}))))])
])),bottomNavigationBar:NavigationBar(backgroundColor:const Color(0xFF1A1A1A),selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:const [NavigationDestination(icon:Icon(Icons.restaurant_menu),label:'الأطعمة'),NavigationDestination(icon:Icon(Icons.receipt_long),label:'الطلبات'),NavigationDestination(icon:Icon(Icons.delivery_dining),label:'المندوبون')]));}}
