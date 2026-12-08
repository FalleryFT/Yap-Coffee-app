import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_notification.dart';
import '../../cart/viewmodel/cart_view_model.dart';
import '../model/coffee_item_model.dart';
import '../model/menu_options.dart';
import 'menu_option_controls.dart';
import 'selected_item_summary_card.dart';

/// Dipanggil saat pelanggan menekan tombol konfirmasi di sheet.
typedef AddToCartCallback = void Function(
  CoffeeItem item,
  int quantity,
  SizeOption? size,
  SugarOption? sugar,
  List<MenuAddon> addons,
);

/// Sheet pilihan ukuran, tingkat manis, tambahan, dan jumlah sebelum masuk keranjang.
/// Ukuran dan tingkat manis mengikuti yang diatur admin untuk menu ini (CoffeeItem.sizes/sugarLevels);
/// bagian yang kosong tidak ditampilkan.
class AddToCartSheet extends StatefulWidget {
  final CoffeeItem item;
  final AddToCartCallback? onAddToCart;

  /// Pilihan awal; dipakai saat mengubah baris yang sudah ada di keranjang.
  /// Null = pilihan bawaan dari admin.
  final int initialQuantity;
  final SizeOption? initialSize;
  final SugarOption? initialSugar;
  final Set<int> initialAddonIds;
  final String confirmLabel;

  /// Batas jumlah yang boleh dipilih; null = mengikuti stok menu.
  final int? maxQuantity;

  const AddToCartSheet({
    super.key,
    required this.item,
    this.onAddToCart,
    this.initialQuantity = 1,
    this.initialSize,
    this.initialSugar,
    this.initialAddonIds = const {},
    this.confirmLabel = 'Masukan Keranjang',
    this.maxQuantity,
  });

  static Future<void> show(
    BuildContext context, {
    required CoffeeItem item,
    AddToCartCallback? onAddToCart,
    int initialQuantity = 1,
    SizeOption? initialSize,
    SugarOption? initialSugar,
    Set<int> initialAddonIds = const {},
    String confirmLabel = 'Masukan Keranjang',
    int? maxQuantity,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      // Lebar sheet mengikuti konten aplikasi (maks 480), bukan lebar jendela.
      builder: (_) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppLayout.maxContentWidth),
        child: AddToCartSheet(
          item: item,
          onAddToCart: onAddToCart,
          initialQuantity: initialQuantity,
          initialSize: initialSize,
          initialSugar: initialSugar,
          initialAddonIds: initialAddonIds,
          confirmLabel: confirmLabel,
          maxQuantity: maxQuantity,
        ),
      ),
    );
  }

  @override
  State<AddToCartSheet> createState() => _AddToCartSheetState();
}

class _AddToCartSheetState extends State<AddToCartSheet> {
  /// Batas jumlah: yang terkecil antara stok menu dan [AddToCartSheet.maxQuantity].
  int? get _stockCap {
    final stock = widget.item.stock;
    final limit = widget.maxQuantity;
    if (stock == null) return limit;
    if (limit == null) return stock;
    return limit < stock ? limit : stock;
  }

  bool get _canIncrement {
    final cap = _stockCap;
    return cap == null || _quantity < cap;
  }

  late int _quantity = widget.initialQuantity;

  @override
  void initState() {
    super.initState();
    final cap = _stockCap;
    if (cap != null && _quantity > cap) {
      _quantity = cap > 0 ? cap : 1;
    }
    // Stok habis tidak bisa dipesan sama sekali.
    if (cap != null && cap <= 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        AppNotification.warning(
          context,
          '${widget.item.name} sedang habis.',
        );
        Navigator.of(context).pop();
      });
    }
  }
  late SizeOption? _selectedSize = widget.initialSize == null
      ? widget.item.defaultSize
      : widget.item.sizeByLabel(widget.initialSize!.label);
  late SugarOption? _selectedSugar = widget.initialSugar == null
      ? widget.item.defaultSugar
      : widget.item.sugarByLabel(widget.initialSugar!.label);
  late final Set<int> _selectedAddonIds = {...widget.initialAddonIds};

  List<MenuAddon> get _selectedAddons => widget.item.addons
      .where((a) => _selectedAddonIds.contains(a.id))
      .toList();

  int get _calculatedPrice =>
      CartViewModel.unitPriceFor(
        widget.item,
        _selectedSize,
        _selectedAddons,
      ) *
      _quantity;

  String get _variantSummary => CartViewModel.variantFor(
        widget.item,
        _selectedSize,
        _selectedSugar,
        _selectedAddons,
      );

  void _toggleAddon(MenuAddon addon) {
    setState(() {
      if (!_selectedAddonIds.remove(addon.id)) {
        _selectedAddonIds.add(addon.id);
      }
    });
  }

  void _onAddPressed() {
    final cap = _stockCap;
    if (cap != null && _quantity > cap) {
      AppNotification.warning(context, 'Stok tersisa $cap.');
      return;
    }
    widget.onAddToCart?.call(
      widget.item,
      _quantity,
      _selectedSize,
      _selectedSugar,
      _selectedAddons,
    );
    Navigator.of(context).pop();
  }

  /// Ukuran gelas membesar mengikuti urutan daftar dari admin.
  double _iconSizeFor(int index) => 20.0 + (index * 3).clamp(0, 12);

  @override
  Widget build(BuildContext context) {
    const sectionTitle = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: AppColors.textDark,
    );

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 18,
        bottom: MediaQuery.paddingOf(context).bottom + 20,
      ),
      // Dengan banyak pilihan, isi sheet bisa lebih tinggi dari layar kecil; gulir bila perlu.
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Tambahkan Menu',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  behavior: HitTestBehavior.opaque,
                  child: const Padding(
                    padding: EdgeInsets.all(4.0),
                    child: Icon(
                      Icons.close_rounded,
                      color: AppColors.textDark,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SelectedItemSummaryCard(
              item: widget.item,
              variant: _variantSummary,
              totalPrice: _calculatedPrice,
              quantity: _quantity,
              canIncrement: _canIncrement,
              // Sisa stok yang masih boleh dipesan ditampilkan di popup, bukan di kartu menu.
              stockNote: _stockCap == null ? '' : 'Stok tersedia: $_stockCap',
              onDecrement: () {
                if (_quantity > 1) setState(() => _quantity--);
              },
              onIncrement: () {
                if (_canIncrement) setState(() => _quantity++);
              },
            ),
            if (widget.item.hasSizeChoices) ...[
              const SizedBox(height: 22),
              const Text('Pilih Ukuran', style: sectionTitle),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final sizes = widget.item.sizes;
                  // Sampai 3 ukuran sebaris; lebih dari itu dua per baris.
                  final perRow = sizes.length <= 3 ? sizes.length : 2;
                  const gap = 12.0;
                  final width =
                      (constraints.maxWidth - gap * (perRow - 1)) / perRow;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (int i = 0; i < sizes.length; i++)
                        SizedBox(
                          width: width,
                          child: CupSizeOption(
                            title: sizes[i].label,
                            detail: sizes[i].caption,
                            iconSize: _iconSizeFor(i),
                            isSelected: _selectedSize?.label == sizes[i].label,
                            onTap: () => setState(
                              () => _selectedSize = sizes[i],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
            if (widget.item.hasSugarChoices) ...[
              const SizedBox(height: 22),
              const Text('Tingkat Manis', style: sectionTitle),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final sugar in widget.item.sugarLevels)
                    SugarLevelChip(
                      label: sugar.label,
                      isSelected: _selectedSugar?.label == sugar.label,
                      onTap: () => setState(() => _selectedSugar = sugar),
                    ),
                ],
              ),
            ],
            if (widget.item.addons.isNotEmpty) ...[
              const SizedBox(height: 22),
              const Text('Tambahan (opsional)', style: sectionTitle),
              const SizedBox(height: 10),
              for (final addon in widget.item.addons) ...[
                AddonOptionTile(
                  label: addon.label,
                  extraPrice: addon.extraPrice,
                  isSelected: _selectedAddonIds.contains(addon.id),
                  onTap: () => _toggleAddon(addon),
                ),
                const SizedBox(height: 8),
              ],
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _onAddPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonDark,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  widget.confirmLabel,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Alur standar: buka sheet, tambahkan ke keranjang, lalu tampilkan
/// notifikasi "ditambahkan ke keranjang" di atas layar.
Future<void> openAddToCartSheet(BuildContext context, CoffeeItem item) async {
  if (item.soldOut) {
    AppNotification.warning(context, '${item.name} sedang habis.');
    return;
  }
  // Sisa stok setelah dikurangi yang sudah ada di keranjang.
  final remaining = CartViewModel.instance.remainingStockFor(item);
  if (remaining != null && remaining <= 0) {
    AppNotification.warning(
      context,
      'Stok ${item.name} sudah mencapai batas di keranjang.',
    );
    return;
  }
  return AddToCartSheet.show(
    context,
    item: item,
    maxQuantity: remaining,
    onAddToCart: (coffeeItem, quantity, size, sugar, addons) {
      CartViewModel.instance.addCoffeeItem(
        item: coffeeItem,
        quantity: quantity,
        size: size,
        sugar: sugar,
        addons: addons,
      );
      AppNotification.cartAdded(
        context,
        itemName: coffeeItem.name,
        variant: CartViewModel.variantFor(coffeeItem, size, sugar, addons),
      );
    },
  );
}