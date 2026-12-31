import 'package:flutter/material.dart';

void main() => runApp(const RovanApp());

const ink = Color(0xFF5E4938);
const sand = Color(0xFFF2ECE4);
const accent = Color(0xFF9B795B);

class Product {
  final String name, category, age, color;
  final int retail, wholesale;
  const Product(this.name, this.category, this.age, this.color, this.retail, this.wholesale);
}

const products = <Product>[
  Product('طقم قطن أولادي', 'أولادي', '2–5 سنوات', 'بيج', 420, 300),
  Product('فستان قطن بناتي', 'بناتي', '3–6 سنوات', 'أوف وايت', 480, 340),
  Product('سالوبيت مواليد', 'مواليد', '0–6 شهور', 'كريمي', 350, 250),
  Product('طقم يومي ناعم', 'أولادي', '6–10 سنوات', 'رملي', 520, 380),
  Product('طقم بناتي قطعتين', 'بناتي', '1–4 سنوات', 'وردي هادئ', 460, 330),
  Product('طقم استقبال مواليد', 'مواليد', '0–3 شهور', 'أبيض', 390, 280),
];

class RovanApp extends StatelessWidget {
  const RovanApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'ROVAN Kidswear',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: accent, surface: const Color(0xFFFFFCF8)),
      scaffoldBackgroundColor: const Color(0xFFFFFCF8),
      fontFamily: 'Roboto',
    ),
    home: const StorePage(),
  );
}

class StorePage extends StatefulWidget {
  const StorePage({super.key});
  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  String category = 'الكل';
  bool wholesale = false;
  int tab = 0;
  final List<Product> cart = [];

  List<Product> get visible => category == 'الكل'
      ? products
      : products.where((p) => p.category == category).toList();

  void add(Product p) {
    setState(() => cart.add(p));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تمت إضافة ${p.name} للسلة'), duration: const Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: sand,
        title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('ROVAN', style: TextStyle(letterSpacing: 3, fontWeight: FontWeight.w800, color: ink)),
          Text('PREMIUM KIDSWEAR', style: TextStyle(fontSize: 9, letterSpacing: 2, color: accent)),
        ]),
        actions: [
          IconButton(
            onPressed: () => setState(() => tab = 1),
            icon: Badge(label: Text('${cart.length}'), child: const Icon(Icons.shopping_bag_outlined, color: ink)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: tab == 1 ? _cartPage() : tab == 2 ? _accountPage() : _homePage(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.shopping_bag_outlined), label: 'السلة'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'حسابي'),
        ],
      ),
    );
  }

  Widget _homePage() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: sand, borderRadius: BorderRadius.circular(22)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('أناقة صغيرة..', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold, color: ink)),
          const Text('جودة كبيرة', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold, color: ink)),
          const SizedBox(height: 8),
          const Text('ملابس أطفال قطنية من حديثي الولادة حتى 10 سنوات', style: TextStyle(color: accent)),
          const SizedBox(height: 18),
          const Row(children: [
            Icon(Icons.eco_outlined, color: accent, size: 18),
            SizedBox(width: 6),
            Text('اختيارات ناعمة • قطن 100%', style: TextStyle(color: ink, fontWeight: FontWeight.w600)),
          ]),
        ]),
      ),
      const SizedBox(height: 22),
      const Text('تسوق حسب القسم', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: ink)),
      const SizedBox(height: 10),
      Wrap(spacing: 8, children: ['الكل', 'أولادي', 'بناتي', 'مواليد'].map((c) =>
        ChoiceChip(label: Text(c), selected: category == c, onSelected: (_) => setState(() => category = c),
          selectedColor: sand, labelStyle: TextStyle(color: ink, fontWeight: FontWeight.w600))).toList()),
      const SizedBox(height: 18),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(border: Border.all(color: sand), borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          const Expanded(child: Text('نوع الحساب والأسعار', style: TextStyle(fontWeight: FontWeight.w600, color: ink))),
          SegmentedButton<bool>(
            segments: const [ButtonSegment(value: false, label: Text('قطاعي')), ButtonSegment(value: true, label: Text('جملة'))],
            selected: {wholesale},
            onSelectionChanged: (s) => setState(() => wholesale = s.first),
            style: const ButtonStyle(visualDensity: VisualDensity.compact),
          ),
        ]),
      ),
      const SizedBox(height: 18),
      Text('منتجات ${category == 'الكل' ? 'مختارة' : category}', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: ink)),
      const SizedBox(height: 10),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: visible.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: .72),
        itemBuilder: (context, i) {
          final p = visible[i];
          return Container(
            decoration: BoxDecoration(color: Colors.white, border: Border.all(color: sand), borderRadius: BorderRadius.circular(16)),
            clipBehavior: Clip.antiAlias,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Container(
                width: double.infinity, color: sand,
                child: const Center(child: Icon(Icons.checkroom_outlined, size: 58, color: Color(0xFFB59A7F))),
              )),
              Padding(padding: const EdgeInsets.fromLTRB(10, 8, 10, 2), child: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, color: ink))),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('${p.age} • ${p.color}', style: const TextStyle(fontSize: 11, color: Colors.black54))),
              Padding(padding: const EdgeInsets.fromLTRB(10, 5, 10, 0), child: Text('${wholesale ? p.wholesale : p.retail} جنيه', style: const TextStyle(fontWeight: FontWeight.bold, color: accent))),
              Padding(padding: const EdgeInsets.all(8), child: SizedBox(width: double.infinity, child: FilledButton.tonal(
                onPressed: () => add(p), child: const Text('أضف للسلة'),
              ))),
            ]),
          );
        },
      ),
      const SizedBox(height: 12),
      const Text('ملاحظة: المنتجات والأسعار المعروضة بيانات تجريبية وليست قائمة بيع فعلية.', style: TextStyle(fontSize: 11, color: Colors.black54)),
    ],
  );

  Widget _cartPage() => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('سلة المشتريات', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: ink)),
    const SizedBox(height: 12),
    if (cart.isEmpty) const Padding(padding: EdgeInsets.all(28), child: Center(child: Text('السلة فارغة حالياً'))),
    ...cart.asMap().entries.map((e) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const CircleAvatar(backgroundColor: sand, child: Icon(Icons.checkroom, color: accent)),
      title: Text(e.value.name),
      subtitle: Text('${wholesale ? e.value.wholesale : e.value.retail} جنيه'),
      trailing: IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => cart.removeAt(e.key))),
    )),
    if (cart.isNotEmpty) ...[
      const Divider(),
      Text('الإجمالي: ${cart.fold<int>(0, (s, p) => s + (wholesale ? p.wholesale : p.retail))} جنيه',
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: ink)),
      const SizedBox(height: 12),
      const Text('إتمام الطلب والدفع الإلكتروني يحتاجان ربط بوابة دفع وخدمة طلبات فعلية.', style: TextStyle(color: Colors.black54)),
      FilledButton(onPressed: () => _message('سيتم تفعيل إتمام الطلب بعد ربط نظام الطلبات.'), child: const Text('متابعة الطلب')),
    ],
  ]);

  Widget _accountPage() => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('حسابي', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: ink)),
    const SizedBox(height: 16),
    const ListTile(leading: Icon(Icons.person_outline), title: Text('تسجيل الدخول / إنشاء حساب'), subtitle: Text('سيتم تفعيل الحسابات في مرحلة الربط الخلفي')),
    const Divider(),
    const ListTile(leading: Icon(Icons.storefront_outlined), title: Text('حساب تاجر جملة'), subtitle: Text('تسجيل بيانات المحل وطلب اعتماد الإدارة')),
    const Divider(),
    const ListTile(leading: Icon(Icons.location_on_outlined), title: Text('نطاق التوصيل'), subtitle: Text('الإسكندرية – المرحلة الأولى')),
    const Divider(),
    const ListTile(leading: Icon(Icons.support_agent_outlined), title: Text('خدمة العملاء'), subtitle: Text('سيتم إضافة رقم التواصل الرسمي')),
  ]);

  void _message(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
}
