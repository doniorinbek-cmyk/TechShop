class Product {
  final int id;
  final String title, description, category, thumbnail;
  final double price, rating;

  const Product({
    required this.id, required this.title, required this.description,
    required this.category, required this.thumbnail, required this.price,
    required this.rating,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: (json['id'] as num).toInt(),
    title: json['title'] as String,
    description: json['description'] as String? ?? '',
    category: json['category'] as String? ?? '',
    thumbnail: json['thumbnail'] as String? ?? '',
    price: (json['price'] as num).toDouble(),
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'title': title, 'description': description, 'category': category,
    'thumbnail': thumbnail, 'price': price, 'rating': rating,
  };
}
class ProductResponse {
  final List<Product> products;
  const ProductResponse(this.products);
  factory ProductResponse.fromJson(Map<String, dynamic> json) =>
      ProductResponse((json['products'] as List<dynamic>)
          .map((item) => Product.fromJson(item as Map<String, dynamic>)).toList());
}
class CartItem {
  final Product product;
  final int quantity;
  const CartItem(this.product, this.quantity);
  double get total => product.price * quantity;
  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    Product.fromJson(json['product'] as Map<String, dynamic>),
    (json['quantity'] as num).toInt(),
  );
  Map<String, dynamic> toJson() => {'product': product.toJson(), 'quantity': quantity};
}
