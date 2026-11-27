import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'models/catalog_product.dart';
import 'services/price_api_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class AppColors {
  static const Color primary = Color(0xFF0F766E);
  static const Color primarySoft = Color(0xFFE6F4F1);
  static const Color darkBg = Color(0xFF10231D);
  static const Color accent = Color(0xFFD97706);
  static const Color background = Color(0xFFF8F9F7);
  static const Color border = Color(0xFFE2E8E5);
  static const Color textDark = Color(0xFF141F1C);
  static const Color textMuted = Color(0xFF4B5E58);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sepetim',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.accent,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.textDark,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: AppColors.textDark,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      home: const MainShell(),
    );
  }
}

class ShoppingListModel {
  final int? id;
  final String title;
  final String category;
  final String createdAt;
  final int totalItems;
  final int checkedItems;
  final double totalEstimatedPrice;

  const ShoppingListModel({
    this.id,
    required this.title,
    required this.category,
    required this.createdAt,
    this.totalItems = 0,
    this.checkedItems = 0,
    this.totalEstimatedPrice = 0.0,
  });

  double get progress =>
      totalItems == 0 ? 0.0 : (checkedItems / totalItems).clamp(0.0, 1.0);

  factory ShoppingListModel.fromMap(Map<String, dynamic> map) {
    return ShoppingListModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      category: map['category'] as String,
      createdAt: map['created_at'] as String,
      totalItems: (map['total_items'] as num?)?.toInt() ?? 0,
      checkedItems: (map['checked_items'] as num?)?.toInt() ?? 0,
      totalEstimatedPrice: (map['total_price'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class ListItemModel {
  final int? id;
  final int listId;
  final String name;
  final double quantity;
  final String unit;
  final double estimatedPrice;
  final bool isChecked;

  const ListItemModel({
    this.id,
    required this.listId,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.estimatedPrice,
    this.isChecked = false,
  });

  double get lineTotal => quantity * estimatedPrice;

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'list_id': listId,
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'estimated_price': estimatedPrice,
      'is_checked': isChecked ? 1 : 0,
    };
  }

  factory ListItemModel.fromMap(Map<String, dynamic> map) {
    return ListItemModel(
      id: map['id'] as int?,
      listId: map['list_id'] as int,
      name: map['name'] as String,
      quantity: (map['quantity'] as num).toDouble(),
      unit: map['unit'] as String,
      estimatedPrice: (map['estimated_price'] as num).toDouble(),
      isChecked: (map['is_checked'] as int) == 1,
    );
  }
}

class TemplateItem {
  final String name;
  final double quantity;
  final String unit;
  final double estimatedPrice;

  const TemplateItem(this.name, this.quantity, this.unit, this.estimatedPrice);
}

class ShoppingTemplate {
  final String title;
  final String category;
  final IconData icon;
  final List<TemplateItem> items;

  const ShoppingTemplate({
    required this.title,
    required this.category,
    required this.icon,
    required this.items,
  });
}

const List<ShoppingTemplate> kReadyTemplates = [
  ShoppingTemplate(
    title: 'Haftalık Temel Market',
    category: 'Market',
    icon: Icons.shopping_cart_outlined,
    items: [
      TemplateItem('Süt (Tam Yağlı)', 2, 'Lt', 42.0),
      TemplateItem("Yumurta (15'li)", 1, 'Paket', 95.0),
      TemplateItem('Domates', 1.5, 'Kg', 45.0),
      TemplateItem('Tam Buğday Ekmek', 2, 'Adet', 25.0),
      TemplateItem('Beyaz Peynir', 0.5, 'Kg', 260.0),
    ],
  ),
  ShoppingTemplate(
    title: 'Pazar Kahvaltısı',
    category: 'Kahvaltı',
    icon: Icons.free_breakfast_outlined,
    items: [
      TemplateItem('Siyah Zeytin', 0.5, 'Kg', 220.0),
      TemplateItem('Kaşar Peyniri', 1, 'Paket', 165.0),
      TemplateItem('Tereyağı', 1, 'Paket', 140.0),
      TemplateItem('Simit', 4, 'Adet', 15.0),
    ],
  ),
  ShoppingTemplate(
    title: 'Öğrenci Evi İhtiyaçları',
    category: 'Ev',
    icon: Icons.home_outlined,
    items: [
      TemplateItem('Makarna', 3, 'Paket', 24.0),
      TemplateItem('Domates Salçası', 1, 'Adet', 55.0),
      TemplateItem('Bulaşık Deterjanı', 1, 'Adet', 75.0),
      TemplateItem('Kağıt Havlu', 1, 'Paket', 110.0),
    ],
  ),
  ShoppingTemplate(
    title: 'Spor & Beslenme',
    category: 'Sağlık',
    icon: Icons.fitness_center_outlined,
    items: [
      TemplateItem('Tavuk Göğsü', 1, 'Kg', 210.0),
      TemplateItem('Yulaf Ezmesi', 1, 'Paket', 65.0),
      TemplateItem('Muz', 1, 'Kg', 75.0),
      TemplateItem('Süzme Yoğurt', 1, 'Adet', 95.0),
    ],
  ),
];

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('alisveris_listesi.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, fileName);

    return openDatabase(
      path,
      version: 2,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createCatalogTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ProductCatalog (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        unit TEXT NOT NULL,
        price REAL NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createCatalogTable(db);
    }
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ShoppingLists (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ListItems (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        list_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        estimated_price REAL NOT NULL,
        is_checked INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (list_id) REFERENCES ShoppingLists (id) ON DELETE CASCADE
      )
    ''');

    await _createCatalogTable(db);

    final now = DateTime.now().toIso8601String();

    final list1Id = await db.insert('ShoppingLists', {
      'title': 'Haftalık Market',
      'category': 'Market',
      'created_at': now,
    });

    final sampleItems1 = [
      {
        'list_id': list1Id,
        'name': 'Tam Yağlı Süt',
        'quantity': 2.0,
        'unit': 'Lt',
        'estimated_price': 42.0,
        'is_checked': 1,
      },
      {
        'list_id': list1Id,
        'name': 'Gezen Tavuk Yumurtası',
        'quantity': 1.0,
        'unit': 'Paket',
        'estimated_price': 95.0,
        'is_checked': 1,
      },
      {
        'list_id': list1Id,
        'name': 'Salkım Domates',
        'quantity': 1.5,
        'unit': 'Kg',
        'estimated_price': 48.0,
        'is_checked': 0,
      },
      {
        'list_id': list1Id,
        'name': 'Sızma Zeytinyağı',
        'quantity': 1.0,
        'unit': 'Lt',
        'estimated_price': 340.0,
        'is_checked': 0,
      },
      {
        'list_id': list1Id,
        'name': 'Ekşi Mayalı Ekmek',
        'quantity': 2.0,
        'unit': 'Adet',
        'estimated_price': 35.0,
        'is_checked': 0,
      },
    ];
    for (final item in sampleItems1) {
      await db.insert('ListItems', item);
    }

    final list2Id = await db.insert('ShoppingLists', {
      'title': 'Ev & Temizlik',
      'category': 'Ev',
      'created_at': now,
    });

    final sampleItems2 = [
      {
        'list_id': list2Id,
        'name': 'Çamaşır Deterjanı',
        'quantity': 1.0,
        'unit': 'Adet',
        'estimated_price': 210.0,
        'is_checked': 1,
      },
      {
        'list_id': list2Id,
        'name': "Kağıt Havlu (6'lı)",
        'quantity': 1.0,
        'unit': 'Paket',
        'estimated_price': 115.0,
        'is_checked': 0,
      },
      {
        'list_id': list2Id,
        'name': 'Bulaşık Süngeri',
        'quantity': 2.0,
        'unit': 'Paket',
        'estimated_price': 30.0,
        'is_checked': 0,
      },
    ];
    for (final item in sampleItems2) {
      await db.insert('ListItems', item);
    }
  }

  Future<void> upsertCatalogProducts(List<CatalogProduct> products) async {
    final db = await database;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final product in products) {
        batch.insert(
          'ProductCatalog',
          product.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<CatalogProduct>> getAllCatalogProducts() async {
    final db = await database;
    final maps = await db.query('ProductCatalog', orderBy: 'name ASC');
    return maps.map((m) => CatalogProduct.fromMap(m)).toList();
  }

  Future<String?> getLastCatalogUpdate() async {
    final db = await database;
    final res = await db.rawQuery(
      'SELECT MAX(updated_at) as last_date FROM ProductCatalog',
    );
    return res.first['last_date'] as String?;
  }

  Future<List<ShoppingListModel>> getAllListsWithStats() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT
        l.id,
        l.title,
        l.category,
        l.created_at,
        COUNT(i.id) AS total_items,
        COALESCE(SUM(CASE WHEN i.is_checked = 1 THEN 1 ELSE 0 END), 0) AS checked_items,
        COALESCE(SUM(i.quantity * i.estimated_price), 0) AS total_price
      FROM ShoppingLists l
      LEFT JOIN ListItems i ON l.id = i.list_id
      GROUP BY l.id
      ORDER BY l.id DESC
    ''');
    return rows.map(ShoppingListModel.fromMap).toList();
  }

  Future<int> createList(String title, String category) async {
    final db = await database;
    return db.insert('ShoppingLists', {
      'title': title.trim(),
      'category': category,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> deleteList(int id) async {
    final db = await database;
    await db.delete('ShoppingLists', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<ListItemModel>> getItemsByList(int listId) async {
    final db = await database;
    final rows = await db.query(
      'ListItems',
      where: 'list_id = ?',
      whereArgs: [listId],
      orderBy: 'is_checked ASC, id DESC',
    );
    return rows.map(ListItemModel.fromMap).toList();
  }

  Future<int> insertItem(ListItemModel item) async {
    final db = await database;
    return db.insert('ListItems', item.toMap());
  }

  Future<void> toggleItemChecked(int id, bool isChecked) async {
    final db = await database;
    await db.update(
      'ListItems',
      {'is_checked': isChecked ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteItem(int id) async {
    final db = await database;
    await db.delete('ListItems', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> createListFromTemplate(ShoppingTemplate template) async {
    final db = await database;
    return db.transaction((txn) async {
      final listId = await txn.insert('ShoppingLists', {
        'title': template.title,
        'category': template.category,
        'created_at': DateTime.now().toIso8601String(),
      });
      for (final item in template.items) {
        await txn.insert('ListItems', {
          'list_id': listId,
          'name': item.name,
          'quantity': item.quantity,
          'unit': item.unit,
          'estimated_price': item.estimatedPrice,
          'is_checked': 0,
        });
      }
      return listId;
    });
  }
}

String formatQty(double q) {
  return q == q.roundToDouble() ? q.toInt().toString() : q.toStringAsFixed(1);
}

String formatTL(double amount) {
  return '₺${amount.toStringAsFixed(2)}';
}

String _normalizeTurkish(String input) {
  return input
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı')
      .toLowerCase()
      .trim();
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  final GlobalKey<_ListsScreenState> _listsKey = GlobalKey<_ListsScreenState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          ListsScreen(key: _listsKey),
          TemplatesScreen(
            onTemplateCopied: () {
              _listsKey.currentState?.loadLists();
              setState(() => _selectedIndex = 0);
            },
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFD8F3EE),
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
          if (index == 0) {
            _listsKey.currentState?.loadLists();
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist, color: AppColors.primary),
            label: 'Sepetim',
          ),
          NavigationDestination(
            icon: Icon(Icons.copy_all_outlined),
            selectedIcon: Icon(Icons.copy_all, color: AppColors.primary),
            label: 'Şablonlar',
          ),
        ],
      ),
    );
  }
}

class ListsScreen extends StatefulWidget {
  const ListsScreen({super.key});

  @override
  State<ListsScreen> createState() => _ListsScreenState();
}

class _ListsScreenState extends State<ListsScreen> {
  List<ShoppingListModel> _lists = [];
  bool _isLoading = true;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    loadLists();
    _syncPrices(silent: true);
  }

  Future<void> loadLists() async {
    final data = await DatabaseHelper.instance.getAllListsWithStats();
    if (!mounted) return;
    setState(() {
      _lists = data;
      _isLoading = false;
    });
  }

  Future<void> _syncPrices({bool silent = false}) async {
    if (_isSyncing) return;
    setState(() => _isSyncing = true);
    try {
      final products = await PriceApiService().fetchCatalog();
      await DatabaseHelper.instance.upsertCatalogProducts(products);
      if (!mounted) return;
      if (!silent) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text('${products.length} ürün fiyatı güncellendi.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    } catch (_) {
      if (!mounted) return;
      if (!silent) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            const SnackBar(
              content: Text('İnternet yok, kayıtlı son fiyatlar kullanılıyor.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }

  Future<void> _showCreateListDialog() async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => const _CreateListDialog(),
    );
    if (created == true) {
      loadLists();
    }
  }

  Future<void> _confirmDeleteList(ShoppingListModel list) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Listeyi Sil',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Text(
          '"${list.title}" listesi ve içindeki tüm ürünler silinecek. Onaylıyor musun?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (confirmed == true && list.id != null) {
      await DatabaseHelper.instance.deleteList(list.id!);
      loadLists();
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalBudgetAll = _lists.fold<double>(
      0,
      (sum, item) => sum + item.totalEstimatedPrice,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sepetim'),
        actions: [
          IconButton(
            tooltip: 'Fiyatları Güncelle',
            onPressed: _isSyncing ? null : () => _syncPrices(),
            icon: _isSyncing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Chip(
              backgroundColor: AppColors.primarySoft,
              side: BorderSide.none,
              label: Text(
                'Toplam ${formatTL(totalBudgetAll)}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _lists.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.shopping_bag_outlined,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Henüz sepetin boş',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Yeni bir liste oluştur veya Şablonlar sekmesinden ekle.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: _lists.length,
                  itemBuilder: (context, index) {
                    final list = _lists[index];
                    final percent = (list.progress * 100).round();

                    return Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 14),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ListDetailScreen(shoppingList: list),
                            ),
                          );
                          loadLists();
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySoft,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      list.category,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    formatTL(list.totalEstimatedPrice),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.accent,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  IconButton(
                                    tooltip: 'Listeyi sil',
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 20,
                                      color: AppColors.textMuted,
                                    ),
                                    onPressed: () => _confirmDeleteList(list),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                list.title,
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${list.checkedItems} / ${list.totalItems} ürün alındı',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  Text(
                                    '%$percent',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: list.progress,
                                  minHeight: 8,
                                  backgroundColor: const Color(0xFFEDF2F0),
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                    AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateListDialog,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Yeni Liste'),
      ),
    );
  }
}

class _CreateListDialog extends StatefulWidget {
  const _CreateListDialog();

  @override
  State<_CreateListDialog> createState() => _CreateListDialogState();
}

class _CreateListDialogState extends State<_CreateListDialog> {
  final TextEditingController _titleController = TextEditingController();
  String _selectedCategory = 'Market';
  bool _isSaving = false;

  static const List<String> _categories = [
    'Market',
    'Ev',
    'Kahvaltı',
    'Sağlık',
    'Genel',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving || _titleController.text.trim().isEmpty) return;
    setState(() => _isSaving = true);
    await DatabaseHelper.instance.createList(
      _titleController.text,
      _selectedCategory,
    );
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Yeni Alışveriş Listesi',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Liste Adı',
                hintText: 'Örn: Hafta Sonu Marketi',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Kategori',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _categories.map((cat) {
                return ChoiceChip(
                  label: Text(cat),
                  selected: _selectedCategory == cat,
                  selectedColor: AppColors.primarySoft,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('İptal'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _submit,
          child: const Text('Oluştur'),
        ),
      ],
    );
  }
}

class ListDetailScreen extends StatefulWidget {
  final ShoppingListModel shoppingList;

  const ListDetailScreen({super.key, required this.shoppingList});

  @override
  State<ListDetailScreen> createState() => _ListDetailScreenState();
}

class _ListDetailScreenState extends State<ListDetailScreen> {
  List<ListItemModel> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final data =
        await DatabaseHelper.instance.getItemsByList(widget.shoppingList.id!);
    if (!mounted) return;
    setState(() {
      _items = data;
      _isLoading = false;
    });
  }

  Future<void> _showAddItemBottomSheet() async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AddItemBottomSheet(listId: widget.shoppingList.id!),
    );

    if (added == true) {
      _loadItems();
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalCount = _items.length;
    final checkedCount = _items.where((i) => i.isChecked).length;
    final progress =
        totalCount == 0 ? 0.0 : (checkedCount / totalCount).clamp(0.0, 1.0);
    final totalBudget = _items.fold<double>(0, (s, i) => s + i.lineTotal);
    final cartTotal = _items
        .where((i) => i.isChecked)
        .fold<double>(0, (s, i) => s + i.lineTotal);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.shoppingList.title),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.darkBg,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SEPETTEKİ TUTAR',
                          style: TextStyle(
                            color: Color(0xFF9CB5AD),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatTL(cartTotal),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'TAHMİNİ TOPLAM',
                          style: TextStyle(
                            color: Color(0xFF9CB5AD),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatTL(totalBudget),
                          style: const TextStyle(
                            color: AppColors.accent,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$checkedCount / $totalCount ürün tamamlandı',
                      style: const TextStyle(
                        color: Color(0xFF9CB5AD),
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '%${(progress * 100).round()}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: const Color(0xFF244037),
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(AppColors.accent),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Bu listede henüz ürün yok.\nAşağıdaki butondan ürün ekleyebilirsin.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: _items.length,
                        itemBuilder: (context, index) {
                          final item = _items[index];
                          return Card(
                            elevation: 0,
                            margin: const EdgeInsets.only(bottom: 10),
                            color: item.isChecked
                                ? const Color(0xFFF1F5F3)
                                : Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: const BorderSide(color: AppColors.border),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              leading: Checkbox(
                                value: item.isChecked,
                                activeColor: AppColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                onChanged: (val) async {
                                  await DatabaseHelper.instance
                                      .toggleItemChecked(
                                    item.id!,
                                    val ?? false,
                                  );
                                  _loadItems();
                                },
                              ),
                              title: Text(
                                item.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  color: item.isChecked
                                      ? AppColors.textMuted
                                      : AppColors.textDark,
                                  decoration: item.isChecked
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: Text(
                                '${formatQty(item.quantity)} ${item.unit}  •  Birim: ${formatTL(item.estimatedPrice)}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    formatTL(item.lineTotal),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                      color: item.isChecked
                                          ? AppColors.textMuted
                                          : AppColors.primary,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Ürünü sil',
                                    icon: const Icon(
                                      Icons.close,
                                      size: 18,
                                      color: AppColors.textMuted,
                                    ),
                                    onPressed: () async {
                                      await DatabaseHelper.instance
                                          .deleteItem(item.id!);
                                      _loadItems();
                                    },
                                  ),
                                ],
                              ),
                              onTap: () async {
                                await DatabaseHelper.instance.toggleItemChecked(
                                  item.id!,
                                  !item.isChecked,
                                );
                                _loadItems();
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddItemBottomSheet,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Ürün Ekle'),
      ),
    );
  }
}

class _AddItemBottomSheet extends StatefulWidget {
  final int listId;

  const _AddItemBottomSheet({required this.listId});

  @override
  State<_AddItemBottomSheet> createState() => _AddItemBottomSheetState();
}

class _AddItemBottomSheetState extends State<_AddItemBottomSheet> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _qtyCtrl = TextEditingController(text: '1');
  final TextEditingController _priceCtrl = TextEditingController();

  List<CatalogProduct> _catalog = [];
  String _selectedUnit = 'Adet';
  bool _isSaving = false;
  bool _priceAutoFilled = false;

  static const List<String> _units = ['Adet', 'Kg', 'Lt', 'Paket'];

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  Future<void> _loadCatalog() async {
    final products = await DatabaseHelper.instance.getAllCatalogProducts();
    if (!mounted) return;
    setState(() => _catalog = products);
  }

  String _mapCatalogUnit(String rawUnit) {
    final u = _normalizeTurkish(rawUnit);
    if (u == 'kg') return 'Kg';
    if (u == 'lt' || u == 'l') return 'Lt';
    if (u == 'paket' || u == 'koli' || u == 'kutu') return 'Paket';
    return 'Adet';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveItem() async {
    if (_isSaving || _nameCtrl.text.trim().isEmpty) return;
    setState(() => _isSaving = true);

    final qty =
        double.tryParse(_qtyCtrl.text.trim().replaceAll(',', '.')) ?? 1.0;
    final price =
        double.tryParse(_priceCtrl.text.trim().replaceAll(',', '.')) ?? 0.0;

    await DatabaseHelper.instance.insertItem(
      ListItemModel(
        listId: widget.listId,
        name: _nameCtrl.text.trim(),
        quantity: qty <= 0 ? 1.0 : qty,
        unit: _selectedUnit,
        estimatedPrice: price < 0 ? 0.0 : price,
      ),
    );

    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Listeye Ürün Ekle',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                return Autocomplete<CatalogProduct>(
                  displayStringForOption: (option) => option.name,
                  optionsBuilder: (TextEditingValue textEditingValue) {
                    final query = _normalizeTurkish(textEditingValue.text);
                    if (query.isEmpty) {
                      return const Iterable<CatalogProduct>.empty();
                    }
                    return _catalog.where(
                      (item) => _normalizeTurkish(item.name).contains(query),
                    );
                  },
                  onSelected: (CatalogProduct selection) {
                    setState(() {
                      _nameCtrl.text = selection.name;
                      _priceCtrl.text = selection.price.toStringAsFixed(2);
                      _selectedUnit = _mapCatalogUnit(selection.unit);
                      _priceAutoFilled = true;
                    });
                  },
                  fieldViewBuilder: (
                    context,
                    textController,
                    focusNode,
                    onFieldSubmitted,
                  ) {
                    return TextField(
                      controller: textController,
                      focusNode: focusNode,
                      autofocus: true,
                      textInputAction: TextInputAction.next,
                      onChanged: (val) {
                        _nameCtrl.text = val;
                        if (_priceAutoFilled) {
                          setState(() => _priceAutoFilled = false);
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'Ürün Adı',
                        hintText: 'Örn: Süt, Yumurta, Domates...',
                        border: const OutlineInputBorder(),
                        suffixIcon: _priceAutoFilled
                            ? const Tooltip(
                                message: 'Fiyat katalogdan dolduruldu',
                                child: Icon(
                                  Icons.auto_awesome,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                              )
                            : null,
                      ),
                    );
                  },
                  optionsViewBuilder: (context, onSelected, options) {
                    return Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        elevation: 6,
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: 210,
                            maxWidth: constraints.maxWidth,
                          ),
                          child: ListView.separated(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            itemCount: options.length,
                            separatorBuilder: (_, _) => const Divider(
                              height: 1,
                              color: AppColors.border,
                            ),
                            itemBuilder: (context, index) {
                              final option = options.elementAt(index);
                              return ListTile(
                                dense: true,
                                title: Text(
                                  option.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                subtitle: Text(
                                  option.category,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                trailing: Text(
                                  formatTL(option.price),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                  ),
                                ),
                                onTap: () => onSelected(option),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            if (_priceAutoFilled) ...[
              const SizedBox(height: 6),
              const Text(
                'Fiyat katalogdan otomatik dolduruldu (istersen değiştirebilirsin).',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _qtyCtrl,
                    textInputAction: TextInputAction.next,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Miktar',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _priceCtrl,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _saveItem(),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Birim Fiyat (₺)',
                      hintText: '0.00',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Text(
              'Ölçü Birimi',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _units.map((u) {
                return ChoiceChip(
                  label: Text(u),
                  selected: _selectedUnit == u,
                  selectedColor: AppColors.primarySoft,
                  onSelected: (_) => setState(() => _selectedUnit = u),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _isSaving ? null : _saveItem,
                child: const Text(
                  'Ürünü Kaydet',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TemplatesScreen extends StatelessWidget {
  final VoidCallback onTemplateCopied;

  const TemplatesScreen({super.key, required this.onTemplateCopied});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hazır Şablonlar'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: kReadyTemplates.length,
        itemBuilder: (context, index) {
          final template = kReadyTemplates[index];
          final totalEst = template.items.fold<double>(
            0,
            (s, i) => s + (i.quantity * i.estimatedPrice),
          );

          return Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 14),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(template.icon, color: AppColors.primary),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              template.title,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                            Text(
                              '${template.items.length} ürün  •  Tahmini ${formatTL(totalEst)}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    template.items.map((e) => e.name).join(', '),
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.copy, size: 18),
                      label: const Text(
                        'Listelerime Kopyala',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      onPressed: () async {
                        await DatabaseHelper.instance
                            .createListFromTemplate(template);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                '"${template.title}" listelerine eklendi.',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        onTemplateCopied();
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}