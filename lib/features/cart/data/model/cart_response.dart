// cart_response.dart

class CartResponse {
  final CartData? data;
  final String message;
  final List<dynamic> error;
  final int status;

  CartResponse({
    this.data,
    required this.message,
    required this.error,
    required this.status,
  });

  factory CartResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return CartResponse(
      data: rawData is Map<String, dynamic> ? CartData.fromJson(rawData) : null,
      message: json['message']?.toString() ?? '',
      error: json['error'] is List ? json['error'] as List<dynamic> : [],
      status: (json['status'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'data': data?.toJson(),
        'message': message,
        'error': error,
        'status': status,
      };
}

class CartData {
  final int id;
  final CartUser user;
  final double total;
  final List<CartItem> cartItems;

  CartData({
    required this.id,
    required this.user,
    required this.total,
    required this.cartItems,
  });

  factory CartData.empty() => CartData(
        id: 0,
        user: CartUser(userId: 0, userName: ''),
        total: 0.0,
        cartItems: [],
      );

  int get totalItemsCount =>
      cartItems.fold<int>(0, (sum, item) => sum + item.quantity);

  factory CartData.fromJson(Map<String, dynamic> json) {
    final rawUser = json['user'];
    return CartData(
      id: (json['id'] as num?)?.toInt() ?? 0,
      user: rawUser is Map<String, dynamic>
          ? CartUser.fromJson(rawUser)
          : CartUser(userId: 0, userName: ''),
      total: double.tryParse(json['total']?.toString() ?? '0') ?? 0.0,
      cartItems: (json['cart_items'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(CartItem.fromJson)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user': user.toJson(),
        'total': total.toStringAsFixed(2),
        'cart_items': cartItems.map((e) => e.toJson()).toList(),
      };
}

class CartUser {
  final int userId;
  final String userName;

  CartUser({required this.userId, required this.userName});

  factory CartUser.fromJson(Map<String, dynamic> json) {
    return CartUser(
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      userName: json['user_name']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'user_name': userName,
      };
}

class CartItem {
  final int itemId;
  final int productId;
  final String productName;
  final String productImage;
  final double productPrice;
  final int productDiscount;
  final double productPriceAfterDiscount;
  final int productStock;
  final int quantity;
  final double total;

  CartItem({
    required this.itemId,
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.productPrice,
    required this.productDiscount,
    required this.productPriceAfterDiscount,
    required this.productStock,
    required this.quantity,
    required this.total,
  });

  bool get hasDiscount =>
      productDiscount > 0 && productPriceAfterDiscount < productPrice;

  double get unitPrice =>
      hasDiscount ? productPriceAfterDiscount : productPrice;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      itemId: (json['item_id'] as num?)?.toInt() ?? 0,
      productId: (json['item_product_id'] as num?)?.toInt() ?? 0,
      productName: json['item_product_name']?.toString() ?? '',
      productImage: json['item_product_image']?.toString() ?? '',
      productPrice:
          double.tryParse(json['item_product_price']?.toString() ?? '0') ?? 0.0,
      productDiscount: (json['item_product_discount'] as num?)?.toInt() ?? 0,
      productPriceAfterDiscount: double.tryParse(
            json['item_product_price_after_discount']?.toString() ?? '0',
          ) ??
          0.0,
      productStock: (json['item_product_stock'] as num?)?.toInt() ?? 0,
      quantity: (json['item_quantity'] as num?)?.toInt() ?? 1,
      total: double.tryParse(json['item_total']?.toString() ?? '0') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'item_id': itemId,
        'item_product_id': productId,
        'item_product_name': productName,
        'item_product_image': productImage,
        'item_product_price': productPrice.toStringAsFixed(2),
        'item_product_discount': productDiscount,
        'item_product_price_after_discount': productPriceAfterDiscount,
        'item_product_stock': productStock,
        'item_quantity': quantity,
        'item_total': total,
      };
}
