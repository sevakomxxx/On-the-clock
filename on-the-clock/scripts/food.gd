class_name Food
## Meal sizes, prices and times. Change the numbers here to rebalance food.

enum Size { SMALL, NORMAL, BIG }

const SIZE_NAMES: Array[String] = ["Small meal", "Normal meal", "Big meal"]
## Hunger hours each size removes. The big meal makes you full.
const HUNGER_REMOVED: Array[float] = [4.0, 8.0, 100.0]

## Cooking at home: grocery portions needed and minutes it takes.
const PORTIONS_NEEDED: Array[int] = [1, 2, 3]
const COOK_MINUTES: Array[int] = [30, 60, 120]
## One grocery portion costs this much, and shopping takes this long.
const PORTION_PRICE := 8
const SHOPPING_MINUTES := 15

## Ready-made food at the burek stand: faster than cooking, but more expensive.
const STAND_FOOD_NAMES: Array[String] = ["Burek slice", "Pljeskavica", "Cevapi plate"]
const STAND_PRICES: Array[int] = [15, 30, 50]
const STAND_MINUTES: Array[int] = [10, 20, 30]
