import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/ui/core/theme/ql17m_theme.dart';

class M05QuantitySheet extends StatefulWidget {
  const M05QuantitySheet({super.key});

  @override
  State<M05QuantitySheet> createState() => _M05QuantitySheetState();
}

class _M05QuantitySheetState extends State<M05QuantitySheet> {
  int _quantity = 24;
  bool _markedDefective = false;

  void _add(int delta) {
    setState(() {
      _quantity = (_quantity + delta).clamp(0, 99999);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Ql17mColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        MediaQuery.of(context).padding.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Ql17mColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Ql17mColors.matchGreenBg,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.check_rounded,
                  size: 14,
                  color: Ql17mColors.matchGreen,
                ),
                SizedBox(width: 4),
                Flexible(
                  child: Text(
                    'Đã nhận diện SKU · 0,8 giây',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Ql17mColors.matchGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Ql17mColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.inventory_2_outlined,
                  color: Ql17mColors.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Nước suối Aqua 500ml',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Ql17mColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'SKU NU-AQ500 · EAN-13 8934588012345',
                      style: TextStyle(
                        fontSize: 12,
                        color: Ql17mColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Row(
            children: <Widget>[
              Expanded(
                child: _SkuMetaTile(label: 'Vị trí', value: 'A2-03'),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _SkuMetaTile(label: 'ĐVT', value: 'Chai'),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _SkuMetaTile(label: 'Nhóm', value: 'Đồ uống'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Số lượng thực tế',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Ql17mColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              SizedBox(
                width: 64,
                height: 64,
                child: FilledButton(
                  onPressed: () => _add(-1),
                  style: FilledButton.styleFrom(
                    backgroundColor: Ql17mColors.background,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Icon(
                    Icons.remove_rounded,
                    size: 28,
                    color: Ql17mColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 64,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Ql17mColors.primary, width: 2),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Text(
                        '$_quantity',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: Ql17mColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'chai',
                        style: TextStyle(
                          fontSize: 14,
                          color: Ql17mColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 64,
                height: 64,
                child: FilledButton(
                  onPressed: () => _add(1),
                  style: FilledButton.styleFrom(
                    backgroundColor: Ql17mColors.primary,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    size: 28,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: _QuickChip(label: '+1', onTap: () => _add(1)),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _QuickChip(label: '+6 (lốc)', onTap: () => _add(6)),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _QuickChip(label: '+24 (thùng)', onTap: () => _add(24)),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _QuickChip(
                  label: 'Xóa',
                  isDanger: true,
                  onTap: () {
                    setState(() {
                      _quantity = 0;
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Row(
            children: <Widget>[
              Icon(
                Icons.visibility_off_outlined,
                size: 14,
                color: Ql17mColors.textSecondary,
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Tồn sổ sách được ẩn để kiểm đếm khách quan',
                  style: TextStyle(
                    fontSize: 12,
                    color: Ql17mColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              SizedBox(
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _markedDefective = !_markedDefective;
                    });
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: _markedDefective
                          ? Ql17mColors.deficitRed
                          : Ql17mColors.primary,
                      width: 1.5,
                    ),
                    backgroundColor: _markedDefective
                        ? Ql17mColors.deficitRedBg
                        : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: Icon(
                    Icons.warning_amber_rounded,
                    color: _markedDefective
                        ? Ql17mColors.deficitRed
                        : Ql17mColors.primary,
                  ),
                  label: Text(
                    'Hàng lỗi',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _markedDefective
                          ? Ql17mColors.deficitRed
                          : Ql17mColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).pop(_quantity),
                    style: FilledButton.styleFrom(
                      backgroundColor: Ql17mColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.check_rounded, color: Colors.white),
                    label: const Text(
                      'Lưu & quét tiếp',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SkuMetaTile extends StatelessWidget {
  const _SkuMetaTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Ql17mColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Ql17mColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Ql17mColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.label,
    required this.onTap,
    this.isDanger = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Ql17mColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Ql17mColors.border),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isDanger ? Ql17mColors.deficitRed : Ql17mColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
