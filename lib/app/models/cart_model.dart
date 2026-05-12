import 'package:prarunafoundation_new_app/app/models/profile_model.dart';
import 'package:prarunafoundation_new_app/app/models/user_model.dart';

dynamic _pickFirst(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    if (json.containsKey(key) && json[key] != null) {
      return json[key];
    }
  }
  return null;
}

int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  return double.tryParse(value.toString())?.toInt() ?? 0;
}

double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0.0;
}

class CartModel {
  List<Items>? items;
  Amounts? amounts;
  var totalCashbackAmount;
  UserGroup? userGroup;

  CartModel({this.items, this.amounts});

  CartModel.fromJson(Map<String, dynamic> json) {
    if (json['items'] != null) {
      items = <Items>[];
      json['items'].forEach((v) {
        items!.add(Items.fromJson(v));
      });
    }
    totalCashbackAmount = json['totalCashbackAmount'];
    amounts = json['amounts'] != null ? Amounts.fromJson(json['amounts']) : null;
    userGroup = json['user_group'] != null ? UserGroup.fromJson(json['user_group']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (items != null) {
      data['items'] = items!.map((v) => v.toJson()).toList();
    }
    if (amounts != null) {
      data['amounts'] = amounts!.toJson();
    }
    return data;
  }
}

class Items {
  int? id;
  String? type;
  String? image;
  String? title;
  String? teacherName;
  String? rate;
  String? day;
  String? timezone;
  int? price;
  int? discount;
  int? quantity;
  Time? time;
  Time? timeUser;

  Items(
      {this.id,
      this.type,
      this.image,
      this.title,
      this.teacherName,
      this.rate,
      this.price,
      this.discount,
      this.quantity});

  Items.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    type = json['type'];
    image = json['image'];
    title = json['title'];
    day = json['day'];
    timezone = json['timezone'];
    teacherName = json['teacher_name'];
    rate = json['rate']?.toString();
    price = (json['price'] is num)
        ? (json['price'] as num).toInt()
        : int.tryParse(json['price']?.toString() ?? '0') ?? 0;
    discount = json['discountPrice'] != null
        ? _toInt(json['discountPrice'])
        : 0;
    quantity = json['quantity'] is int
        ? json['quantity']
        : int.tryParse(json['quantity']?.toString() ?? '1') ?? 1;
    time = json['time'] != null ? Time.fromJson(json['time']) : null;
    timeUser = json['time_user'] != null ? Time.fromJson(json['time_user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['type'] = type;
    data['image'] = image;
    data['title'] = title;
    data['teacher_name'] = teacherName;
    data['rate'] = rate;
    data['price'] = price;
    data['discount'] = discount;
    data['quantity'] = quantity;
    data['time_user'] = timeUser;
    return data;
  }
}

class Amounts {
  var subTotal;
  var totalDiscount;
  String? tax;
  var taxPrice;
  var commission;
  var commissionPrice;
  var total;
  var productDeliveryFee;
  bool? taxIsDifferent;

  Amounts(
      {this.subTotal,
      this.totalDiscount,
      this.tax,
      this.taxPrice,
      this.commission,
      this.commissionPrice,
      this.total,
      this.productDeliveryFee,
      this.taxIsDifferent});

  Amounts.fromJson(Map<String, dynamic> json) {
    subTotal = (json['sub_total'] is num)
        ? (json['sub_total'] as num).toDouble()
        : double.tryParse(json['sub_total']?.toString() ?? '0') ?? 0.0;
    totalDiscount = (json['total_discount'] is num)
        ? (json['total_discount'] as num).toDouble()
        : double.tryParse(json['total_discount']?.toString() ?? '0') ?? 0.0;
    tax = json['tax']?.toString() ?? '0';
    taxPrice = (json['tax_price'] is num)
        ? (json['tax_price'] as num).toDouble()
        : double.tryParse(json['tax_price']?.toString() ?? '0') ?? 0.0;
    total = (json['total'] is num)
        ? (json['total'] as num).toDouble()
        : double.tryParse(json['total']?.toString() ?? '0') ?? 0.0;
    productDeliveryFee = (json['product_delivery_fee'] is num)
        ? (json['product_delivery_fee'] as num).toDouble()
        : 0.0;
    commission = json['commission'] ?? 0;
    commissionPrice = json['commission_price'] ?? 0;
    taxIsDifferent = json['tax_is_different'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['sub_total'] = subTotal;
    data['total_discount'] = totalDiscount;
    data['tax'] = tax;
    data['tax_price'] = taxPrice;
    data['commission'] = commission;
    data['commission_price'] = commissionPrice;
    data['total'] = total;
    data['product_delivery_fee'] = productDeliveryFee;
    data['tax_is_different'] = taxIsDifferent;
    return data;
  }
}