import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class ProductionScreen extends StatelessWidget {
  const ProductionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإنتاج والماكينات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.precision_manufacturing, color: AppColors.gold, size: 34),
                  SizedBox(height: 12),
                  Text('شاشة تأسيسية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text('سيتم ربط هذه الشاشة بقاعدة البيانات وإضافة عمليات الإدخال والتعديل والبحث في مرحلة التنفيذ التالية.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
