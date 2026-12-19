/// Built-in food list used by the "Add Food" sheet: the user only picks (or
/// types) the food name and the calories / macros are filled in for them.
/// Values are typical amounts for ONE serving (the serving is written in
/// [serving]).
class FoodInfo {
  const FoodInfo(
    this.name,
    this.ar,
    this.emoji,
    this.serving,
    this.kcal,
    this.protein,
    this.carbs,
    this.fats,
  );

  final String name;
  final String ar;
  final String emoji;
  final String serving;
  final int kcal;
  final int protein;
  final int carbs;
  final int fats;
}

const List<FoodInfo> foodDb = [
  // Breakfast
  FoodInfo('Boiled egg', 'بيضة مسلوقة', '🥚', '1 large egg', 78, 6, 1, 5),
  FoodInfo('Fried egg', 'بيضة مقلية', '🍳', '1 large egg', 90, 6, 1, 7),
  FoodInfo('Omelette', 'أومليت', '🍳', '2 eggs', 190, 13, 2, 15),
  FoodInfo('Ful medames', 'فول مدمس', '🫘', '1 plate (200 g)', 220, 14, 32, 4),
  FoodInfo('Falafel (Ta\'ameya)', 'طعمية', '🧆', '4 pieces', 270, 11, 28, 13),
  FoodInfo('Baladi bread', 'عيش بلدي', '🫓', '1 loaf', 180, 6, 36, 1),
  FoodInfo('White cheese (Gebna)', 'جبنة بيضاء', '🧀', '50 g', 130, 8, 2, 10),
  FoodInfo('Oatmeal', 'شوفان', '🥣', '1 bowl (40 g oats)', 150, 5, 27, 3),
  FoodInfo('Greek yogurt', 'زبادي يوناني', '🥛', '1 cup (170 g)', 130, 17, 6, 4),
  FoodInfo('Yogurt', 'زبادي', '🥛', '1 cup (150 g)', 95, 5, 8, 5),
  FoodInfo('Milk', 'لبن', '🥛', '1 glass (250 ml)', 125, 8, 12, 5),
  FoodInfo('Toast with butter', 'توست بالزبدة', '🍞', '2 slices', 220, 5, 26, 11),
  FoodInfo('Cornflakes with milk', 'كورن فليكس بالحليب', '🥣', '1 bowl', 230, 8, 42, 3),
  // Main meals
  FoodInfo('Koshari', 'كشري', '🍝', '1 plate (350 g)', 520, 15, 92, 10),
  FoodInfo('Grilled chicken breast', 'صدر دجاج مشوي', '🍗', '150 g', 250, 46, 0, 6),
  FoodInfo('Fried chicken', 'دجاج مقلي', '🍗', '1 piece (150 g)', 360, 28, 12, 22),
  FoodInfo('Chicken shawarma', 'شاورما فراخ', '🌯', '1 sandwich', 450, 30, 40, 18),
  FoodInfo('Kofta', 'كفتة', '🍢', '150 g', 330, 26, 4, 23),
  FoodInfo('Grilled beef', 'لحم مشوي', '🥩', '150 g', 340, 38, 0, 20),
  FoodInfo('Grilled fish', 'سمك مشوي', '🐟', '150 g', 210, 34, 0, 8),
  FoodInfo('Tuna (canned)', 'تونة', '🐟', '1 can (140 g)', 160, 36, 0, 1),
  FoodInfo('Molokhia', 'ملوخية', '🥬', '1 bowl (250 g)', 130, 8, 12, 6),
  FoodInfo('Mahshi', 'محشي', '🥬', '5 pieces', 300, 6, 45, 10),
  FoodInfo('Macarona bechamel', 'مكرونة بشاميل', '🍝', '1 plate (300 g)', 560, 24, 55, 26),
  FoodInfo('Pasta', 'مكرونة', '🍝', '1 plate (200 g cooked)', 310, 11, 62, 2),
  FoodInfo('White rice', 'أرز أبيض', '🍚', '1 cup cooked', 205, 4, 45, 0),
  FoodInfo('Brown rice', 'أرز بني', '🍚', '1 cup cooked', 215, 5, 45, 2),
  FoodInfo('Lentil soup', 'شوربة عدس', '🍲', '1 bowl', 230, 14, 38, 3),
  FoodInfo('Grilled vegetables', 'خضار مشوي', '🥦', '1 plate', 120, 4, 18, 5),
  FoodInfo('Green salad', 'سلطة خضراء', '🥗', '1 bowl', 60, 2, 8, 3),
  FoodInfo('Caesar salad', 'سلطة سيزر', '🥗', '1 bowl', 280, 12, 14, 20),
  FoodInfo('Hummus', 'حمص', '🧆', '3 tbsp (50 g)', 100, 5, 9, 6),
  FoodInfo('Pizza', 'بيتزا', '🍕', '2 slices', 570, 24, 70, 20),
  FoodInfo('Beef burger', 'برجر لحم', '🍔', '1 burger', 540, 28, 40, 30),
  FoodInfo('French fries', 'بطاطس مقلية', '🍟', '1 medium portion', 365, 4, 48, 17),
  FoodInfo('Boiled potato', 'بطاطس مسلوقة', '🥔', '1 medium', 160, 4, 37, 0),
  FoodInfo('Sweet potato', 'بطاطا', '🍠', '1 medium', 110, 2, 26, 0),
  // Fruit
  FoodInfo('Apple', 'تفاح', '🍎', '1 medium', 95, 0, 25, 0),
  FoodInfo('Banana', 'موز', '🍌', '1 medium', 105, 1, 27, 0),
  FoodInfo('Orange', 'برتقال', '🍊', '1 medium', 62, 1, 15, 0),
  FoodInfo('Mango', 'مانجو', '🥭', '1 cup', 100, 1, 25, 1),
  FoodInfo('Strawberries', 'فراولة', '🍓', '1 cup', 50, 1, 12, 0),
  FoodInfo('Grapes', 'عنب', '🍇', '1 cup', 105, 1, 27, 0),
  FoodInfo('Watermelon', 'بطيخ', '🍉', '1 slice', 85, 2, 21, 0),
  FoodInfo('Dates', 'تمر', '🌴', '3 dates', 200, 2, 54, 0),
  FoodInfo('Avocado', 'أفوكادو', '🥑', '1/2 fruit', 160, 2, 9, 15),
  // Snacks and drinks
  FoodInfo('Almonds', 'لوز', '🌰', '28 g', 165, 6, 6, 14),
  FoodInfo('Peanut butter', 'زبدة فول سوداني', '🥜', '2 tbsp', 190, 8, 7, 16),
  FoodInfo('Protein bar', 'بروتين بار', '🍫', '1 bar', 210, 20, 22, 7),
  FoodInfo('Dark chocolate', 'شوكولاتة داكنة', '🍫', '30 g', 170, 2, 13, 12),
  FoodInfo('Chips', 'شيبسي', '🥔', '1 small bag (30 g)', 160, 2, 15, 10),
  FoodInfo('Basbousa', 'بسبوسة', '🍰', '1 piece', 280, 3, 42, 11),
  FoodInfo('Ice cream', 'آيس كريم', '🍨', '1 scoop', 140, 2, 17, 7),
  FoodInfo('Orange juice', 'عصير برتقال', '🧃', '1 glass (250 ml)', 110, 2, 26, 0),
  FoodInfo('Cola', 'كولا', '🥤', '1 can (330 ml)', 140, 0, 35, 0),
  FoodInfo('Tea with sugar', 'شاي بسكر', '🍵', '1 cup', 30, 0, 8, 0),
  FoodInfo('Coffee with milk', 'قهوة بالحليب', '☕', '1 cup', 70, 3, 6, 3),
];

/// Foods whose English or Arabic name contains [query] (names that START with
/// the query come first). An empty query gives the first few foods.
List<FoodInfo> searchFoods(String query, {int limit = 8}) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return foodDb.take(limit).toList();
  final starts = <FoodInfo>[];
  final contains = <FoodInfo>[];
  for (final f in foodDb) {
    final en = f.name.toLowerCase();
    if (en.startsWith(q) || f.ar.startsWith(q)) {
      starts.add(f);
    } else if (en.contains(q) || f.ar.contains(q)) {
      contains.add(f);
    }
  }
  return [...starts, ...contains].take(limit).toList();
}
