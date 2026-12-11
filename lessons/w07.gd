extends RefCounted
## World 7 — Arrays & Dictionaries, inventory boss.


static func world() -> Dictionary:
	return {
		"id": "w07",
		"title": "Arrays & Dictionaries",
		"blurb": "Backpacks, high-score tables and loot bags: store lots of things at once.",
		"color": Color("#f06292"),
		"lessons": [
			{
				"id": "w07_l1",
				"title": "Arrays: Lists of Stuff",
				"xp": 30,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "An [b]array[/b] holds many values in order: [code]var loot = [\"sword\", \"shield\"][/code]. Grab one by its [b]index[/b]: [code]loot[0][/code] is the first, [code]loot[-1][/code] the last. [code]loot.append(\"bow\")[/code] adds to the end, [code]loot.size()[/code] counts them.",
						"example": r"""
extends Node

func _ready():
	var scores = [10, 40, 25]
	print(scores[0])
	scores.append(99)
	print(scores)
	print(scores.size())
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var loot = ["sword", "shield", "potion"]
	print(loot[0])
	print(loot[2])
	print(loot.size())
""",
						"choices": ["sword\npotion\n3", "shield\npotion\n3", "sword\nshield\n2"],
						"answer": 0,
						"why": "Indexes start at 0: [code][0][/code] is sword, [code][2][/code] is the third item, potion. 3 items in total.",
					},
					{
						"type": "code",
						"task": "Bit found a map! [code]append[/code] [code]\"map\"[/code] to [code]bag[/code], then print how many items are in the bag.",
						"starter": r"""
extends Node

var bag = ["rope", "torch"]

func _ready():
	# add "map", then print bag.size()
	pass
""",
						"solution": r"""
extends Node

var bag = ["rope", "torch"]

func _ready():
	bag.append("map")
	print(bag.size())
""",
						"hints": [
							"[code]bag.append(\"map\")[/code] adds it to the end.",
							"Then [code]print(bag.size())[/code]",
						],
						"checks": [
							{"code_has": "append\\(", "msg": "Use [code]append()[/code] to add the map."},
							{"custom": func(ctx): return "" if ctx.node.bag.size() == 3 and ctx.node.bag[-1] == "map" else "The last item in the bag should be \"map\"."},
							{"output": ["3"]},
						],
					},
					{
						"type": "fix",
						"task": "Bit wants the [b]last[/b] score (25), but this crashes with an [i]out of bounds[/i] error. Fix the index!",
						"starter": r"""
extends Node

var scores = [10, 40, 25]

func _ready():
	print(scores[3])
""",
						"solution": r"""
extends Node

var scores = [10, 40, 25]

func _ready():
	print(scores[2])
""",
						"hints": [
							"3 items have the indexes 0, 1 and 2.",
							"Use [code]scores[2][/code] — or the shortcut [code]scores[-1][/code] for the last item.",
						],
						"checks": [
							{"output": ["25"]},
						],
					},
					{
						"type": "quiz",
						"q": "[code]var party = [\"Bit\", \"Byte\", \"Pixel\", \"Nano\"][/code]. What is [code]party[1][/code]?",
						"choices": ["\"Byte\"", "\"Bit\"", "\"Pixel\""],
						"answer": 0,
						"why": "Index 0 is Bit, index 1 is Byte. Zero-based counting strikes again!",
					},
				],
			},
			{
				"id": "w07_l2",
				"title": "Array Power Moves",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "More array tricks: [code].has(x)[/code] → is it in there? [code].erase(x)[/code] → remove it. [code].sort()[/code] → put in order (smallest first). [code].pop_back()[/code] → remove and return the last one.",
						"example": r"""
extends Node

func _ready():
	var keys = [3, 1, 2]
	keys.sort()
	print(keys)
	print(keys.has(2))
	keys.erase(2)
	print(keys)
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var nums = [5, 1, 4]
	nums.append(2)
	nums.sort()
	print(nums)
	print(nums.has(4))
""",
						"choices": ["[1, 2, 4, 5]\ntrue", "[5, 1, 4, 2]\ntrue", "[1, 2, 4, 5]\nfalse"],
						"answer": 0,
						"why": "After appending 2 and sorting: [1, 2, 4, 5]. And 4 is still in there.",
					},
					{
						"type": "code",
						"task": "High score table! Add [code]70[/code] to [code]scores[/code], sort it, print the whole array, then print [code]Top: 90[/code] using the last item.",
						"starter": r"""
extends Node

var scores = [50, 90, 30]

func _ready():
	# append, sort, print
	pass
""",
						"solution": r"""
extends Node

var scores = [50, 90, 30]

func _ready():
	scores.append(70)
	scores.sort()
	print(scores)
	print("Top: ", scores[-1])
""",
						"hints": [
							"[code]scores.append(70)[/code] then [code]scores.sort()[/code]",
							"After sorting, the biggest is last: [code]print(\"Top: \", scores[-1])[/code]",
						],
						"checks": [
							{"code_has": "sort\\(", "msg": "Use [code]sort()[/code]."},
							{"output": ["[30, 50, 70, 90]", "Top: 90"]},
						],
					},
					{
						"type": "code",
						"task": "Yikes, a [b]cursed ring[/b]! If the bag [code]has[/code] it, [code]erase[/code] it. Then print [code]Items: 2[/code].",
						"starter": r"""
extends Node

var bag = ["apple", "cursed ring", "key"]

func _ready():
	# remove the cursed ring if it's there
	print("Items: ", bag.size())
""",
						"solution": r"""
extends Node

var bag = ["apple", "cursed ring", "key"]

func _ready():
	if bag.has("cursed ring"):
		bag.erase("cursed ring")
	print("Items: ", bag.size())
""",
						"hints": [
							"[code]if bag.has(\"cursed ring\"):[/code]",
							"Inside the if: [code]bag.erase(\"cursed ring\")[/code]",
						],
						"checks": [
							{"code_has": "erase\\(", "msg": "Use [code]erase()[/code] to drop the ring."},
							{"custom": func(ctx): return "The cursed ring is still in the bag!" if ctx.node.bag.has("cursed ring") else ""},
							{"output": ["Items: 2"]},
						],
					},
					{
						"type": "order",
						"task": "Pop the last arrow off the quiver, print [code]Fired arrow 3[/code] first, and [i]then[/i] print what's left.",
						"lines": ["\tvar quiver = [1, 2, 3]", "\tvar shot = quiver.pop_back()", "\tprint(\"Fired arrow \", shot)", "\tprint(quiver)"],
					},
				],
			},
			{
				"id": "w07_l3",
				"title": "Dictionaries",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "A [b]dictionary[/b] stores values by [b]name[/b] (a [i]key[/i]) instead of by number: [code]var hero = {\"name\": \"Bit\", \"hp\": 30}[/code]. Read with [code]hero[\"hp\"][/code], change or add with [code]hero[\"hp\"] = 50[/code].",
						"example": r"""
extends Node

func _ready():
	var hero = {"name": "Bit", "hp": 30}
	print(hero["name"])
	hero["level"] = 2
	print(hero)
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var hero = {"name": "Bit", "hp": 30}
	print(hero["name"])
	print(hero["hp"] + 5)
""",
						"choices": ["Bit\n35", "name\nhp", "Bit\n30"],
						"answer": 0,
						"why": "Keys look up values: \"name\" → Bit, \"hp\" → 30, plus 5 is 35.",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var stats = {"hp": 10}
	stats["mp"] = 5
	print(stats)
""",
						"choices": ["{ \"hp\": 10, \"mp\": 5 }", "{ \"hp\": 10 }", "[10, 5]"],
						"answer": 0,
						"why": "Assigning to a new key adds it. Printed dictionaries show every key and value.",
					},
					{
						"type": "code",
						"task": "Welcome to Bit's shop! Print [code]Potion costs 25[/code] using the [code]prices[/code] dictionary, then add a [code]\"shield\"[/code] for [code]60[/code].",
						"starter": r"""
extends Node

var prices = {"potion": 25, "sword": 100}

func _ready():
	# print the potion price, add the shield
	pass
""",
						"solution": r"""
extends Node

var prices = {"potion": 25, "sword": 100}

func _ready():
	print("Potion costs ", prices["potion"])
	prices["shield"] = 60
""",
						"hints": [
							"Look up with [code]prices[\"potion\"][/code]",
							"Add with [code]prices[\"shield\"] = 60[/code]",
						],
						"checks": [
							{"output": ["Potion costs 25"]},
							{"custom": func(ctx): return "" if ctx.node.prices.get("shield", 0) == 60 else "Add a \"shield\" key costing 60."},
						],
					},
					{
						"type": "fix",
						"task": "Bit asked for his mana, but this crashes. Make it print [code]Mana: 40[/code].",
						"starter": r"""
extends Node

var stats = {"hp": 100, "mana": 40}

func _ready():
	print("Mana: ", stats["mna"])
""",
						"solution": r"""
extends Node

var stats = {"hp": 100, "mana": 40}

func _ready():
	print("Mana: ", stats["mana"])
""",
						"hints": [
							"Keys must be spelled exactly the same.",
							"Use [code]stats[\"mana\"][/code]",
						],
						"checks": [
							{"output": ["Mana: 40"]},
						],
					},
				],
			},
			{
				"id": "w07_l4",
				"title": "Update & Loop Dictionaries",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Change values in place: [code]stats[\"hp\"] -= 10[/code]. Check first with [code]stats.has(\"key\")[/code], or read safely with [code]stats.get(\"key\", 0)[/code] (0 if missing). A [code]for[/code] loop over a dictionary gives you each [b]key[/b].",
						"example": r"""
extends Node

func _ready():
	var stats = {"hp": 100, "speed": 5}
	stats["hp"] -= 10
	for key in stats:
		print(key, ": ", stats[key])
	print(stats.get("luck", 0))
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var wallet = {"gold": 3, "gems": 1}
	wallet["gold"] += 10
	for k in wallet:
		print(k, "=", wallet[k])
""",
						"choices": ["gold=13\ngems=1", "gold=3\ngems=1", "13\n1"],
						"answer": 0,
						"why": "[code]+= 10[/code] updated gold, and the loop shows keys in the order they were added.",
					},
					{
						"type": "code",
						"task": "Bit picked up a pile of stuff. Count each kind into [code]counts[/code] (like [code]{\"coin\": 3, ...}[/code]), then loop over [code]counts[/code] printing [code]coin: 3[/code], [code]gem: 1[/code], [code]heart: 1[/code].",
						"starter": r"""
extends Node

var pickups = ["coin", "gem", "coin", "coin", "heart"]
var counts = {}

func _ready():
	for p in pickups:
		pass # count p here
	# now loop over counts and print
""",
						"solution": r"""
extends Node

var pickups = ["coin", "gem", "coin", "coin", "heart"]
var counts = {}

func _ready():
	for p in pickups:
		counts[p] = counts.get(p, 0) + 1
	for kind in counts:
		print(kind, ": ", counts[kind])
""",
						"hints": [
							"[code]counts.get(p, 0)[/code] gives the current count, or 0 the first time.",
							"Inside the first loop: [code]counts[p] = counts.get(p, 0) + 1[/code]",
							"Then [code]for kind in counts:[/code] and [code]print(kind, \": \", counts[kind])[/code]",
						],
						"checks": [
							{"custom": func(ctx): return "" if ctx.node.counts.get("coin", 0) == 3 else "counts[\"coin\"] should be 3."},
							{"output": ["coin: 3", "gem: 1", "heart: 1"]},
						],
					},
					{
						"type": "quiz",
						"q": "Which is safest if the key [code]\"luck\"[/code] might not exist?",
						"choices": ["stats.get(\"luck\", 0)", "stats[\"luck\"]", "stats.luck()"],
						"answer": 0,
						"why": "[code]get()[/code] returns your fallback value instead of crashing.",
					},
				],
			},
			{
				"id": "w07_l5",
				"title": "Boss: Inventory System",
				"xp": 80,
				"boss": true,
				"steps": [
					{
						"type": "read",
						"image": "heart.svg",
						"text": "[color=#ffd166]BOSS LEVEL![/color] Every adventure needs a backpack. You'll build a real inventory system — the same idea used in Minecraft-style games: a dictionary of item → amount, plus functions to add, remove and count.",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var inv = {"apple": 2}
	inv["apple"] = inv.get("apple", 0) + 3
	inv["pear"] = inv.get("pear", 0) + 1
	print(inv["apple"], " ", inv["pear"])
""",
						"choices": ["5 1", "3 1", "2 1"],
						"answer": 0,
						"why": "Apple: 2 + 3 = 5. Pear wasn't there, so get gives 0, plus 1 = 1.",
					},
					{
						"type": "code",
						"task": "Write three functions that use [code]inventory[/code]:\n• [code]add_item(item, amount)[/code] adds to the count\n• [code]remove_item(item, amount)[/code] returns [code]false[/code] if there isn't enough; otherwise subtracts, [code]erase[/code]s the item when it hits 0, and returns [code]true[/code]\n• [code]total_items()[/code] returns the sum of all amounts",
						"starter": r"""
extends Node

var inventory = {}

func _ready():
	add_item("potion", 3)
	add_item("key", 1)
	remove_item("potion", 1)
	print(inventory)
	print(total_items())

func add_item(item, amount):
	pass

func remove_item(item, amount):
	return false

func total_items():
	return 0
""",
						"solution": r"""
extends Node

var inventory = {}

func _ready():
	add_item("potion", 3)
	add_item("key", 1)
	remove_item("potion", 1)
	print(inventory)
	print(total_items())

func add_item(item, amount):
	inventory[item] = inventory.get(item, 0) + amount

func remove_item(item, amount):
	if inventory.get(item, 0) < amount:
		return false
	inventory[item] -= amount
	if inventory[item] == 0:
		inventory.erase(item)
	return true

func total_items():
	var total = 0
	for item in inventory:
		total += inventory[item]
	return total
""",
						"hints": [
							"add_item: [code]inventory[item] = inventory.get(item, 0) + amount[/code]",
							"remove_item: first [code]if inventory.get(item, 0) < amount: return false[/code], then subtract, then erase if it's 0, then [code]return true[/code].",
							"total_items: start [code]var total = 0[/code], loop [code]for item in inventory:[/code] adding [code]inventory[item][/code], return total.",
						],
						"checks": [
							{"output": ["{ \"potion\": 2, \"key\": 1 }", "3"]},
							{"custom": func(ctx): return _inventory_check(ctx.node)},
						],
					},
					{
						"type": "fix",
						"task": "The merchant's code has a sneaky bug: buying the last potion leaves [code]\"potion\": 0[/code] in the bag. It should disappear! Make it print [code]{ \"sword\": 1 }[/code].",
						"starter": r"""
extends Node

var bag = {"potion": 1, "sword": 1}

func _ready():
	use("potion")
	print(bag)

func use(item):
	bag[item] -= 1
""",
						"solution": r"""
extends Node

var bag = {"potion": 1, "sword": 1}

func _ready():
	use("potion")
	print(bag)

func use(item):
	bag[item] -= 1
	if bag[item] == 0:
		bag.erase(item)
""",
						"hints": [
							"After subtracting, check whether the amount is 0.",
							"[code]if bag[item] == 0:[/code] then [code]bag.erase(item)[/code]",
						],
						"checks": [
							{"code_has": "erase\\(", "msg": "Use [code]erase()[/code] to remove empty items."},
							{"output": ["{ \"sword\": 1 }"]},
						],
					},
					{
						"type": "quiz",
						"q": "For a player's backpack where you look items up by name, which fits best?",
						"choices": ["A dictionary: item name → amount", "An int", "A single string"],
						"answer": 0,
						"why": "Dictionaries are perfect for \"how many of X do I have?\" questions.",
					},
				],
			},
		],
	}


## Exercises the learner's inventory functions on a fresh inventory.
static func _inventory_check(n) -> String:
	for f in ["add_item", "remove_item", "total_items"]:
		if not n.has_method(f):
			return "Write a function called %s()." % f
	n.inventory = {}
	n.add_item("gem", 2)
	n.add_item("gem", 3)
	n.add_item("rope", 1)
	if n.inventory.get("gem", 0) != 5:
		return "add_item should add up: 2 gems + 3 gems = 5 gems."
	if n.remove_item("rope", 5) != false:
		return "remove_item should return false when there aren't enough."
	if n.inventory.get("rope", 0) != 1:
		return "When remove_item fails it shouldn't change anything."
	if n.remove_item("gem", 2) != true:
		return "remove_item should return true when it works."
	if n.inventory.get("gem", 0) != 3:
		return "remove_item should subtract the amount."
	n.remove_item("rope", 1)
	if n.inventory.has("rope"):
		return "When an item hits 0, erase it from the inventory."
	if n.total_items() != 3:
		return "total_items should add up every amount."
	return ""
