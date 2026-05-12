class StoreProductModel {
  final int? id;
  final String? title;
  final String? image;
  final List<String> images;
  final double? price;
  final double? priceWithDiscount;
  final double? discount;
  final String? slug;
  final String? sellerName;
  final int? sellerId;
  final String? sellerEmail;
  final String? sellerHeadline;
  final String? sellerAbout;
  final String? sellerRate;
  final String? categoryName;
  final String? label;
  final double? rate;
  final int? reviewsCount;
  final String? type;
  final String? categoryTitle;
  final bool? hasDiscount;
  final double? shippingCost;
  final String? deliveryEstimatedTime;
  final String? availability;
  final String? point;
  final String? description;
  final List<dynamic> faqs;
  final List<dynamic> selectableSpecifications;
  final List<dynamic> selectedSpecifications;
  final List<dynamic> reviews;
  final List<dynamic> comments;

  StoreProductModel({
    this.id,
    this.title,
    this.image,
    this.images = const [],
    this.price,
    this.priceWithDiscount,
    this.discount,
    this.slug,
    this.sellerName,
    this.sellerId,
    this.sellerEmail,
    this.sellerHeadline,
    this.sellerAbout,
    this.sellerRate,
    this.categoryName,
    this.label,
    this.rate,
    this.reviewsCount,
    this.type,
    this.categoryTitle,
    this.hasDiscount,
    this.shippingCost,
    this.deliveryEstimatedTime,
    this.availability,
    this.point,
    this.description,
    this.faqs = const [],
    this.selectableSpecifications = const [],
    this.selectedSpecifications = const [],
    this.reviews = const [],
    this.comments = const [],
  });

  factory StoreProductModel.fromJson(Map<String, dynamic> json) {
    final dynamic seller = json['seller'];
    String? sellerFullName;
    if (seller is Map<String, dynamic>) {
      sellerFullName = seller['full_name']?.toString();
    }
    final dynamic cat = json['category'];
    String? categoryTitleFromCat;
    if (cat is Map<String, dynamic>) {
      categoryTitleFromCat = cat['title']?.toString();
    } else if (cat != null) {
      categoryTitleFromCat = cat.toString();
    }

    final dynamic hd = json['has_discount'];
    bool? hasDiscountParsed;
    if (hd is bool) {
      hasDiscountParsed = hd;
    } else if (hd is num) {
      hasDiscountParsed = hd != 0;
    } else if (hd != null) {
      final s = hd.toString().toLowerCase();
      hasDiscountParsed = s == '1' || s == 'true';
    }

    return StoreProductModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}'),
      title: json['title']?.toString(),
      image: json['thumbnail']?.toString() ?? json['image']?.toString(),
      images: (json['images'] is List)
          ? (json['images'] as List)
              .map((e) {
                if (e is Map<String, dynamic>) {
                  return e['path']?.toString() ??
                      e['url']?.toString() ??
                      e['image']?.toString() ??
                      '';
                }
                return e?.toString() ?? '';
              })
              .where((e) => e.isNotEmpty)
              .toList()
          : const [],
      price: json['price'] == null ? null : (json['price'] as num).toDouble(),
      priceWithDiscount: json['price_with_discount'] == null
          ? null
          : (json['price_with_discount'] as num).toDouble(),
      discount: json['discount_percent'] == null
          ? null
          : (json['discount_percent'] as num).toDouble(),
      slug: json['url']?.toString() ?? json['slug']?.toString(),
      sellerName: sellerFullName ?? json['sellerName']?.toString(),
      sellerId: seller is Map<String, dynamic> && seller['id'] != null
          ? int.tryParse('${seller['id']}')
          : null,
      sellerEmail: seller is Map<String, dynamic>
          ? seller['email']?.toString()
          : null,
      sellerHeadline: seller is Map<String, dynamic>
          ? seller['headline']?.toString()
          : null,
      sellerAbout: seller is Map<String, dynamic>
          ? seller['about']?.toString()
          : null,
      sellerRate: seller is Map<String, dynamic>
          ? seller['rate']?.toString()
          : null,
      categoryName: categoryTitleFromCat,
      label: json['label']?.toString(),
      rate: json['rate'] == null ? null : (json['rate'] as num).toDouble(),
      reviewsCount: json['reviews_count'] is int
          ? json['reviews_count'] as int
          : int.tryParse('${json['reviews_count'] ?? ''}'),
      type: json['type']?.toString(),
      categoryTitle: json['category_title']?.toString(),
      hasDiscount: hasDiscountParsed,
      shippingCost: json['shipping_cost'] == null
          ? null
          : (json['shipping_cost'] as num).toDouble(),
      deliveryEstimatedTime: json['delivery_estimated_time']?.toString(),
      availability: json['availability']?.toString(),
      point: json['point']?.toString(),
      description: json['description']?.toString(),
      faqs: (json['faqs'] is List) ? List<dynamic>.from(json['faqs']) : const [],
      selectableSpecifications: (json['selectable_specifications'] is List)
          ? List<dynamic>.from(json['selectable_specifications'])
          : const [],
      selectedSpecifications: (json['selected_specifications'] is List)
          ? List<dynamic>.from(json['selected_specifications'])
          : const [],
      reviews: (json['reviews'] is List)
          ? List<dynamic>.from(json['reviews'])
          : const [],
      comments: (json['comments'] is List)
          ? List<dynamic>.from(json['comments'])
          : const [],
    );
  }
}
