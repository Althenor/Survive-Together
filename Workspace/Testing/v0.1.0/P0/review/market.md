# Sales stall

<!-- GENERATED from manifests/market.json. Only the "Change to" column is yours to edit. -->

What the stall in the fortress sells for gold. The first copy of the fortress upgrade card Sales Stall opens it, and each further copy adds more goods. Materials go straight into storage, food to whoever buys it.

To change a number, write the new one under "Change to" and run `python Tools/build_defs.py --apply`.

### Prices

`rules.rules`

Every kind of material has its own price. It rises with every purchase, and falls back at dawn to the price of the day.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Every purchase `price_up` | 50% |  | More than the one before, until dawn |
| At most `price_most` | x10 |  | The price of the day |
| Every new day `price_day` | x1.1 |  | The price of the day before |

### Logs

`goods.log`

<img src="https://dontstarve.wiki.gg/images/Log.png?ddd681" alt="log" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 1 |  | The level is the number of copies of the card the team has |
| Pieces `pieces` | 5 |  | For one purchase |
| Price `price` | 2 |  | Gold, on the first day |

### Rocks

`goods.rocks`

<img src="https://dontstarve.wiki.gg/images/Rocks.png?466be3" alt="rocks" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 1 |  | The level is the number of copies of the card the team has |
| Pieces `pieces` | 5 |  | For one purchase |
| Price `price` | 3 |  | Gold, on the first day |

### Hay

`goods.cutgrass`

<img src="https://dontstarve.wiki.gg/images/Cut_Grass.png?90b46e" alt="cutgrass" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 1 |  | The level is the number of copies of the card the team has |
| Pieces `pieces` | 5 |  | For one purchase |
| Price `price` | 1 |  | Gold, on the first day |

### Twigs

`goods.twigs`

<img src="https://dontstarve.wiki.gg/images/Twigs.png?2fb15c" alt="twigs" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 2 |  | The level is the number of copies of the card the team has |
| Pieces `pieces` | 5 |  | For one purchase |
| Price `price` | 1 |  | Gold, on the first day |

### Flint

`goods.flint`

<img src="https://dontstarve.wiki.gg/images/Flint.png?aadd11" alt="flint" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 2 |  | The level is the number of copies of the card the team has |
| Pieces `pieces` | 5 |  | For one purchase |
| Price `price` | 2 |  | Gold, on the first day |

### Marble

`goods.marble`

<img src="https://dontstarve.wiki.gg/images/Marble.png?f93e19" alt="marble" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 2 |  | The level is the number of copies of the card the team has |
| Pieces `pieces` | 1 |  | For one purchase |
| Price `price` | 10 |  | Gold, on the first day |

### Meat

`goods.meat`

<img src="https://dontstarve.wiki.gg/images/Meat.png?ff3bf2" alt="meat" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Sold from stall level `stall_level` | 3 |  | The level is the number of copies of the card the team has |
| Pieces `pieces` | 1 |  | For one purchase |
| Price `price` | 25 |  | Gold, on the first day |
