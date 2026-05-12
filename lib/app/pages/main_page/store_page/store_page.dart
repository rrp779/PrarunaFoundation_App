import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shimmer/shimmer.dart';
import 'package:prarunafoundation_new_app/app/models/store_product_model.dart';
import 'package:prarunafoundation_new_app/app/pages/main_page/store_page/store_product_details_page.dart';
import 'package:prarunafoundation_new_app/app/services/guest_service/store_service.dart';
import 'package:prarunafoundation_new_app/common/common.dart';
import 'package:prarunafoundation_new_app/common/utils/constants.dart';
import 'package:prarunafoundation_new_app/config/assets.dart';
import 'package:prarunafoundation_new_app/config/colors.dart';
import 'package:prarunafoundation_new_app/config/styles.dart';

class StorePage extends StatefulWidget {
  const StorePage({super.key});

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  static const double _headerCartOuter = 8 + 22 + 8;
  static const double _headerCartGap = 12;

  List<StoreProductModel> products = [];
  List<StoreProductModel> filteredProducts = [];
  bool isLoading = true;
  bool hasError = false;
  final TextEditingController searchController = TextEditingController();
  final TextEditingController vendorController = TextEditingController();
  final TextEditingController vendorSearchController = TextEditingController();

  Timer? _vendorSearchDebounce;
  int _vendorSearchRequestId = 0;
  bool _vendorPanelOpen = false;
  bool _vendorSearchLoading = false;
  List<String> _vendorSuggestions = [];

  bool freeOnly = false;
  bool freeShippingOnly = false;
  bool discountOnly = false;
  String sortBy = 'all';
  String? selectedStoreCategory;

  bool filterVirtual = false;
  bool filterPhysical = false;
  bool onlyAvailable = false;
  bool onlyPoints = false;
  bool onlyFeatured = false;

  RangeValues priceRange = const RangeValues(0, 200000);

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  @override
  void dispose() {
    _vendorSearchDebounce?.cancel();
    searchController.dispose();
    vendorSearchController.dispose();
    vendorController.dispose();
    super.dispose();
  }

  void _loadVendorSuggestions(
    String q,
    int requestId,
    VoidCallback? sheetRefresh,
  ) {
    if (!mounted || requestId != _vendorSearchRequestId) return;
    final names = <String>{};
    final lower = q.toLowerCase();
    for (final p in products) {
      final n = p.sellerName?.trim();
      if (n != null && n.isNotEmpty && n.toLowerCase().contains(lower)) {
        names.add(n);
      }
    }
    final list = names.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    setState(() {
      _vendorSearchLoading = false;
      _vendorSuggestions = list;
    });
    sheetRefresh?.call();
  }

  void _scheduleVendorSearch(VoidCallback? sheetRefresh) {
    final q = vendorSearchController.text.trim();
    if (q.length < 3) {
      _vendorSearchDebounce?.cancel();
      setState(() {
        _vendorSuggestions = [];
        _vendorSearchLoading = false;
      });
      sheetRefresh?.call();
      return;
    }
    setState(() {
      _vendorSearchLoading = true;
      _vendorSuggestions = [];
    });
    sheetRefresh?.call();
    _vendorSearchDebounce?.cancel();
    _vendorSearchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      final q2 = vendorSearchController.text.trim();
      if (q2.length < 3) {
        setState(() {
          _vendorSuggestions = [];
          _vendorSearchLoading = false;
        });
        sheetRefresh?.call();
        return;
      }
      final id = ++_vendorSearchRequestId;
      _loadVendorSuggestions(q2, id, sheetRefresh);
    });
  }

  Future<void> loadProducts() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });
    try {
      final serverOptions = <String>[];
      if (onlyAvailable) serverOptions.add('only_available');
      if (onlyPoints) serverOptions.add('with_point');

      final types = <String>[];
      if (filterVirtual) types.add('virtual');
      if (filterPhysical) types.add('physical');

      String? serverSort;
      switch (sortBy) {
        case 'highest_price':
          serverSort = 'expensive';
          break;
        case 'lowest_price':
          serverSort = 'inexpensive';
          break;
        case 'bestsellers':
          serverSort = 'bestsellers';
          break;
        case 'top_rated':
          serverSort = 'best_rates';
          break;
        default:
          serverSort = null;
      }

      final result = await StoreService.getProducts(
        free: freeOnly ? true : null,
        freeShipping: freeShippingOnly ? true : null,
        discount: discountOnly ? true : null,
        sort: serverSort,
        types: types.isEmpty ? null : types,
        cat: null,
        options: serverOptions.isEmpty ? null : serverOptions,
      );

      if (!mounted) return;
      setState(() {
        products = result;
        isLoading = false;
        hasError = false;
        _syncPriceRangeToData();
        _applyFilters();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        hasError = true;
      });
    }
  }

  void _syncPriceRangeToData() {
    if (products.isEmpty) return;
    final maxP = products
        .map((e) => e.price ?? 0)
        .reduce(math.max)
        .clamp(1000.0, 5000000.0);
    priceRange = RangeValues(0, math.max(200000, maxP));
  }

  void _applyFilters() {
    var list = List<StoreProductModel>.from(products);

    final q = searchController.text.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list
          .where((p) =>
              (p.title ?? '').toLowerCase().contains(q) ||
              (p.sellerName ?? '').toLowerCase().contains(q))
          .toList();
    }

    if (selectedStoreCategory != null &&
        selectedStoreCategory!.isNotEmpty) {
      final sel = selectedStoreCategory!.toLowerCase();
      list = list.where((p) {
        final t =
            (p.categoryTitle ?? p.categoryName ?? '').toLowerCase();
        return t == sel;
      }).toList();
    }

    if (onlyFeatured) {
      list = list.where((p) {
        final disc = p.discount ?? 0;
        final title = (p.title ?? '').toLowerCase();
        return disc > 0 || title.contains('featured');
      }).toList();
    }

    final minP = priceRange.start;
    final maxP = priceRange.end;
    list = list.where((p) {
      final pr = p.price ?? 0;
      return pr >= minP && pr <= maxP;
    }).toList();

    final vq = vendorController.text.trim().toLowerCase();
    if (vq.isNotEmpty) {
      list = list
          .where((p) => (p.sellerName ?? '').toLowerCase().contains(vq))
          .toList();
    }

    switch (sortBy) {
      case 'newest':
        list.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
        break;
      default:
        break;
    }

    filteredProducts = list;
  }

  bool get _hasActiveFilters {
    if (freeOnly || freeShippingOnly || discountOnly) return true;
    if (sortBy != 'all') return true;
    if (selectedStoreCategory != null) return true;
    if (filterVirtual || filterPhysical) return true;
    if (onlyAvailable || onlyPoints || onlyFeatured) return true;
    if (vendorController.text.trim().isNotEmpty) return true;
    if (priceRange.start > 0) return true;
    final dataMax = products.isEmpty
        ? 200000.0
        : products.map((e) => e.price ?? 0).reduce(math.max);
    final maxPrice = math.max(200000.0, dataMax);
    if (priceRange.end < maxPrice - 0.01) return true;
    return false;
  }

  void _updateClientFilters(VoidCallback? sheetRefresh, void Function() mutate) {
    setState(() {
      mutate();
      _applyFilters();
    });
    sheetRefresh?.call();
  }

  void _reloadStoreProducts(VoidCallback? sheetRefresh, void Function() mutate) {
    setState(mutate);
    sheetRefresh?.call();
    loadProducts();
  }

  void _openFilterSheet() {
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            return SizedBox(
              height: MediaQuery.sizeOf(ctx).height * 0.88,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Text('Filters', style: style16Bold()),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(sheetCtx),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: _buildFilterPanel(
                        context,
                        () => setModal(() {}),
                      ),
                    ),
                  ),
                  SizedBox(height: bottomPad > 0 ? bottomPad : 8),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _getImageUrl(String? image) {
    if (image == null || image.isEmpty) return '';
    if (image.startsWith('http')) return image;
    final cleaned = image.startsWith('/') ? image.substring(1) : image;
    return '${Constants.dommain}/$cleaned';
  }

  Future<void> openProduct(StoreProductModel product) async {
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StoreProductDetailsPage(product: product),
      ),
    );
  }

  String _sortOptionLabel(String key) {
    switch (key) {
      case 'newest':
        return 'Newest';
      case 'highest_price':
        return 'Highest Price';
      case 'lowest_price':
        return 'Lowest Price';
      case 'bestsellers':
        return 'Bestsellers';
      case 'top_rated':
        return 'Top Rated';
      case 'all':
      default:
        return 'All';
    }
  }

  Widget _sortMenuRow(String key) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            _sortOptionLabel(key),
            style: style12Regular().copyWith(color: Colors.black87),
          ),
        ),
        if (sortBy == key)
          Icon(Icons.check, size: 18, color: green77()),
      ],
    );
  }

  Widget _redBarTitle(String title) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 18,
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            color: green77(),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Expanded(
          child: Text(title, style: style14Bold()),
        ),
      ],
    );
  }

  Widget _buildVendorFilter(VoidCallback? sheetRefresh) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              setState(() {
                _vendorPanelOpen = !_vendorPanelOpen;
                if (_vendorPanelOpen) {
                  _vendorSearchDebounce?.cancel();
                  vendorSearchController.clear();
                  _vendorSuggestions = [];
                  _vendorSearchLoading = false;
                }
              });
              sheetRefresh?.call();
            },
            borderRadius: borderRadius(radius: 8),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Product Vendor',
                floatingLabelBehavior: FloatingLabelBehavior.always,
                border: OutlineInputBorder(
                  borderRadius: borderRadius(radius: 8),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: borderRadius(radius: 8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: borderRadius(radius: 8),
                  borderSide: BorderSide(color: green77()),
                ),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (vendorController.text.isNotEmpty)
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                            minWidth: 36, minHeight: 36),
                        icon: const Icon(Icons.clear,
                            size: 20, color: Colors.grey),
                        onPressed: () {
                          _vendorSearchDebounce?.cancel();
                          _updateClientFilters(sheetRefresh, () {
                            vendorController.clear();
                            vendorSearchController.clear();
                            _vendorSuggestions = [];
                            _vendorPanelOpen = false;
                            _vendorSearchLoading = false;
                          });
                        },
                      ),
                    const Icon(Icons.arrow_drop_down, color: Colors.grey),
                  ],
                ),
              ),
              child: Text(
                vendorController.text.isEmpty
                    ? 'Search and select an instructor'
                    : vendorController.text,
                style: vendorController.text.isEmpty
                    ? style12Regular().copyWith(color: Colors.grey)
                    : style12Regular().copyWith(color: Colors.black87),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
        if (_vendorPanelOpen) ...[
          space(8),
          Material(
            color: Colors.white,
            elevation: 3,
            shadowColor: Colors.black26,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: vendorSearchController,
                    autofocus: true,
                    style: style12Regular(),
                    decoration: InputDecoration(
                      hintText: 'Type instructor name…',
                      hintStyle:
                          style12Regular().copyWith(color: Colors.grey),
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: borderRadius(radius: 6),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: borderRadius(radius: 6),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: borderRadius(radius: 6),
                        borderSide: BorderSide(color: green77()),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 10),
                    ),
                    onChanged: (_) => _scheduleVendorSearch(sheetRefresh),
                  ),
                  space(10),
                  if (vendorSearchController.text.trim().length < 3)
                    Text(
                      'Please enter 3 or more characters',
                      style: style12Regular().copyWith(color: Colors.grey),
                    )
                  else if (_vendorSearchLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    )
                  else if (_vendorSuggestions.isEmpty)
                    Text(
                      'No instructors found',
                      style: style12Regular().copyWith(color: Colors.grey),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 220),
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const ClampingScrollPhysics(),
                        itemCount: _vendorSuggestions.length,
                        separatorBuilder: (_, __) =>
                            Divider(height: 1, color: Colors.grey.shade200),
                        itemBuilder: (context, i) {
                          final name = _vendorSuggestions[i];
                          return ListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 0),
                            title: Text(
                              name,
                              style: style12Regular(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () {
                              _vendorSearchDebounce?.cancel();
                              _updateClientFilters(sheetRefresh, () {
                                vendorController.text = name;
                                vendorSearchController.clear();
                                _vendorSuggestions = [];
                                _vendorPanelOpen = false;
                                _vendorSearchLoading = false;
                              });
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFilterPanel(BuildContext context,
      [VoidCallback? sheetRefresh]) {
    final dataMax = products.isEmpty
        ? 200000.0
        : products.map((e) => e.price ?? 0).reduce(math.max);
    final maxPrice = math.max(200000.0, dataMax);

    return Padding(
      padding: padding(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text('Free', style: style12Regular()),
            value: freeOnly,
            activeColor: green77(),
            onChanged: (v) =>
                _reloadStoreProducts(sheetRefresh, () => freeOnly = v),
          ),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text('Free Shipping', style: style12Regular()),
            value: freeShippingOnly,
            activeColor: green77(),
            onChanged: (v) =>
                _reloadStoreProducts(sheetRefresh, () => freeShippingOnly = v),
          ),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text('Discount', style: style12Regular()),
            value: discountOnly,
            activeColor: green77(),
            onChanged: (v) =>
                _reloadStoreProducts(sheetRefresh, () => discountOnly = v),
          ),
          space(8),
          LayoutBuilder(
            builder: (context, constraints) {
              final raw = constraints.maxWidth;
              final fieldWidth = raw.isFinite && raw > 0
                  ? raw
                  : (MediaQuery.sizeOf(context).width - 32).clamp(200.0, 600.0);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      'Sort By',
                      style: style12Regular().copyWith(color: Colors.grey),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: borderRadius(radius: 8),
                    ),
                    child: PopupMenuButton<String>(
                      useRootNavigator: true,
                      position: PopupMenuPosition.under,
                      offset: const Offset(0, 10),
                      elevation: 8,
                      shadowColor: Colors.black26,
                      color: Colors.white,
                      surfaceTintColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      constraints: BoxConstraints(
                        minWidth: fieldWidth,
                        maxWidth: fieldWidth,
                      ),
                      padding: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _sortOptionLabel(sortBy),
                                style: style12Regular()
                                    .copyWith(color: Colors.black87),
                              ),
                            ),
                            const Icon(Icons.keyboard_arrow_down,
                                color: Colors.black54, size: 20),
                          ],
                        ),
                      ),
                      itemBuilder: (ctx) => [
                        PopupMenuItem(
                          value: 'all',
                          child: _sortMenuRow('all'),
                        ),
                        PopupMenuItem(
                          value: 'newest',
                          child: _sortMenuRow('newest'),
                        ),
                        PopupMenuItem(
                          value: 'highest_price',
                          child: _sortMenuRow('highest_price'),
                        ),
                        PopupMenuItem(
                          value: 'lowest_price',
                          child: _sortMenuRow('lowest_price'),
                        ),
                        PopupMenuItem(
                          value: 'bestsellers',
                          child: _sortMenuRow('bestsellers'),
                        ),
                        PopupMenuItem(
                          value: 'top_rated',
                          child: _sortMenuRow('top_rated'),
                        ),
                      ],
                      onSelected: (v) =>
                          _reloadStoreProducts(sheetRefresh, () => sortBy = v),
                    ),
                  ),
                ],
              );
            },
          ),
          space(12),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            initiallyExpanded: true,
            title: _redBarTitle('Store Categories'),
            children: [
              ListTile(
                dense: true,
                title: const Text('classes'),
                trailing: selectedStoreCategory == 'classes'
                    ? Icon(Icons.check, color: green77(), size: 20)
                    : null,
                onTap: () => _updateClientFilters(sheetRefresh, () {
                  selectedStoreCategory =
                      selectedStoreCategory == 'classes' ? null : 'classes';
                }),
              ),
              ListTile(
                dense: true,
                title: const Text('Product'),
                trailing: selectedStoreCategory == 'Product'
                    ? Icon(Icons.check, color: green77(), size: 20)
                    : null,
                onTap: () => _updateClientFilters(sheetRefresh, () {
                  selectedStoreCategory =
                      selectedStoreCategory == 'Product' ? null : 'Product';
                }),
              ),
            ],
          ),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            initiallyExpanded: true,
            title: _redBarTitle('Product Type'),
            children: [
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text('Virtual', style: style12Regular()),
                value: filterVirtual,
                activeColor: green77(),
                onChanged: (v) => _reloadStoreProducts(
                  sheetRefresh,
                  () => filterVirtual = v ?? false,
                ),
              ),
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text('Physical', style: style12Regular()),
                value: filterPhysical,
                activeColor: green77(),
                onChanged: (v) => _reloadStoreProducts(
                  sheetRefresh,
                  () => filterPhysical = v ?? false,
                ),
              ),
            ],
          ),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            initiallyExpanded: true,
            title: _redBarTitle('More Options'),
            children: [
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text('Only Available Items', style: style12Regular()),
                value: onlyAvailable,
                activeColor: green77(),
                onChanged: (v) => _reloadStoreProducts(
                  sheetRefresh,
                  () => onlyAvailable = v ?? false,
                ),
              ),
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text('Products with Points', style: style12Regular()),
                value: onlyPoints,
                activeColor: green77(),
                onChanged: (v) => _reloadStoreProducts(
                  sheetRefresh,
                  () => onlyPoints = v ?? false,
                ),
              ),
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text('Featured', style: style12Regular()),
                value: onlyFeatured,
                activeColor: green77(),
                onChanged: (v) => _updateClientFilters(
                  sheetRefresh,
                  () => onlyFeatured = v ?? false,
                ),
              ),
            ],
          ),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            initiallyExpanded: true,
            title: _redBarTitle('Price'),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: borderRadius(radius: 8),
                          color: Colors.grey.shade50,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 8),
                          child: Center(
                            child: Text(
                              '₹${priceRange.start.clamp(0, maxPrice).toStringAsFixed(0)}',
                              style: style12Regular()
                                  .copyWith(color: Colors.black87),
                            ),
                          ),
                        ),
                      ),
                    ),
                    space(0, width: 10),
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: borderRadius(radius: 8),
                          color: Colors.grey.shade50,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 8),
                          child: Center(
                            child: Text(
                              '₹${priceRange.end.clamp(0, maxPrice).toStringAsFixed(0)}',
                              style: style12Regular()
                                  .copyWith(color: Colors.black87),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              RangeSlider(
                values: RangeValues(
                  priceRange.start.clamp(0, maxPrice),
                  priceRange.end.clamp(0, maxPrice),
                ),
                min: 0,
                max: maxPrice,
                divisions: 40,
                activeColor: green77(),
                inactiveColor: Colors.grey.shade300,
                onChanged: (v) =>
                    _updateClientFilters(sheetRefresh, () => priceRange = v),
              ),
            ],
          ),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            initiallyExpanded: true,
            title: _redBarTitle('Vendor'),
            children: [
              _buildVendorFilter(sheetRefresh),
            ],
          ),
          space(8),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: padding(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFE8E8),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: SvgPicture.asset(
                                    AppAssets.storeSvg,
                                    width: 22,
                                    height: 22,
                                    colorFilter: ColorFilter.mode(
                                        green77(), BlendMode.srcIn),
                                  ),
                                ),
                                space(0, width: 12),
                                Expanded(
                                  child: Text(
                                    'Store',
                                    style: style20Bold(),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            space(4),
                            Padding(
                              padding: const EdgeInsets.only(
                                left: _headerCartOuter + _headerCartGap,
                              ),
                              child: Text(
                                'Easily buy virtual and physical products',
                                style: style12Regular()
                                    .copyWith(color: Colors.grey),
                              ),
                            ),
                          ],
                        ),
                      ),
                      space(0, width: 8),
                      Image.asset(
                        AppAssets.storeHeaderShopPng,
                        width: 84,
                        height: 84,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.store_mall_directory_rounded,
                          size: 48,
                          color: green77().withOpacity(0.85),
                        ),
                      ),
                    ],
                  ),
                  space(12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: borderRadius(radius: 8),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: TextField(
                            controller: searchController,
                            onChanged: (_) => setState(_applyFilters),
                            style: style12Regular(),
                            decoration: InputDecoration(
                              hintText: 'Search products...',
                              hintStyle: style12Regular()
                                  .copyWith(color: Colors.grey),
                              prefixIcon: const Icon(Icons.search,
                                  color: Colors.grey, size: 20),
                              border: InputBorder.none,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ),
                      space(0, width: 8),
                      Material(
                        color: Colors.white,
                        child: InkWell(
                          onTap: _openFilterSheet,
                          borderRadius: borderRadius(radius: 8),
                          child: Container(
                            height: 44,
                            width: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: borderRadius(radius: 8),
                              border:
                                  Border.all(color: Colors.grey.shade300),
                            ),
                            child: Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.center,
                              children: [
                                Icon(Icons.tune_rounded,
                                    color: green77(), size: 22),
                                if (_hasActiveFilters)
                                  Positioned(
                                    right: 4,
                                    top: 4,
                                    child: Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: green77(),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: Colors.white, width: 1),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  space(8),
                ],
              ),
            ),
            Expanded(
              child: Container(
                color: Colors.white,
                child: isLoading
                    ? _buildShimmer()
                    : hasError
                        ? _buildEmptyState()
                        : products.isEmpty
                            ? _buildEmptyState()
                            : filteredProducts.isEmpty
                                ? Center(
                                    child: Text(
                                      'No products match your filters',
                                      style: style14Regular()
                                          .copyWith(color: Colors.grey),
                                    ),
                                  )
                                : RefreshIndicator(
                                    onRefresh: loadProducts,
                                    color: green77(),
                                    child: Container(
                                      color: Colors.white,
                                      child: ListView.builder(
                                        physics:
                                            const AlwaysScrollableScrollPhysics(),
                                        padding: padding(vertical: 8),
                                        itemCount: filteredProducts.length,
                                        itemBuilder: (context, index) {
                                          return _buildProductCard(
                                              filteredProducts[index]);
                                        },
                                      ),
                                    ),
                                  ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(StoreProductModel product) {
    final imgUrl = _getImageUrl(product.image);
    return GestureDetector(
      onTap: () => openProduct(product),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: imgUrl.isEmpty
                  ? Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey[200],
                      child: Icon(Icons.image_not_supported,
                          color: Colors.grey[400], size: 24),
                    )
                  : CachedNetworkImage(
                      imageUrl: imgUrl,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        width: 80,
                        height: 80,
                        color: Colors.grey[200],
                      ),
                      errorWidget: (context, url, error) => Container(
                        width: 80,
                        height: 80,
                        color: Colors.grey[200],
                        child: Icon(Icons.image_not_supported,
                            color: Colors.grey[400], size: 24),
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title ?? '',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 10,
                        backgroundColor: Colors.grey[300],
                        child: const Icon(Icons.person,
                            size: 12, color: Colors.white),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          product.sellerName ?? 'Amisha Hitt',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'in ${product.categoryName ?? 'classes'}',
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '₹${product.price?.toStringAsFixed(0) ?? '0'}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: green77(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        padding: padding(vertical: 8),
        itemCount: 6,
        itemBuilder: (context, index) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: SizedBox(
            height: 80,
            child: Row(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 14,
                        width: double.infinity,
                        color: Colors.white,
                      ),
                      space(8),
                      Container(
                        height: 10,
                        width: 120,
                        color: Colors.white,
                      ),
                      const Spacer(),
                      Container(
                        height: 12,
                        width: 60,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.store_outlined, size: 80, color: Colors.grey[300]),
          space(16),
          Text(
            hasError ? 'Failed to load products' : 'No products found',
            style: style14Regular().copyWith(color: Colors.grey),
          ),
          space(16),
          if (hasError)
            GestureDetector(
              onTap: loadProducts,
              child: Container(
                padding: padding(horizontal: 24, vertical: 10),
                decoration: BoxDecoration(
                  color: green77(),
                  borderRadius: borderRadius(radius: 20),
                ),
                child: Text(
                  'Retry',
                  style: style12Regular().copyWith(color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
