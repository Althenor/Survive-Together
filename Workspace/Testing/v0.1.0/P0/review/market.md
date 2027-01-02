# Sales stall

<!-- GENERATED from manifests/market.json. Only the "Change to" column is yours to edit. -->

What the stall in the fortress sells for gold. The fortress upgrade card Sales Stall brings the plan, and the team builds the stall for gold, at level 1. After that the team raises its level at the stall itself, for gold alone, and each level adds more goods: more fruit at level 3, meat at level 6. Press B next to it. Materials go straight into storage, food to whoever buys it.

To change a number, write the new one under "Change to" and run `python Tools/build_defs.py --apply`.

## What each level sells

Every level also sells everything from the levels before it. The number in brackets is the price on the first day, in gold.

| Level | Costs | New at this level | Costs so far |
|---|---|---|---|
| **1** | 50 gold, once somebody has the card | <img src="https://dontstarve.wiki.gg/images/Log.png?ddd681" alt="log" height="28"> 5 logs (2)<br><img src="https://dontstarve.wiki.gg/images/Rocks.png?466be3" alt="rocks" height="28"> 5 rocks (3)<br><img src="https://dontstarve.wiki.gg/images/Cut_Grass.png?90b46e" alt="cutgrass" height="28"> 5 hay (1)<br><img src="https://dontstarve.wiki.gg/images/Berries.png?629a2e" alt="berries" height="28"> 3 berries (5) | 50 gold |
| **2** | 75 gold | <img src="https://dontstarve.wiki.gg/images/Twigs.png?2fb15c" alt="twigs" height="28"> 5 twigs (1)<br><img src="https://dontstarve.wiki.gg/images/Flint.png?aadd11" alt="flint" height="28"> 5 flint (2)<br><img src="https://dontstarve.wiki.gg/images/Watermelon.png?5d6323" alt="watermelon" height="28"> 1 watermelon (6) | 125 gold |
| **3** | 150 gold | <img src="https://dontstarve.wiki.gg/images/Banana.png?ba11e2" alt="cave_banana" height="28"> 1 banana (4)<br><img src="https://dontstarve.wiki.gg/images/Pomegranate.png?fbccea" alt="pomegranate" height="28"> 1 pomegranate (6)<br><img src="https://dontstarve.wiki.gg/images/Dragon_Fruit.png?28d231" alt="dragonfruit" height="28"> 1 dragon fruit (15) | 275 gold |
| **4** | 250 gold | <img src="https://dontstarve.wiki.gg/images/Marble.png?f93e19" alt="marble" height="28"> 1 marble (10)<br><img src="https://dontstarve.wiki.gg/images/Moon_Rock.png?189e68" alt="moonrocknugget" height="28"> 1 moon rock (15)<br><img src="https://dontstarve.wiki.gg/images/Gold_Nugget.png?f67236" alt="goldnugget" height="28"> 1 gold nugget (20)<br><img src="../art/iron.png" alt="st_iron" height="28"> 1 iron (15)<br><img src="https://dontstarve.wiki.gg/images/Carrot.png?e11b81" alt="carrot" height="28"> 2 carrots (6) | 525 gold |
| **5** | 400 gold | <img src="https://dontstarve.wiki.gg/images/Potato.png?cac9b1" alt="potato" height="28"> 1 potato (8)<br><img src="https://dontstarve.wiki.gg/images/Corn.png?569259" alt="corn" height="28"> 1 corn (8)<br><img src="https://dontstarve.wiki.gg/images/Gears.png?bb1d64" alt="gears" height="28"> 1 gears (30) | 925 gold |
| **6** | 600 gold | <img src="https://dontstarve.wiki.gg/images/Morsel.png?fe6bb2" alt="smallmeat" height="28"> 1 morsel (15)<br><img src="https://dontstarve.wiki.gg/images/Drumstick.png?87012f" alt="drumstick" height="28"> 1 drumstick (18)<br><img src="https://dontstarve.wiki.gg/images/Raw_Fish.png?c251a7" alt="fishmeat" height="28"> 1 raw fish (25)<br><img src="https://dontstarve.wiki.gg/images/Meat.png?ff3bf2" alt="meat" height="28"> 1 meat (35) | 1525 gold |

### Prices

`rules.rules`

Every kind of material has its own price. It rises with every purchase, and falls back at dawn to the price of the day.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Every purchase `price_up` | 50% |  | More than the one before, until dawn |
| At most `price_most` | x10 |  | The price of the day |
| Every new day `price_day` | x1.1 |  | The price of the day before |

## Price of each level

### Level 2

`levels.level_2`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Price of this level `level_price` | 75 |  | Gold, paid once by the team. It does not change from day to day |

### Level 3

`levels.level_3`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Price of this level `level_price` | 150 |  | Gold, paid once by the team. It does not change from day to day |

### Level 4

`levels.level_4`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Price of this level `level_price` | 250 |  | Gold, paid once by the team. It does not change from day to day |

### Level 5

`levels.level_5`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Price of this level `level_price` | 400 |  | Gold, paid once by the team. It does not change from day to day |

### Level 6

`levels.level_6`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Price of this level `level_price` | 600 |  | Gold, paid once by the team. It does not change from day to day |

## Goods

### Logs

`goods.log`

<img src="https://dontstarve.wiki.gg/images/Log.png?ddd681" alt="log" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 1 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 5 |  | For one purchase |
| Price `price` | 2 |  | Gold, on the first day |

### Rocks

`goods.rocks`

<img src="https://dontstarve.wiki.gg/images/Rocks.png?466be3" alt="rocks" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 1 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 5 |  | For one purchase |
| Price `price` | 3 |  | Gold, on the first day |

### Hay

`goods.cutgrass`

<img src="https://dontstarve.wiki.gg/images/Cut_Grass.png?90b46e" alt="cutgrass" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 1 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 5 |  | For one purchase |
| Price `price` | 1 |  | Gold, on the first day |

### Berries

`goods.berries`

<img src="https://dontstarve.wiki.gg/images/Berries.png?629a2e" alt="berries" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 1 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 3 |  | For one purchase |
| Price `price` | 5 |  | Gold, on the first day |

### Twigs

`goods.twigs`

<img src="https://dontstarve.wiki.gg/images/Twigs.png?2fb15c" alt="twigs" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 2 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 5 |  | For one purchase |
| Price `price` | 1 |  | Gold, on the first day |

### Flint

`goods.flint`

<img src="https://dontstarve.wiki.gg/images/Flint.png?aadd11" alt="flint" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 2 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 5 |  | For one purchase |
| Price `price` | 2 |  | Gold, on the first day |

### Watermelon

`goods.watermelon`

<img src="https://dontstarve.wiki.gg/images/Watermelon.png?5d6323" alt="watermelon" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 2 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 1 |  | For one purchase |
| Price `price` | 6 |  | Gold, on the first day |

### Banana

`goods.cave_banana`

<img src="https://dontstarve.wiki.gg/images/Banana.png?ba11e2" alt="cave_banana" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 3 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 1 |  | For one purchase |
| Price `price` | 4 |  | Gold, on the first day |

### Pomegranate

`goods.pomegranate`

<img src="https://dontstarve.wiki.gg/images/Pomegranate.png?fbccea" alt="pomegranate" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 3 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 1 |  | For one purchase |
| Price `price` | 6 |  | Gold, on the first day |

### Dragon Fruit

`goods.dragonfruit`

<img src="https://dontstarve.wiki.gg/images/Dragon_Fruit.png?28d231" alt="dragonfruit" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 3 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 1 |  | For one purchase |
| Price `price` | 15 |  | Gold, on the first day |

### Marble

`goods.marble`

<img src="https://dontstarve.wiki.gg/images/Marble.png?f93e19" alt="marble" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 4 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 1 |  | For one purchase |
| Price `price` | 10 |  | Gold, on the first day |

### Moon Rock

`goods.moonrocknugget`

<img src="https://dontstarve.wiki.gg/images/Moon_Rock.png?189e68" alt="moonrocknugget" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 4 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 1 |  | For one purchase |
| Price `price` | 15 |  | Gold, on the first day |

### Gold Nugget

`goods.goldnugget`

<img src="https://dontstarve.wiki.gg/images/Gold_Nugget.png?f67236" alt="goldnugget" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 4 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 1 |  | For one purchase |
| Price `price` | 20 |  | Gold, on the first day |

### Iron

`goods.st_iron`

<img src="../art/iron.png" alt="st_iron" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 4 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 1 |  | For one purchase |
| Price `price` | 15 |  | Gold, on the first day |

### Carrots

`goods.carrot`

<img src="https://dontstarve.wiki.gg/images/Carrot.png?e11b81" alt="carrot" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 4 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 2 |  | For one purchase |
| Price `price` | 6 |  | Gold, on the first day |

### Potato

`goods.potato`

<img src="https://dontstarve.wiki.gg/images/Potato.png?cac9b1" alt="potato" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 5 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 1 |  | For one purchase |
| Price `price` | 8 |  | Gold, on the first day |

### Corn

`goods.corn`

<img src="https://dontstarve.wiki.gg/images/Corn.png?569259" alt="corn" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 5 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 1 |  | For one purchase |
| Price `price` | 8 |  | Gold, on the first day |

### Gears

`goods.gears`

<img src="https://dontstarve.wiki.gg/images/Gears.png?bb1d64" alt="gears" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 5 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 1 |  | For one purchase |
| Price `price` | 30 |  | Gold, on the first day |

### Morsel

`goods.smallmeat`

<img src="https://dontstarve.wiki.gg/images/Morsel.png?fe6bb2" alt="smallmeat" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 6 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 1 |  | For one purchase |
| Price `price` | 15 |  | Gold, on the first day |

### Drumstick

`goods.drumstick`

<img src="https://dontstarve.wiki.gg/images/Drumstick.png?87012f" alt="drumstick" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 6 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 1 |  | For one purchase |
| Price `price` | 18 |  | Gold, on the first day |

### Raw Fish

`goods.fishmeat`

<img src="https://dontstarve.wiki.gg/images/Raw_Fish.png?c251a7" alt="fishmeat" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 6 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 1 |  | For one purchase |
| Price `price` | 25 |  | Gold, on the first day |

### Meat

`goods.meat`

<img src="https://dontstarve.wiki.gg/images/Meat.png?ff3bf2" alt="meat" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 6 |  | The team raises the level at the stall, for gold |
| Pieces `pieces` | 1 |  | For one purchase |
| Price `price` | 35 |  | Gold, on the first day |
