
class Product {
  final String id, name, description, categoryId, imageUrl;
  final double price;
  final int calories, protein, carbs, fats, stock;
  final List<String> ingredients, tags;
  const Product({required this.id, required this.name, required this.description, required this.price, this.categoryId = '', required this.calories, required this.protein, required this.carbs, required this.fats, required this.stock, required this.imageUrl, this.ingredients = const [], this.tags = const []});

  /// Builds a product from a Firestore `products` document (or a saved cart line).
  factory Product.fromMap(String id, Map<String, dynamic> m) {
    int i(Object? v) => v is num ? v.toInt() : 0;
    List<String> l(Object? v) => v is List ? [for (final e in v) e.toString()] : const [];
    return Product(
      id: id,
      name: (m['name'] ?? m['productName'] ?? '').toString(),
      description: (m['description'] ?? '').toString(),
      price: m['price'] is num ? (m['price'] as num).toDouble() : 0,
      categoryId: (m['categoryId'] ?? '').toString(),
      calories: i(m['calories']),
      protein: i(m['protein']),
      carbs: i(m['carbs']),
      fats: i(m['fats']),
      stock: i(m['stock']),
      imageUrl: (m['imageUrl'] ?? '').toString(),
      ingredients: l(m['ingredients']),
      tags: l(m['tags']),
    );
  }

  // Two Product objects with the same id are the SAME product. Without this the
  // cart treated every "Add to cart" from the details page as a new item.
  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;
}


const List<Product> products = [
  Product(id: "meal_001", name: "Grilled Chicken Bowl", description: "Grilled chicken with quinoa, vegetables and avocado", price: 180, categoryId: "healthy_meals", calories: 520, protein: 42, carbs: 45, fats: 18, stock: 20, imageUrl: "https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=800&q=80"),
  Product(id: "meal_002", name: "Salmon Avocado Plate", description: "Grilled salmon served with avocado and roasted vegetables", price: 240, categoryId: "healthy_meals", calories: 580, protein: 40, carbs: 38, fats: 25, stock: 15, imageUrl: "https://images.unsplash.com/photo-1467003909585-2f8a72700288?auto=format&fit=crop&w=800&q=80"),
  Product(id: "meal_003", name: "Mediterranean Chicken Wrap", description: "Whole wheat wrap with grilled chicken and fresh vegetables", price: 150, categoryId: "healthy_meals", calories: 430, protein: 35, carbs: 42, fats: 12, stock: 25, imageUrl: "https://images.unsplash.com/photo-1626700051175-6818013e1d4f?auto=format&fit=crop&w=800&q=80"),
  Product(id: "snack_001", name: "Chocolate Protein Bar", description: "Soft chocolate protein bar with nuts and dates", price: 75, categoryId: "healthy_snacks", calories: 210, protein: 15, carbs: 24, fats: 8, stock: 30, imageUrl: "https://images.unsplash.com/photo-1606312619070-d48b4c652a52?auto=format&fit=crop&w=800&q=80"),
  Product(id: "snack_002", name: "Mixed Nuts & Seeds", description: "A nutritious mix of almonds, walnuts, pumpkin seeds and cashews", price: 95, categoryId: "healthy_snacks", calories: 250, protein: 8, carbs: 10, fats: 21, stock: 25, imageUrl: "https://images.unsplash.com/photo-1599599810769-bcde5a160d32?auto=format&fit=crop&w=800&q=80"),
  Product(id: "snack_003", name: "Healthy Oat Cookies", description: "Soft-baked oat cookies with banana and dark chocolate", price: 85, categoryId: "healthy_snacks", calories: 190, protein: 5, carbs: 28, fats: 7, stock: 20, imageUrl: "https://images.unsplash.com/photo-1499636136210-6f4ee915583e?auto=format&fit=crop&w=800&q=80"),
  Product(id: "drink_001", name: "Berry Protein Smoothie", description: "Creamy berry smoothie with banana and protein", price: 130, categoryId: "smoothies_juices", calories: 280, protein: 25, carbs: 32, fats: 6, stock: 20, imageUrl: "https://images.unsplash.com/photo-1553530666-ba11a7da3888?auto=format&fit=crop&w=800&q=80"),
  Product(id: "drink_002", name: "Tropical Mango Smoothie", description: "Fresh mango and pineapple smoothie", price: 110, categoryId: "smoothies_juices", calories: 230, protein: 4, carbs: 48, fats: 4, stock: 20, imageUrl: "https://images.unsplash.com/photo-1505252585461-04db1eb84625?auto=format&fit=crop&w=800&q=80"),
  Product(id: "drink_003", name: "Green Fresh Juice", description: "Refreshing juice made with cucumber, apple and lemon", price: 100, categoryId: "smoothies_juices", calories: 120, protein: 1, carbs: 28, fats: 0, stock: 25, imageUrl: "https://images.unsplash.com/photo-1610970881699-44a5587cabec?auto=format&fit=crop&w=800&q=80"),
  Product(id: "meal_004", name: "Chicken Quinoa Salad", description: "Grilled chicken with quinoa, greens, tomatoes and cucumber", price: 165, categoryId: "healthy_meals", calories: 460, protein: 38, carbs: 40, fats: 16, stock: 20, imageUrl: "https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=800&q=80"),
  Product(id: "meal_005", name: "Turkey Avocado Sandwich", description: "Whole grain sandwich with turkey, avocado and fresh vegetables", price: 145, categoryId: "healthy_meals", calories: 410, protein: 32, carbs: 38, fats: 15, stock: 20, imageUrl: "https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&w=800&q=80"),
  Product(id: "meal_006", name: "Chicken Sweet Potato Bowl", description: "Roasted chicken with sweet potato, broccoli and avocado", price: 175, categoryId: "healthy_meals", calories: 540, protein: 43, carbs: 52, fats: 17, stock: 18, imageUrl: "https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=800&q=80"),
  Product(id: "meal_007", name: "Mediterranean Beef Bowl", description: "Lean beef with brown rice, vegetables and Mediterranean herbs", price: 195, categoryId: "healthy_meals", calories: 560, protein: 40, carbs: 48, fats: 20, stock: 15, imageUrl: "https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=800&q=80"),
  Product(id: "meal_008", name: "Veggie Buddha Bowl", description: "Colorful bowl with chickpeas, quinoa, avocado and fresh vegetables", price: 155, categoryId: "healthy_meals", calories: 440, protein: 18, carbs: 58, fats: 16, stock: 20, imageUrl: "https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=800&q=80"),
  Product(id: "snack_004", name: "Peanut Butter Energy Balls", description: "No-bake energy bites made with oats, dates and peanut butter", price: 80, categoryId: "healthy_snacks", calories: 180, protein: 7, carbs: 22, fats: 8, stock: 25, imageUrl: "https://images.unsplash.com/photo-1606313564200-e75d5e30476c?auto=format&fit=crop&w=800&q=80"),
  Product(id: "snack_005", name: "Greek Yogurt & Berries", description: "Creamy Greek yogurt topped with fresh berries and seeds", price: 90, categoryId: "healthy_snacks", calories: 170, protein: 14, carbs: 20, fats: 5, stock: 18, imageUrl: "https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&w=800&q=80"),
  Product(id: "snack_006", name: "Apple Cinnamon Bites", description: "Fresh apple slices with cinnamon and almond butter", price: 70, categoryId: "healthy_snacks", calories: 150, protein: 4, carbs: 24, fats: 6, stock: 25, imageUrl: "https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?auto=format&fit=crop&w=800&q=80"),
  Product(id: "snack_007", name: "Dark Chocolate Almonds", description: "Crunchy almonds covered with rich dark chocolate", price: 85, categoryId: "healthy_snacks", calories: 220, protein: 7, carbs: 16, fats: 15, stock: 30, imageUrl: "https://images.unsplash.com/photo-1575377427642-087cf684f29d?auto=format&fit=crop&w=800&q=80"),
  Product(id: "snack_008", name: "Banana Oat Muffin", description: "Soft homemade muffin made with banana and whole oats", price: 75, categoryId: "healthy_snacks", calories: 200, protein: 6, carbs: 30, fats: 7, stock: 20, imageUrl: "https://images.unsplash.com/photo-1607958996333-41aef7caefaa?auto=format&fit=crop&w=800&q=80"),
  Product(id: "drink_004", name: "Strawberry Banana Smoothie", description: "Classic creamy smoothie made with fresh strawberries and banana", price: 115, categoryId: "smoothies_juices", calories: 240, protein: 7, carbs: 42, fats: 5, stock: 20, imageUrl: "https://images.unsplash.com/photo-1553530666-ba11a7da3888?auto=format&fit=crop&w=800&q=80"),
  Product(id: "drink_005", name: "Peanut Butter Protein Shake", description: "Creamy protein shake with banana and natural peanut butter", price: 140, categoryId: "smoothies_juices", calories: 350, protein: 30, carbs: 35, fats: 12, stock: 18, imageUrl: "https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=800&q=80"),
  Product(id: "drink_006", name: "Pineapple Mint Juice", description: "Refreshing pineapple juice blended with fresh mint", price: 105, categoryId: "smoothies_juices", calories: 140, protein: 1, carbs: 34, fats: 0, stock: 25, imageUrl: "https://images.unsplash.com/photo-1546173159-315724a31696?auto=format&fit=crop&w=800&q=80"),
  Product(id: "drink_007", name: "Watermelon Cooler", description: "Fresh watermelon drink with lime and mint", price: 95, categoryId: "smoothies_juices", calories: 100, protein: 1, carbs: 24, fats: 0, stock: 25, imageUrl: "https://images.unsplash.com/photo-1563227812-0ea4c22e6cc8?auto=format&fit=crop&w=800&q=80"),
  Product(id: "drink_008", name: "Avocado Green Smoothie", description: "Creamy green smoothie with avocado, spinach and banana", price: 135, categoryId: "smoothies_juices", calories: 290, protein: 8, carbs: 35, fats: 13, stock: 20, imageUrl: "https://images.unsplash.com/photo-1610970881699-44a5587cabec?auto=format&fit=crop&w=800&q=80"),
];
