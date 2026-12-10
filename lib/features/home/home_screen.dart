import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../orders/orders_screen.dart';
import '../customers/customers_screen.dart';
import '../inventory/inventory_screen.dart';
import '../production/production_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final modules = <_ModuleItem>[
      _ModuleItem('الأوردرات', Icons.receipt_long, const OrdersScreen()),
      _ModuleItem('العملاء', Icons.people_alt_outlined, const CustomersScreen()),
      _ModuleItem('الإنتاج', Icons.precision_manufacturing, const ProductionScreen()),
      _ModuleItem('المخازن', Icons.inventory_2_outlined, const InventoryScreen()),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ALTAQWA PACK', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
            Text('إدارة مصنع التقوى', style: TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'الإشعارات',
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.navy, AppColors.navyLight],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('أهلاً بك في ALTAQWA PACK', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text('تابع الأوردرات والإنتاج والمخزون من مكان واحد', style: TextStyle(color: Colors.white70)),
                  SizedBox(height: 18),
                  Row(
                    children: [
                      Icon(Icons.cloud_off_outlined, color: AppColors.gold, size: 18),
                      SizedBox(width: 7),
                      Text('وضع العمل دون إنترنت قيد التجهيز', style: TextStyle(color: Colors.white, fontSize: 12)),
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text('ملخص المصنع', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.ink)),
            const SizedBox(height: 10),
            const Row(
              children: [
                Expanded(child: _SummaryCard(title: 'أوردرات مفتوحة', value: '—', icon: Icons.assignment_outlined)),
                SizedBox(width: 10),
                Expanded(child: _SummaryCard(title: 'أوردرات متأخرة', value: '—', icon: Icons.schedule)),
              ],
            ),
            const SizedBox(height: 10),
            const Row(
              children: [
                Expanded(child: _SummaryCard(title: 'ماكينات تعمل', value: '—', icon: Icons.settings_outlined)),
                SizedBox(width: 10),
                Expanded(child: _SummaryCard(title: 'تنبيهات المخزون', value: '—', icon: Icons.warning_amber_outlined)),
              ],
            ),
            const SizedBox(height: 22),
            const Text('أقسام التطبيق', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.ink)),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: modules.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.45,
              ),
              itemBuilder: (context, index) {
                final item = modules[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => item.screen)),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(item.icon, color: AppColors.gold, size: 30),
                          Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const Align(alignment: Alignment.bottomLeft, child: Icon(Icons.arrow_back, size: 18, color: AppColors.muted)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),
            const Text('تنبيه: الأرقام ستظهر بعد ربط قاعدة البيانات وإدخال بيانات المصنع.', style: TextStyle(color: AppColors.muted, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.title, required this.value, required this.icon});
  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.gold),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Text(title, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        ],
      ),
    ),
  );
}

class _ModuleItem {
  const _ModuleItem(this.title, this.icon, this.screen);
  final String title;
  final IconData icon;
  final Widget screen;
}
