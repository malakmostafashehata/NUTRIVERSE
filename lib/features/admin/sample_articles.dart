/// Ready-made articles the admin can import with one tap
/// (Admin Dashboard > Articles > "Import sample articles").
///
/// Formatting inside [body]:
///   "## "  at the start of a line = heading
///   "- "   at the start of a line = bullet point
///   blank line                    = new paragraph
///
/// General nutrition information only, not medical advice.
const List<Map<String, String>> kSampleArticles = [
  {
    'id': 'sample-protein-101',
    'title': 'Protein 101: How Much Do You Really Need?',
    'summary': 'A simple guide to daily protein for everyday life and training.',
    'category': 'Nutrition',
    'cover':
        'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=800&q=80',
    'body': '''Protein builds and repairs muscle, supports your immune system and keeps you full for longer. But the amount you need depends on your lifestyle.

## The basic numbers

For most healthy adults, the general guideline is about 0.8 grams of protein per kilogram of body weight each day. People who train regularly or are building muscle often aim higher, commonly between 1.2 and 2.0 grams per kilogram.

## Spread it through the day

Rather than eating most of your protein at dinner, try to include a good source at every meal. This makes it easier to reach your target and keeps hunger under control.

## Good sources

- Chicken, turkey, fish and lean beef
- Eggs and Greek yogurt
- Lentils, chickpeas and beans
- Nuts, seeds and tofu

## A quick example

A 70 kg person aiming for 1.5 g per kilogram would target about 105 grams a day. That could look like 25 g at breakfast, 35 g at lunch, 30 g at dinner and 15 g from a snack.

If you have a kidney condition or any medical concern, check with your doctor before raising your protein intake.''',
  },
  {
    'id': 'sample-nutrition-labels',
    'title': 'How to Read a Nutrition Label Like a Pro',
    'summary': 'Five quick checks that turn a confusing label into clear information.',
    'category': 'Nutrition',
    'cover':
        'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=800&q=80',
    'body': '''Food labels can feel overwhelming, but you only need a few checks to understand what you are eating.

## 1. Start with the serving size

Every number on the label refers to one serving. If the pack contains three servings and you eat it all, multiply the numbers by three.

## 2. Look at calories in context

Calories are not good or bad on their own. Compare them with how filling the food is and how much protein and fiber it gives you.

## 3. Check the sugar line

Look at "added sugars" rather than total sugars, because fruit and milk contain natural sugars. A product with a lot of added sugar in a small serving is usually a treat, not a daily staple.

## 4. Scan the ingredient list

Ingredients are listed from the largest amount to the smallest. If sugar or refined flour appears first, that is the main ingredient.

## 5. Watch the sodium

High sodium is common in packaged and processed foods. Compare similar products and choose the lower one when you can.

Labels are a tool, not a test. The goal is simply to make an informed choice.''',
  },
  {
    'id': 'sample-hydration',
    'title': 'Hydration Made Simple',
    'summary': 'Why water matters and easy ways to drink enough each day.',
    'category': 'Wellness',
    'cover':
        'https://images.unsplash.com/photo-1563227812-0ea4c22e6cc8?auto=format&fit=crop&w=800&q=80',
    'body': '''Water supports digestion, body temperature, joints and concentration. Even mild dehydration can leave you tired and less focused.

## How much is enough?

Needs vary with weather, activity and body size. A common starting point is around 2 liters a day for adults, including water from food and other drinks. In hot weather or after exercise you will need more.

## Easy signs to watch

- Pale yellow urine usually means you are well hydrated
- Dark yellow urine, headaches or a dry mouth suggest you need more fluids
- Thirst itself is a signal, so do not ignore it

## Habits that help

Keep a bottle where you can see it. Drink a glass when you wake up and one with each meal. Add lemon, mint or cucumber slices if plain water feels boring.

## Foods count too

Watermelon, cucumber, oranges, soups and smoothies all add to your daily fluids. Fresh juices and smoothies are tasty, but water should still be your main drink.

If you have a heart or kidney condition, ask your doctor how much fluid is right for you.''',
  },
  {
    'id': 'sample-smart-snacking',
    'title': 'Smart Snacking: Choose Snacks That Work for You',
    'summary': 'How to snack in a way that keeps your energy steady.',
    'category': 'Nutrition',
    'cover':
        'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?auto=format&fit=crop&w=800&q=80',
    'body': '''Snacks are not the enemy. The right snack bridges the gap between meals and stops you from getting overly hungry.

## The winning formula

Combine protein or healthy fat with fiber. This pair digests slowly and keeps your energy steady, unlike a snack made only of sugar.

## Easy combinations

- Greek yogurt with berries
- An apple with almond or peanut butter
- A small handful of mixed nuts and seeds
- Hummus with carrot and cucumber sticks
- A boiled egg with a piece of fruit

## Mind the portion

Nuts are nutritious but also energy dense, so a small handful is plenty. Put a portion in a bowl instead of eating from the bag.

## Ask yourself why

Before reaching for a snack, ask if you are truly hungry or just bored, stressed or tired. If it is real hunger, enjoy your snack without guilt.

Planning two healthy snacks for the day makes it much easier to avoid last-minute choices.''',
  },
  {
    'id': 'sample-meal-prep',
    'title': 'Meal Prep for Beginners',
    'summary': 'A relaxed two-hour routine that makes healthy eating easier all week.',
    'category': 'Nutrition',
    'cover':
        'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=800&q=80',
    'body': '''Meal prep does not mean eating the same boring box five days in a row. It simply means preparing building blocks in advance so that healthy meals are quick to assemble.

## Step 1: Pick one protein, one carb and two vegetables

For example grilled chicken, brown rice, roasted broccoli and a fresh salad mix. Cook large batches of each.

## Step 2: Prepare sauces separately

A yogurt dressing, a lemon and olive oil mix or a simple tomato sauce changes the flavor of the same ingredients throughout the week.

## Step 3: Store smartly

- Use airtight containers
- Keep wet and dry ingredients apart
- Cool food before putting it in the fridge
- Eat prepared food within three to four days

## Step 4: Keep it flexible

Prep for the three or four busiest days and leave the rest for fresh cooking or ordering. This keeps things realistic and prevents food waste.

Start small with just lunches, then grow your routine once it feels comfortable.''',
  },
  {
    'id': 'sample-workout-fuel',
    'title': 'What to Eat Before and After a Workout',
    'summary': 'Simple fueling tips to feel strong during training and recover well.',
    'category': 'Fitness',
    'cover':
        'https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=800&q=80',
    'body': '''What you eat around training can improve your energy and help your muscles recover.

## Before you train

Aim for a meal with carbohydrates and a moderate amount of protein about two to three hours before exercise. If you have less time, choose a lighter snack that is easy to digest 30 to 60 minutes before.

- A banana with a spoon of peanut butter
- Oats with milk and fruit
- Toast with honey and yogurt

## After you train

Within a couple of hours, eat a meal with protein to repair muscle and carbohydrates to refill your energy stores.

- Grilled chicken with rice and vegetables
- A protein smoothie with banana
- Greek yogurt with fruit and oats

## Do not forget fluids

Drink water before, during and after your session. For long or very sweaty workouts, you may also need electrolytes.

Everyone responds differently, so try a few options and keep what makes you feel best.''',
  },
  {
    'id': 'sample-fiber',
    'title': 'Fiber: The Overlooked Nutrient',
    'summary': 'Why fiber matters for digestion, fullness and heart health.',
    'category': 'Nutrition',
    'cover':
        'https://images.unsplash.com/photo-1499636136210-6f4ee915583e?auto=format&fit=crop&w=800&q=80',
    'body': '''Fiber is a type of carbohydrate your body cannot fully digest, and that is exactly why it is so useful.

## What it does

Fiber supports healthy digestion, helps you feel full for longer and can help keep blood sugar and cholesterol in a healthy range.

## How much do you need?

Most adults are advised to eat roughly 25 to 30 grams a day, but many people eat far less.

## Where to find it

- Oats, whole wheat bread and brown rice
- Beans, lentils and chickpeas
- Fruit with the skin on, such as apples and pears
- Vegetables, nuts and seeds

## Increase it slowly

Adding a lot of fiber suddenly can cause bloating. Increase gradually over a couple of weeks and drink plenty of water so that the fiber can do its job.

A simple start: swap white bread for whole grain and add one extra portion of vegetables to lunch or dinner.''',
  },
  {
    'id': 'sample-healthy-fats',
    'title': 'Healthy Fats Explained',
    'summary': 'Not all fats are equal. Learn which ones to enjoy and which to limit.',
    'category': 'Nutrition',
    'cover':
        'https://images.unsplash.com/photo-1467003909585-2f8a72700288?auto=format&fit=crop&w=800&q=80',
    'body': '''Fat is an essential nutrient. It helps absorb vitamins A, D, E and K and supports hormones and brain health. The key is choosing the right types.

## Fats to enjoy

Unsaturated fats are linked with better heart health.

- Olive oil
- Avocado
- Nuts and seeds
- Oily fish such as salmon and sardines

## Fats to limit

Saturated fat, found in fatty meats, butter and many fried or baked goods, is best kept moderate. Trans fats, which can appear in some heavily processed foods, are best avoided.

## Keep an eye on portions

All fats are energy dense, with about 9 calories per gram, so portions matter. A thumb-sized amount of oil or a small handful of nuts is a good guide.

## Easy swaps

Cook with olive oil instead of butter, add avocado instead of mayonnaise and eat fish twice a week when possible.

Healthy eating is about the overall pattern, not a single food.''',
  },
  {
    'id': 'sample-recipe-berry-smoothie',
    'title': 'Recipe: 5-Minute Berry Protein Smoothie',
    'summary': 'A creamy smoothie for breakfast or after training, ready in minutes.',
    'category': 'Recipes',
    'cover':
        'https://images.unsplash.com/photo-1553530666-ba11a7da3888?auto=format&fit=crop&w=800&q=80',
    'body': '''A quick smoothie with protein, fiber and plenty of flavor. It makes one large glass.

## Ingredients

- 1 cup frozen mixed berries
- 1 ripe banana
- 1 cup milk or plant milk
- 1/2 cup Greek yogurt
- 1 tablespoon oats
- 1 teaspoon honey, optional

## Method

Add everything to a blender, starting with the liquid. Blend for about 45 seconds until smooth. Taste and add honey only if you need it.

## Tips

Use a frozen banana for a thicker, ice-cream style texture. Add a scoop of protein powder if you want an extra boost after exercise, and a handful of spinach if you would like more greens, since you will hardly taste it.

Roughly 300 calories and about 20 grams of protein, depending on the ingredients you choose.''',
  },
  {
    'id': 'sample-recipe-yogurt-bowl',
    'title': 'Recipe: Greek Yogurt Berry Bowl',
    'summary': 'A no-cook breakfast or snack that takes three minutes.',
    'category': 'Recipes',
    'cover':
        'https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&w=800&q=80',
    'body': '''A simple bowl that works as breakfast, a snack or a light dessert. Serves one.

## Ingredients

- 3/4 cup Greek yogurt
- 1/2 cup fresh berries
- 1 tablespoon chia or pumpkin seeds
- 2 tablespoons oats or granola
- A drizzle of honey

## Method

Spoon the yogurt into a bowl. Top with berries, seeds and oats. Finish with a little honey and serve right away so that the oats stay crunchy.

## Variations

Swap the berries for sliced banana or mango, add a spoon of peanut butter, or sprinkle cinnamon on top.

Greek yogurt is a great source of protein, which makes this bowl more filling than regular yogurt.''',
  },
  {
    'id': 'sample-recipe-energy-balls',
    'title': 'Recipe: No-Bake Peanut Butter Energy Balls',
    'summary': 'Make-ahead bites for busy days and pre-workout energy.',
    'category': 'Recipes',
    'cover':
        'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?auto=format&fit=crop&w=800&q=80',
    'body': '''These bites keep well in the fridge and are perfect for grabbing on the go. Makes about 12 balls.

## Ingredients

- 1 cup rolled oats
- 1/2 cup natural peanut butter
- 1/3 cup chopped dates
- 2 tablespoons honey
- 1 tablespoon chia seeds
- A pinch of salt

## Method

Mix everything in a bowl until it sticks together. If it is too dry, add a teaspoon of water. If it is too sticky, add a few more oats. Roll into small balls and chill for at least 30 minutes.

## Storage

Keep in an airtight container in the fridge for up to a week, or freeze for up to a month.

Each ball is around 100 to 120 calories. Enjoy one or two as a snack rather than a full meal.''',
  },
  {
    'id': 'sample-mindful-eating',
    'title': 'Mindful Eating: Slow Down and Enjoy Your Food',
    'summary': 'Small changes at the table that improve digestion and satisfaction.',
    'category': 'Mindset',
    'cover':
        'https://images.unsplash.com/photo-1607958996333-41aef7caefaa?auto=format&fit=crop&w=800&q=80',
    'body': '''Mindful eating means paying full attention to your meal instead of eating on autopilot in front of a screen.

## Why it helps

It takes time for your brain to register that you are full. Eating slowly helps you notice fullness earlier and enjoy your food more.

## Try these habits

- Put your phone away for at least one meal a day
- Chew slowly and put your fork down between bites
- Notice the taste, texture and smell of your food
- Pause halfway through and check how hungry you still are

## Listen to your body

Use a simple scale from 1 (very hungry) to 10 (very full). Try to start eating around 3 or 4 and stop around 6 or 7, when you are comfortably satisfied.

## Be kind to yourself

Mindful eating is not about rules or guilt. It is about building a calmer, healthier relationship with food, one meal at a time.''',
  },
  {
    'id': 'sample-healthy-habits',
    'title': 'Building Healthy Habits That Actually Stick',
    'summary': 'Why starting small beats big resolutions every time.',
    'category': 'Mindset',
    'cover':
        'https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?auto=format&fit=crop&w=800&q=80',
    'body': '''Most people do not fail at healthy habits because of a lack of willpower. They fail because they start too big.

## Start tiny

Instead of "I will exercise for an hour every day", try "I will walk for ten minutes after lunch". A habit that feels easy is one you will repeat.

## Attach it to something you already do

Link the new habit to an existing routine, such as drinking a glass of water right after brushing your teeth or adding a vegetable to the meal you already cook.

## Make the healthy choice easy

- Keep fruit visible on the counter
- Prepare snacks in advance
- Fill your water bottle the night before

## Track your progress

A simple tick on a calendar gives a small sense of achievement and keeps you motivated.

## Expect slips

Missing a day is normal. What matters is returning to your routine the next day instead of giving up completely. Small steps, repeated for months, create big changes.''',
  },
];
