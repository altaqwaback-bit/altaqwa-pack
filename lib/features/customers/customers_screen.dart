
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import '../../core/theme/app_theme.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  Database? database;
  List<Map<String, dynamic>> customers = [];
  final searchController = TextEditingController();
  bool loading = true;

  @override
  void initState() {
    super.initState();
    initDatabase();
  }

  Future<void> initDatabase() async {
    final path = p.join(await getDatabasesPath(), 'altaqwa.db');
    database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE customers (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            phone TEXT
          )
        ''');
      },
    );
    await loadCustomers();
  }

  Future<void> loadCustomers() async {
    final result = await database!.query('customers', orderBy: 'name');
    if (!mounted) return;
    setState(() {
      customers = result;
      loading = false;
    });
  }

  Future<void> saveCustomer({int? id, required String name, required String phone}) async {
    if (id == null) {
      await database!.insert('customers', {
        'name': name,
        'phone': phone,
      });
    } else {
      await database!.update(
        'customers',
        {'name': name, 'phone': phone},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
    await loadCustomers();
  }

  Future<void> deleteCustomer(int id) async {
    await database!.delete(
      'customers',
      where: 'id = ?',
      whereArgs: [id],
    );
    await loadCustomers();
  }

  void showCustomerDialog({Map<String, dynamic>? customer}) {
    final nameController = TextEditingController(
      text: customer?['name'] ?? '',
    );
    final phoneController = TextEditingController(
      text: customer?['phone'] ?? '',
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(customer == null ? 'إضافة عميل' : 'تعديل عميل'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'اسم العميل',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'رقم التليفون',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isEmpty) return;
              await saveCustomer(
                id: customer?['id'],
                name: name,
                phone: phoneController.text.trim(),
              );
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = customers.where((customer) {
      final name = customer['name'].toString();
      final phone = (customer['phone'] ?? '').toString();
      final query = searchController.text.trim();
      return name.contains(query) || phone.contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('العملاء')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.gold,
        onPressed: () => showCustomerDialog(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: searchController,
                    decoration: const InputDecoration(
                      hintText: 'ابحث باسم العميل أو التليفون',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? const Center(child: Text('لا يوجد عملاء حتى الآن'))
                      : ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final customer = filtered[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              child: ListTile(
                                leading: const Icon(
                                  Icons.person,
                                  color: AppColors.gold,
                                ),
                                title: Text(customer['name']),
                                subtitle: Text(
                                  customer['phone'] ?? '',
                                ),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      showCustomerDialog(customer: customer);
                                    } else if (value == 'delete') {
                                      deleteCustomer(customer['id']);
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text('تعديل'),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text('حذف'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
