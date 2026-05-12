import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:prarunafoundation_new_app/app/models/store_product_model.dart';
import 'package:prarunafoundation_new_app/app/pages/main_page/store_page/store_product_details_page.dart';
import 'package:prarunafoundation_new_app/app/services/guest_service/store_service.dart';
import 'package:prarunafoundation_new_app/common/common.dart';
import 'package:prarunafoundation_new_app/common/utils/constants.dart';
import 'package:prarunafoundation_new_app/config/colors.dart';
import 'package:prarunafoundation_new_app/config/styles.dart';

class VendorProfilePage extends StatefulWidget {
  const VendorProfilePage({super.key, required this.product});

  final StoreProductModel product;

  @override
  State<VendorProfilePage> createState() => _VendorProfilePageState();
}

class _VendorProfilePageState extends State<VendorProfilePage> {
  bool _isLoading = true;
  List<StoreProductModel> _sellerProducts = [];

  String get _sellerName => (widget.product.sellerName ?? '').trim();
  String get _sellerHeadline => (widget.product.sellerHeadline ?? '').trim();
  String get _sellerAbout => (widget.product.sellerAbout ?? '').trim();
  String get _sellerRate => (widget.product.sellerRate ?? '').trim();

  @override
  void initState() {
    super.initState();
    _loadProductsBySeller();
  }

  Future<void> _loadProductsBySeller() async {
    if (_sellerName.isEmpty) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _sellerProducts = [];
        });
      }
      return;
    }
    setState(() => _isLoading = true);
    final list = await StoreService.getProductsBySeller(_sellerName);
    if (!mounted) return;
    setState(() {
      _sellerProducts = list;
      _isLoading = false;
    });
  }

  String _imageUrl(String? image) {
    if (image == null || image.isEmpty) return '';
    if (image.startsWith('http')) return image;
    final cleaned = image.startsWith('/') ? image.substring(1) : image;
    return '${Constants.dommain}/$cleaned';
  }

  @override
  Widget build(BuildContext context) {
    final avatarLetter = _sellerName.isNotEmpty ? _sellerName[0].toUpperCase() : 'S';
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Vendor Profile', style: style16Bold()),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _loadProductsBySeller,
        color: green77(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: padding(horizontal: 14, vertical: 10),
          children: [
            Container(
              width: double.infinity,
              padding: padding(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade200),
                borderRadius: borderRadius(radius: 12),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: Colors.red.shade100,
                    child: Text(
                      avatarLetter,
                      style: style20Bold().copyWith(color: red49),
                    ),
                  ),
                  space(10),
                  Text(_sellerName.isEmpty ? 'Seller' : _sellerName, style: style20Bold()),
                  if (_sellerHeadline.isNotEmpty) ...[
                    space(4),
                    Text(
                      _sellerHeadline,
                      style: style14Regular().copyWith(color: Colors.grey.shade700),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  space(10),
                  Text(
                    _sellerAbout.isEmpty
                        ? 'Seller profile details will be updated soon.'
                        : _sellerAbout,
                    style: style12Regular().copyWith(color: Colors.grey.shade700, height: 1.4),
                    textAlign: TextAlign.center,
                  ),
                  space(12),
                  Row(
                    children: [
                      Expanded(
                        child: _statTile('Products', '${_sellerProducts.length}'),
                      ),
                      space(0, width: 10),
                      Expanded(
                        child: _statTile('Rating', _sellerRate.isEmpty ? '-' : _sellerRate),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            space(14),
            Text('Products by this Seller', style: style16Bold()),
            space(8),
            if (_isLoading) ..._buildShimmerList(),
            if (!_isLoading && _sellerProducts.isEmpty)
              _buildEmptyProductsState(),
            if (!_isLoading && _sellerProducts.isNotEmpty)
              ..._sellerProducts.map(_buildProductCard),
          ],
        ),
      ),
    );
  }

  Widget _statTile(String title, String value) {
    return Container(
      padding: padding(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: borderRadius(radius: 10),
      ),
      child: Column(
        children: [
          Text(value, style: style16Bold().copyWith(color: green77())),
          space(4),
          Text(title, style: style12Regular().copyWith(color: Colors.grey.shade700)),
        ],
      ),
    );
  }

  List<Widget> _buildShimmerList() {
    return List<Widget>.generate(4, (index) {
      return Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: borderRadius(radius: 12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: borderRadius(radius: 8),
                ),
              ),
              space(0, width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(height: 12, color: Colors.white),
                    space(6),
                    Container(height: 10, width: 120, color: Colors.white),
                    space(10),
                    Container(height: 12, width: 70, color: Colors.white),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildEmptyProductsState() {
    return Container(
      width: double.infinity,
      padding: padding(horizontal: 14, vertical: 20),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: borderRadius(radius: 12),
      ),
      child: Column(
        children: [
          Icon(Icons.storefront_outlined, size: 34, color: Colors.grey.shade400),
          space(8),
          Text(
            'No products found for this seller',
            style: style14Regular().copyWith(color: Colors.grey.shade700),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(StoreProductModel item) {
    final image = _imageUrl(item.image);
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => StoreProductDetailsPage(product: item),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: borderRadius(radius: 12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: borderRadius(radius: 8),
              child: image.isEmpty
                  ? Container(
                      width: 78,
                      height: 78,
                      color: Colors.grey.shade200,
                      child: Icon(Icons.image_not_supported, color: Colors.grey.shade400),
                    )
                  : CachedNetworkImage(
                      imageUrl: image,
                      width: 78,
                      height: 78,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: Colors.grey.shade200),
                      errorWidget: (_, __, ___) =>
                          Icon(Icons.image_not_supported, color: Colors.grey.shade400),
                    ),
            ),
            space(0, width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: style14Regular().copyWith(
                      color: Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  space(6),
                  Text(
                    '₹${(item.priceWithDiscount ?? item.price ?? 0).toStringAsFixed(0)}',
                    style: style16Bold().copyWith(color: green77()),
                  ),
                  space(4),
                  Text(
                    item.categoryTitle ?? item.categoryName ?? 'Product',
                    style: style12Regular().copyWith(color: Colors.grey.shade700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
