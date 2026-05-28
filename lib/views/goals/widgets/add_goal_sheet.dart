import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/icon_helper.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/goal.dart';
import '../../../providers/finance_provider.dart';

class AddGoalSheet extends StatefulWidget {
  const AddGoalSheet({super.key});

  @override
  State<AddGoalSheet> createState() => _AddGoalSheetState();
}

class _AddGoalSheetState extends State<AddGoalSheet> {
  final _goalFormKey = GlobalKey<FormState>();
  final TextEditingController _goalNameController = TextEditingController();
  final TextEditingController _goalTargetController = TextEditingController();
  final TextEditingController _goalNotesController = TextEditingController();
  DateTime _goalTargetDate = DateTime.now().add(const Duration(days: 90));
  String _selectedIcon = 'laptop';
  int _selectedColor = 0xFFC4F232; // Default neon

  // Available icon keys for selection
  final List<String> _goalIcons = [
    'laptop',
    'flight',
    'home',
    'favorite',
    'school',
    'directions_car',
    'sports_esports',
    'shopping_bag',
  ];

  // Available colors for selection
  final List<int> _goalColors = [
    0xFFC4F232, // Neon Lime Green
    0xFF3B82F6, // Sky Blue
    0xFF10B981, // Emerald Green
    0xFFEC4899, // Hot Pink
    0xFFF59E0B, // Amber Orange
    0xFF8B5CF6, // Deep Violet
    0xFFEF4444, // Sunset Red
    0xFF6B7280, // Sleek Gray
  ];

  @override
  void dispose() {
    _goalNameController.dispose();
    _goalTargetController.dispose();
    _goalNotesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBg : AppColors.lightBg,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        border: Border.all(
          color: Color(_selectedColor).withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Form(
        key: _goalFormKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                'Buat Celengan Impian',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              const SizedBox(height: 20),

              // Goal Name Input
              TextFormField(
                controller: _goalNameController,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black,
                ),
                decoration: InputDecoration(
                  labelText: 'Nama Impian',
                  labelStyle: TextStyle(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                  hintText: 'cth: Beli Macbook Pro M3',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Nama impian tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Goal Target Amount Input
              TextFormField(
                controller: _goalTargetController,
                keyboardType: TextInputType.number,
                inputFormatters: [ThousandSeparatorInputFormatter()],
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black,
                ),
                decoration: InputDecoration(
                  labelText: 'Target Nominal',
                  labelStyle: TextStyle(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                  hintText: 'cth: 25.000.000',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return 'Nominal target wajib diisi';
                  }
                  final num = double.tryParse(val.replaceAll('.', ''));
                  if (num == null || num <= 0) {
                    return 'Nominal harus lebih besar dari 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Target Date Row
              InkWell(
                onTap: () {
                  showDatePicker(
                    context: context,
                    initialDate: _goalTargetDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(
                      const Duration(days: 365 * 10),
                    ),
                  ).then((date) {
                    if (date != null) {
                      setState(() => _goalTargetDate = date);
                    }
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Target Pencapaian',
                        style: TextStyle(
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                      ),
                      Text(
                        DateFormat(
                          'dd MMMM yyyy',
                          'id_ID',
                        ).format(_goalTargetDate),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Notes Input (Optional)
              TextFormField(
                controller: _goalNotesController,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black,
                ),
                decoration: InputDecoration(
                  labelText: 'Catatan / Alasan (Opsional)',
                  labelStyle: TextStyle(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                  hintText: 'Tulis motivasi Anda menabung...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Icon Selector Row
              Text(
                'Pilih Icon Kategori',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _goalIcons.length,
                  itemBuilder: (context, index) {
                    final iconKey = _goalIcons[index];
                    final isSel = _selectedIcon == iconKey;
                    return GestureDetector(
                      onTap: () =>
                          setState(() => _selectedIcon = iconKey),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSel
                              ? Color(_selectedColor).withOpacity(0.2)
                              : Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSel
                                ? Color(_selectedColor)
                                : Colors.grey.withOpacity(0.3),
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          IconHelper.getIconData(iconKey),
                          color: isSel
                              ? Color(_selectedColor)
                              : (isDark
                                    ? Colors.white60
                                    : Colors.black54),
                          size: 20,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // Color Selector Row
              Text(
                'Pilih Warna Aksen',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 38,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _goalColors.length,
                  itemBuilder: (context, index) {
                    final colValue = _goalColors[index];
                    final isSel = _selectedColor == colValue;
                    return GestureDetector(
                      onTap: () => setState(
                        () => _selectedColor = colValue,
                      ),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Color(colValue),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSel
                                ? (isDark
                                      ? Colors.white
                                      : Colors.black87)
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 32),

              // Save Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(_selectedColor),
                  foregroundColor: _selectedColor == 0xFFC4F232
                      ? Colors.black
                      : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  if (!_goalFormKey.currentState!.validate()) return;

                  final newGoal = Goal(
                    id: DateTime.now().millisecondsSinceEpoch
                        .toString(),
                    name: _goalNameController.text.trim(),
                    targetAmount: double.parse(
                      _goalTargetController.text.replaceAll('.', ''),
                    ),
                    savedAmount: 0.0,
                    targetDate: _goalTargetDate,
                    colorValue: _selectedColor,
                    iconName: _selectedIcon,
                    notes: _goalNotesController.text.trim().isEmpty
                        ? null
                        : _goalNotesController.text.trim(),
                  );

                  Provider.of<FinanceProvider>(
                    context,
                    listen: false,
                  ).addGoal(newGoal);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Celengan Impian berhasil dibuat!'),
                    ),
                  );
                },
                child: const Text(
                  'Buat Celengan',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
