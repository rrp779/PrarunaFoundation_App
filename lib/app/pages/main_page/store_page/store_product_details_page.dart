import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:prarunafoundation_new_app/app/models/store_product_model.dart';
import 'package:prarunafoundation_new_app/app/pages/authentication_page/login_page.dart';
import 'package:prarunafoundation_new_app/app/pages/main_page/home_page/cart_page/cart_page.dart';
import 'package:prarunafoundation_new_app/app/pages/main_page/store_page/vendor_profile_page.dart';
import 'package:prarunafoundation_new_app/app/services/guest_service/store_service.dart';
import 'package:prarunafoundation_new_app/app/services/user_service/cart_service.dart';
import 'package:prarunafoundation_new_app/common/common.dart';
import 'package:prarunafoundation_new_app/common/components.dart';
import 'package:prarunafoundation_new_app/common/data/app_data.dart';
import 'package:prarunafoundation_new_app/common/enums/error_enum.dart';
import 'package:prarunafoundation_new_app/common/utils/constants.dart';
import 'package:prarunafoundation_new_app/common/utils/app_text.dart';
import 'package:prarunafoundation_new_app/config/assets.dart';
import 'package:prarunafoundation_new_app/config/colors.dart';
import 'package:prarunafoundation_new_app/config/styles.dart';

class StoreProductDetailsPage extends StatefulWidget {
  const StoreProductDetailsPage({super.key, required this.product});

  final StoreProductModel product;

  @override
  State<StoreProductDetailsPage> createState() => _StoreProductDetailsPageState();
}

class _StoreProductDetailsPageState extends State<StoreProductDetailsPage> {
  int _selectedImage = 0;
  int _qty = 1;
  int _selectedTab = 0;
  bool _isAddingToCart = false;
  bool _isBuyingNow = false;

  List<dynamic> _comments = [];
  bool _isLoadingComments = false;
  bool _isSubmittingComment = false;
  bool _hasLoadedComments = false;
  final TextEditingController _commentController = TextEditingController();

  String _url(String? p) {
    if (p == null || p.isEmpty) return '';
    if (p.startsWith('http')) return p;
    final cleaned = p.startsWith('/') ? p.substring(1) : p;
    return '${Constants.dommain}/$cleaned';
  }

  List<String> get _gallery {
    final list = <String>[];
    final first = _url(widget.product.image);
    if (first.isNotEmpty) list.add(first);
    for (final i in widget.product.images) {
      final u = _url(i);
      if (u.isNotEmpty && !list.contains(u)) list.add(u);
    }
    return list;
  }

  @override
  void initState() {
    super.initState();
    _comments = List<dynamic>.from(widget.product.comments);
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final images = _gallery;
    final hasDiscount = (product.discount ?? 0) > 0 && product.priceWithDiscount != null;
    final price = product.priceWithDiscount ?? product.price ?? 0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Product Details', style: style16Bold()),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (images.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: CachedNetworkImage(
                  imageUrl: images[_selectedImage.clamp(0, images.length - 1)],
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(color: Colors.grey.shade200),
                  errorWidget: (_, __, ___) => Container(
                    color: Colors.grey.shade200,
                    alignment: Alignment.center,
                    child: const Icon(Icons.broken_image_outlined),
                  ),
                ),
              ),
            if (images.length > 1) ...[
              space(8),
              SizedBox(
                height: 54,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: images.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final selected = _selectedImage == i;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedImage = i),
                      child: Container(
                        width: 62,
                        height: 54,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: selected ? green77() : Colors.grey.shade300,
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: CachedNetworkImage(
                            imageUrl: images[i],
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
            space(10),
            Text(
              product.title ?? '',
              style: style16Bold().copyWith(height: 1.25),
            ),
            space(6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chip(product.categoryTitle ?? product.categoryName ?? 'Product'),
                if ((product.sellerName ?? '').isNotEmpty) _chip(product.sellerName!),
                if ((product.type ?? '').isNotEmpty) _chip(product.type!),
              ],
            ),
            space(10),
            Row(
              children: [
                Text(
                  '₹${price.toStringAsFixed(0)}',
                  style: style20Bold().copyWith(color: green77()),
                ),
                if (hasDiscount) ...[
                  space(0, width: 8),
                  Text(
                    '₹${(product.price ?? 0).toStringAsFixed(0)}',
                    style: style12Regular().copyWith(
                      color: Colors.grey,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  space(0, width: 6),
                  Text(
                    '${(product.discount ?? 0).toStringAsFixed(0)}% off',
                    style: style12Regular().copyWith(color: Colors.redAccent),
                  ),
                ],
              ],
            ),
            space(10),
            Row(
              children: [
                Text('Quantity', style: style12Regular().copyWith(color: Colors.black87)),
                space(0, width: 10),
                _qtyButton(Icons.remove, () {
                  if (_qty > 1) setState(() => _qty--);
                }),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text('$_qty', style: style14Bold()),
                ),
                _qtyButton(Icons.add, () => setState(() => _qty++)),
              ],
            ),
            space(14),
            Row(
              children: [
                Expanded(
                  child: _ctaButton(
                    icon: Icons.shopping_cart_outlined,
                    label: 'Add to Cart',
                    outlined: false,
                    loading: _isAddingToCart,
                    onTap: _handleAddToCart,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ctaButton(
                    icon: Icons.shopping_bag_outlined,
                    label: 'Buy now',
                    outlined: true,
                    loading: _isBuyingNow,
                    onTap: _handleBuyNow,
                  ),
                ),
              ],
            ),
            space(16),
            _buildTabs(),
            space(10),
            _buildTabContent(),
          ],
        ),
      ),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: style10Regular().copyWith(color: Colors.black87)),
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 16, color: Colors.black87),
      ),
    );
  }

  Widget _ctaButton({
    required IconData icon,
    required String label,
    required bool outlined,
    required VoidCallback onTap,
    bool loading = false,
  }) {
    return InkWell(
      onTap: loading ? null : onTap,
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: outlined ? Colors.white : green77(),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: green77()),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading)
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    outlined ? green77() : Colors.white,
                  ),
                ),
              )
            else ...[
              Icon(icon, size: 16, color: outlined ? green77() : Colors.white),
              const SizedBox(width: 6),
              Text(
                label,
                style: style12Regular().copyWith(
                  color: outlined ? green77() : Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<bool> _ensureLoggedInForCart() async {
    final token = await AppData.getAccessToken();
    if (token.trim().isNotEmpty) return true;
    if (!mounted) return false;
    await _showLoginRequiredDialog();
    return false;
  }

  Future<void> _showLoginRequiredDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: padding(horizontal: 18, vertical: 24),
          child: directionality(
            child: Container(
              padding: padding(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: whiteFF_26,
                borderRadius: borderRadius(radius: 16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    AppAssets.loginEmptyStateSvg,
                    width: 210,
                    fit: BoxFit.contain,
                  ),
                  space(12),
                  Text(
                    appText.privateContent,
                    style: style16Bold(),
                    textAlign: TextAlign.center,
                  ),
                  space(6),
                  Text(
                    appText.privateContentDesc,
                    style: style12Regular().copyWith(color: grey5E),
                    textAlign: TextAlign.center,
                  ),
                  space(14),
                  button(
                    onTap: () async {
                      backRoute();
                      await nextRoute(LoginPage.pageName);
                    },
                    width: 92,
                    height: 34,
                    text: appText.login,
                    bgColor: red49,
                    textColor: Colors.white,
                    borderColor: red49,
                    raduis: 8,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<bool> _addProductToCart() async {
    final id = widget.product.id;
    if (id == null) {
      showSnackBar(
        ErrorEnum.error,
        null,
        desc: 'Product not available',
        context: context,
      );
      return false;
    }
    return CartService.addStoreProduct(
      productId: id,
      quantity: _qty,
    );
  }

  Future<void> _handleAddToCart() async {
    if (_isAddingToCart || _isBuyingNow) return;
    setState(() => _isAddingToCart = true);
    final loggedIn = await _ensureLoggedInForCart();
    if (!loggedIn) {
      if (mounted) setState(() => _isAddingToCart = false);
      return;
    }
    final ok = await _addProductToCart();
    if (!mounted) return;
    setState(() => _isAddingToCart = false);
    showSnackBar(
      ok ? ErrorEnum.success : ErrorEnum.error,
      null,
      desc: ok ? 'Added to cart successfully' : 'Failed to add to cart',
      context: context,
    );
  }

  Future<void> _handleBuyNow() async {
    if (_isAddingToCart || _isBuyingNow) return;
    setState(() => _isBuyingNow = true);
    final loggedIn = await _ensureLoggedInForCart();
    if (!loggedIn) {
      if (mounted) setState(() => _isBuyingNow = false);
      return;
    }
    final ok = await _addProductToCart();
    if (!mounted) return;
    setState(() => _isBuyingNow = false);
    if (ok) {
      showSnackBar(
        ErrorEnum.success,
        null,
        desc: 'Added to cart successfully',
        context: context,
      );
      await nextRoute(CartPage.pageName);
    } else {
      showSnackBar(
        ErrorEnum.error,
        null,
        desc: 'Failed to add to cart',
        context: context,
      );
    }
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: style14Bold()),
    );
  }

  Widget _buildTabs() {
    const labels = ['Description', 'Specifications', 'Comments', 'Reviews', 'Seller'];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(10),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(labels.length, (i) {
            final selected = _selectedTab == i;
            return GestureDetector(
              onTap: () => _onTabSelected(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: selected ? red49 : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  labels[i],
                  style: style12Regular().copyWith(
                    color: selected ? red49 : Colors.black87,
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  void _onTabSelected(int i) {
    if (_selectedTab == i) return;
    setState(() => _selectedTab = i);
    if (i == 2) {
      _loadCommentsIfNeeded();
    }
  }

  Future<void> _loadCommentsIfNeeded({bool force = false}) async {
    final id = widget.product.id;
    if (id == null) return;

    // Prefer comments already present on product detail response, if any.
    if (!force && !_hasLoadedComments && widget.product.comments.isNotEmpty && _comments.isNotEmpty) {
      _hasLoadedComments = true;
      return;
    }

    if (_isLoadingComments) return;
    setState(() => _isLoadingComments = true);
    try {
      final list = await StoreService.getProductComments(id);
      if (!mounted) return;
      setState(() {
        if (list.isNotEmpty || _comments.isEmpty) {
          _comments = List<dynamic>.from(list);
        }
        _hasLoadedComments = true;
      });
    } catch (_) {
      // Ignore; UI will show empty state.
    } finally {
      if (mounted) setState(() => _isLoadingComments = false);
    }
  }

  Widget _buildTabContent() {
    switch (_selectedTab) {
      case 0:
        return _buildDescriptionTab();
      case 1:
        return _buildSpecificationsTab();
      case 2:
        return _buildCommentsTab();
      case 3:
        return _buildReviewsTab();
      case 4:
        return _buildSellerTab();
      default:
        return const SizedBox();
    }
  }

  Widget _boxed(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }

  Widget _buildDescriptionTab() {
    final product = widget.product;
    return _boxed(
      (product.description ?? '').trim().isEmpty
          ? Text(
              'Details will be updated soon.',
              style: style12Regular().copyWith(color: Colors.grey),
            )
          : HtmlWidget(
              product.description!,
              textStyle: style12Regular().copyWith(height: 1.45, color: Colors.black87),
            ),
    );
  }

  Widget _buildSpecificationsTab() {
    final specs = [
      ...widget.product.selectedSpecifications,
      ...widget.product.selectableSpecifications,
    ];

    if (specs.isEmpty) {
      return _boxed(
        Column(
          children: [
            Icon(
              Icons.inventory_2_outlined,
              color: Colors.grey.shade400,
              size: 40,
            ),
            space(8),
            Text(
              'No specifications available',
              style: style14Bold().copyWith(color: Colors.grey),
            ),
            space(4),
            Text(
              'This product has no specifications listed.',
              style: style12Regular().copyWith(color: Colors.grey.shade500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Product Specifications', style: style14Bold()),
        space(10),
        ...specs.map((spec) => _specTile(spec)).toList(),
      ],
    );
  }

  Widget _lineSpec(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(k, style: style12Regular().copyWith(color: Colors.black87))),
          Expanded(
            child: Text(
              v,
              textAlign: TextAlign.end,
              style: style12Regular().copyWith(color: Colors.grey.shade700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentsTab() {
    final comments = _comments;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _boxed(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Have a Question?', style: style14Bold()),
              space(4),
              Text(
                'Leave a comment; other users and the instructor will be able to assist you.',
                style: style12Regular().copyWith(color: Colors.grey.shade700),
              ),
            ],
          ),
        ),
        space(10),
        _boxed(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Leave a Comment', style: style14Bold()),
              space(8),
              TextField(
                controller: _commentController,
                minLines: 4,
                maxLines: 6,
                decoration: InputDecoration(
                  hintText: 'Write your comment...',
                  border: OutlineInputBorder(borderRadius: borderRadius(radius: 8)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: borderRadius(radius: 8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
              ),
              space(10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Comments approval\nYour comment will be visible after admin approval.',
                      style: style10Regular().copyWith(color: Colors.grey.shade600),
                    ),
                  ),
                  button(
                    onTap: _isSubmittingComment ? () {} : _submitComment,
                    width: 140,
                    height: 36,
                    text: _isSubmittingComment ? 'Submitting...' : 'Submit Comment',
                    bgColor: red49,
                    textColor: Colors.white,
                    borderColor: red49,
                    raduis: 8,
                  ),
                ],
              ),
            ],
          ),
        ),
        space(10),
        if (_isLoadingComments && comments.isEmpty)
          _boxed(
            SizedBox(
              height: 70,
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: red49),
                ),
              ),
            ),
          )
        else if (comments.isEmpty)
          _boxed(
            Column(
              children: [
                Icon(Icons.chat_bubble_outline, color: red49, size: 28),
                space(8),
                Text('No comments yet', style: style14Bold()),
                space(4),
                Text(
                  'Be the first to ask a question.',
                  style: style12Regular().copyWith(color: Colors.grey.shade700),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          ...comments.map((c) => _boxed(_commentTile(c))).toList(),
      ],
    );
  }

  Widget _commentTile(dynamic item) {
    final m = item is Map ? item : <String, dynamic>{};
    final user = (m['user'] is Map) ? (m['user'] as Map) : const {};
    final name = (user['full_name'] ?? m['name'] ?? 'User').toString();
    final text = (m['comment'] ?? m['message'] ?? m['description'] ?? '').toString();
    final dateRaw = (m['created_at'] ?? m['date'] ?? m['createdAt'] ?? m['time'] ?? '').toString();
    final dateText = _formatDateTime(dateRaw);
    final avatarLetter = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'U';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.red.shade100,
              child: Text(avatarLetter, style: style12Regular().copyWith(color: red49)),
            ),
            space(0, width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: style14Bold()),
                  if (dateText.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(dateText, style: style10Regular().copyWith(color: Colors.grey.shade600)),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (text.isNotEmpty) ...[
          space(6),
          Text(text, style: style12Regular().copyWith(color: Colors.grey.shade700)),
        ],
      ],
    );
  }

  String _formatDateTime(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return '';
    final dt = DateTime.tryParse(s);
    if (dt == null) return s;
    String two(int v) => v.toString().padLeft(2, '0');
    final d = '${two(dt.day)}/${two(dt.month)}/${dt.year}';
    final hh = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final t = '${two(hh)}:${two(dt.minute)} $ampm';
    return '$d  $t';
  }

  Future<void> _submitComment() async {
    if (_isSubmittingComment) return;
    final id = widget.product.id;
    if (id == null) return;

    final comment = _commentController.text.trim();
    if (comment.isEmpty) {
      showSnackBar(
        ErrorEnum.alert,
        null,
        desc: 'Please write a comment',
        context: context,
      );
      return;
    }

    final token = await AppData.getAccessToken();
    if (token.trim().isEmpty) {
      if (!mounted) return;
      showSnackBar(
        ErrorEnum.alert,
        null,
        desc: 'Please login to comment',
        context: context,
      );
      return;
    }

    setState(() => _isSubmittingComment = true);
    final ok = await StoreService.submitComment(id, comment);
    if (!mounted) return;
    setState(() => _isSubmittingComment = false);

    if (ok) {
      final now = DateTime.now().toIso8601String();
      setState(() {
        _comments.insert(0, {
          'name': 'You',
          'comment': comment,
          'created_at': now,
        });
      });
      _commentController.clear();
      await _loadCommentsIfNeeded(force: true);
      if (!mounted) return;
      showSnackBar(
        ErrorEnum.success,
        null,
        desc: 'Comment submitted successfully',
        context: context,
      );
    } else {
      showSnackBar(
        ErrorEnum.error,
        null,
        desc: 'Failed to submit comment',
        context: context,
      );
    }
  }

  Widget _buildReviewsTab() {
    final p = widget.product;
    final reviews = p.reviews;
    final rate = p.rate ?? 0;
    final count = p.reviewsCount ?? reviews.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _boxed(
          Row(
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(rate.toStringAsFixed(1), style: style20Bold()),
                    space(4),
                    Text('$count Reviews', style: style10Regular().copyWith(color: Colors.grey.shade600)),
                  ],
                ),
              ),
              space(0, width: 12),
              Expanded(
                child: Column(
                  children: const [
                    _ReviewLine(label: 'Product Quality'),
                    _ReviewLine(label: 'Value for Money'),
                    _ReviewLine(label: 'Delivery Quality'),
                    _ReviewLine(label: 'Seller Quality'),
                  ],
                ),
              ),
            ],
          ),
        ),
        space(10),
        if (reviews.isEmpty)
          _boxed(
            Column(
              children: [
                Icon(Icons.rate_review_outlined, color: red49, size: 30),
                space(8),
                Text('Review This Product', style: style14Bold()),
                space(4),
                Text(
                  'You must purchase the product to leave a review.',
                  style: style12Regular().copyWith(color: Colors.grey.shade700),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          ...reviews.map((r) => _boxed(_reviewTile(r))).toList(),
      ],
    );
  }

  Widget _reviewTile(dynamic item) {
    final m = item is Map ? item : <String, dynamic>{};
    final user = (m['user'] is Map) ? (m['user'] as Map) : const {};
    final name = (user['full_name'] ?? m['name'] ?? 'User').toString();
    final text = (m['description'] ?? m['comment'] ?? '').toString();
    final rating = double.tryParse('${m['rate'] ?? m['rating'] ?? 0}') ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(name, style: style14Bold()),
            const Spacer(),
            Icon(Icons.star, color: Colors.amber.shade700, size: 16),
            space(0, width: 4),
            Text(rating.toStringAsFixed(1), style: style12Regular()),
          ],
        ),
        if (text.isNotEmpty) ...[
          space(6),
          Text(text, style: style12Regular().copyWith(color: Colors.grey.shade700)),
        ],
      ],
    );
  }

  Widget _buildSellerTab() {
    final p = widget.product;
    final sellerName = p.sellerName ?? 'Seller';
    final about = (p.sellerAbout ?? '').trim();
    return _boxed(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.red.shade100,
                child: Text(
                  sellerName.isNotEmpty ? sellerName[0].toUpperCase() : 'S',
                  style: style16Bold().copyWith(color: red49),
                ),
              ),
              space(0, width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sellerName, style: style14Bold()),
                    if ((p.sellerHeadline ?? '').isNotEmpty)
                      Text(
                        p.sellerHeadline!,
                        style: style12Regular().copyWith(color: Colors.grey.shade700),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
          space(10),
          Text(
            about.isEmpty ? 'Seller profile details will be updated soon.' : about,
            style: style12Regular().copyWith(color: Colors.grey.shade700, height: 1.4),
          ),
          space(12),
          Align(
            alignment: Alignment.centerRight,
            child: button(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => VendorProfilePage(
                      product: widget.product,
                    ),
                  ),
                );
              },
              width: 160,
              height: 36,
              text: 'View Vendor Profile',
              bgColor: red49,
              textColor: Colors.white,
              borderColor: red49,
              raduis: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _specTile(dynamic item) {
    final map = item is Map ? item : <String, dynamic>{};
    final title = (map['title'] ?? map['name'] ?? '').toString();
    final value = (map['value'] ?? map['description'] ?? '').toString();
    if (title.isEmpty && value.isEmpty) return const SizedBox();
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty) Text(title, style: style12Regular().copyWith(color: Colors.black87)),
          if (value.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(value, style: style12Regular().copyWith(color: Colors.grey.shade700)),
          ],
        ],
      ),
    );
  }

  Widget _faqTile(dynamic item) {
    final map = item is Map ? item : <String, dynamic>{};
    final question = (map['title'] ?? map['question'] ?? '').toString();
    final answer = (map['answer'] ?? map['description'] ?? '').toString();
    if (question.isEmpty && answer.isEmpty) return const SizedBox();
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (question.isNotEmpty) Text(question, style: style12Regular().copyWith(color: Colors.black87)),
          if (answer.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(answer, style: style12Regular().copyWith(color: Colors.grey.shade700)),
          ],
        ],
      ),
    );
  }
}

class _ReviewLine extends StatelessWidget {
  const _ReviewLine({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: style10Regular().copyWith(color: Colors.black87)),
          ),
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
