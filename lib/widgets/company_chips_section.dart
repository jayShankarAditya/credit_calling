import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CompanyChipsSection extends StatelessWidget {
  final String label;
  final List<String> companies;
  final ValueChanged<String> onAdd;
  final ValueChanged<int> onRemove;
  final int? lockedIndex;

  const CompanyChipsSection({
    super.key,
    required this.label,
    required this.companies,
    required this.onAdd,
    required this.onRemove,
    this.lockedIndex,
  });

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(
              width: 140,
              child: Text(
                label,
                style: const TextStyle(
                  color: AppColors.primaryBlue,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: SizedBox(
                height: 44,
                child: TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    hintText: 'Enter company name',
                    hintStyle: TextStyle(
                      color: AppColors.grey400,
                      fontSize: 13,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide:
                          const BorderSide(color: AppColors.borderColor),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () {
                  final text = controller.text.trim();
                  if (text.isNotEmpty) {
                    onAdd(text);
                    controller.clear();
                  }
                },
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.grey400,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.add,
                    color: AppColors.white,
                    size: 24,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (companies.isNotEmpty) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: List.generate(companies.length, (index) {
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(
                      color: index == lockedIndex ? AppColors.grey200 : AppColors.chipBackground,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: index == lockedIndex ? AppColors.grey400 : AppColors.chipBorder),
                    ),
                    child: Text(
                      companies[index],
                      style: TextStyle(
                        color: index == lockedIndex ? AppColors.grey600 : AppColors.black,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (index != lockedIndex)
                  Positioned(
                    top: -8,
                    right: -8,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => onRemove(index),
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.deleteIcon,
                              width: 1.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 13,
                            color: AppColors.deleteIcon,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ],
    );
  }
}
