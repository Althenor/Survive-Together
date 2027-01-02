# 14: The first epic card of every character

**Status:** proposal, third version with the owner's changes from 2027-01-02. Nothing here is in the game, and the pictures are concepts. Numbers marked *ours* are starting points to discuss.

## The rules for all five

- An epic card **replaces the trait the character starts with, for good**. There is no way back during the run.
- Health and backpack size stay. So do all other cards.
- The character keeps the other weapons they collected and can switch to them. Only a werewolf can't.
- Chance (ours): 0.5% of skill cards at a level-up, 2% from the Butcher Mole, one per player.

| | Character | Card | In one line | What they give up |
|---|---|---|---|---|
| ![](concepts/card_1000_yard_stare.png) | **Wilson** | 1000 Yard Stare | A scoped rifle for the biggest enemy | The beard (+100 health, 20% less damage taken) and fewer jams |
| ![](concepts/card_no_fireplace_like_home.png) | **Willow** | No Fireplace Like Home | She stops throwing fire and becomes it | Setting enemies alight, and their explosions |
| ![](concepts/card_no_way_back.png) | **Wolfgang** | No Way Back | A werewolf all night, every night | Strength from kills and from a full backpack |
| ![](concepts/card_please_form_a_queue.png) | **Wurt** | Please Form a Queue | Every monster goes for the shield | The oath: healing everyone after 10 kills |
| ![](concepts/card_the_mountaintop.png) | **Winona** | The Mountaintop | Five missiles instead of one bolt | Faster towers, marked targets and weak spots |

## Wilson: 1000 Yard Stare

![The scoped Flintlock](concepts/wilson_scoped_flintlock.png)

- The Flintlock Repeater deals **8 times** its damage (208 instead of 26 at level 1) and waits **3 times** as long (2.25 s instead of 0.75 s). *Since then the Flintlock waits 1.5 s and hits 2 enemies (C176), so this card has to be measured again before it is built.*
- It reaches **20 units** instead of 13.5, aims at the enemy with the most health, and hits only that one.
- **Price:** closer than **60% of its range (12 units)** he deals **half** the damage. From 12 to 15 units he deals 15% less, and the last 15% disappears towards 20 units. Jams stay.
- Buy One Bullet, Get Two Free becomes inactive and is no longer offered. Each copy he has turns into **+10% critical chance** (ours), so the epic never destroys earlier choices.

**Where the weak zone ends.** The gates are 12 units from the Keep, the walls 12 to 16, and the corner towers 15.6. The owner decided: from the roof, it ends **one tile (4 units) behind the corner towers**.

| Standing | Half damage up to | Full damage from |
|---|---|---|
| On the ground | 12 units (60% of 20) | 20 units |
| On the roof | 19.6 units, one tile behind the corner towers | 26 units (the roof adds 30% reach) |

So from the roof he is for what is still on its way, not for what already stands at the walls. This counts only for this card. For all other guns the roof does not widen the weak zones.

## Willow: No Fireplace Like Home

![The ring of fire](concepts/willow_ring_of_fire.png)

- The Fire Brigade Whistle no longer shoots. A ring of fire with a radius of **4.5 units** burns everything around her for **60 damage every 0.5 s** (ours).
- **100% fire resistance:** no fire costs her health, neither her own nor anyone else's.
- She takes **30% less** of all other damage. Once a night, a deadly hit becomes an explosion (**150 damage, 8 units**) and she stands up with **50% health** (ours).
- **Price:** no reach, and the ring burns teammates for **15 a second** and the fortress for **30 a second** (decided). That is what her explosions do today, plus the owner's 50%. Friendly Fire Department would still switch it off.
- Each copy of Echoing Fire Alarm widens the ring by **0.5 units** (ours).

## Wolfgang: No Way Back

![The claw, as it is in the game](../Testing/v0.1.0/P0/art/werewolf_claws.png)

- From dusk to dawn he is **always** a werewolf, at any health. No chance, no 30 seconds, no rest.
- **Long claws on both hands** are already in the game for every werewolf, as the owner asked.
- Each copy of Anger Mismanagement, Moonlight Savings Time and Full Moon Subscription turns into **+25% claw damage** (ours), because their chance and time no longer matter.
- **Price, a deep hunger:** he gets hungry **3 times as fast**, by day too. A full stomach lasts about 7 minutes instead of 21. Ten kills as a werewolf restore 10 food, as today, so about **28 kills a minute** keep him from getting hungrier. An empty stomach costs health.
- At night he has no weapon, tools, storage box or Forge. His claws hurt the fortress **twice as much** (20 a swipe) and teammates as before. His backpack drops at dusk (ours).

**His music** (the owner's idea). While he is a werewolf, the first movement of Mozart's Symphony No. 25 plays in the background. He is called Wolfgang, after all.

| When | What |
|---|---|
| Dusk | Starts at **5:13** of the recording and fades in over **2 seconds** |
| 7:40 | Goes back to 5:13 and plays on. One round is 2:27 |
| Dawn | Fades out |

- Dusk and night together last 4 minutes in autumn and 5.5 in winter, so the piece starts over once or twice.
- DST's own fight music should be silent meanwhile, or the two play over each other (ours).
- Everyone hears DST's music on their own computer. We suggest that **only Wolfgang's player** hears this one (ours).
- **How:** DST only plays sounds from its own kind of sound file. Klei's Mod Tools have the program that makes it, FMOD Designer. We have not tried it yet: `UNKNOWN`.
- **Which recording:**
  1. The one the owner picked, if its musicians allow it. It stays out of this public repository: the piece is free, but this recording from 2020 is theirs.
  2. Otherwise **our own version**, which we may publish: [listen to the sample](concepts/music/no_way_back.ogg). It has the same bars at the same speed, played by free orchestra samples. One round is 2:35 and goes on to the final chord, so it starts over without a cut. [Sources, licences and how it is made](concepts/music/README.md).

## Wurt: Please Form a Queue

![Templar Sword](concepts/wurt_templar_sword.png) ![Templar Shield](concepts/wurt_templar_shield.png)

- Every ordinary monster within **12 units** goes for him and leaves walls, boxes and teammates alone. Bosses don't.
- He walks at **half speed**. While he stands still, he takes **1% less damage for every second**, up to **60%** after a minute. A step resets it.
- **In that stance he deals no damage:** he stands behind the shield and does not attack. The sword only strikes while he walks. This is our reading of the owner's answer.
- A **Templar Sword and Shield** replace the Halberd. The sword is weak on purpose: **18 damage every 1.2 s**, 4.5 units (ours).
- **The shield** deflects a hit with the same chance as his critical hits. He then takes **0 damage**, and **half of what the hit would have cost** heals a random player, him included, but never the same one twice in a row.
- **The chance to deflect is at most 50%** (decided), because critical chance can pass 100% in this game.
- **Alone,** he is the only one to heal, so every second deflected hit heals nobody.
- Sword and Shield should count as the Halberd for his auras, or the epic would switch those cards off (ours).

## Winona: The Mountaintop

![The launcher](concepts/winona_mountaintop.png) ![A micro-missile](concepts/winona_micro_missile.png)

- The Factory Arbalest fires **five high-speed micro-missiles, 0.15 s apart**, then reloads for **4 seconds** (ours). Attack speed shortens the reload, down to 1.5 s.
- Each missile explodes where it hits: **60 fire damage** to everything within **2.5 units** (ours). If its target dies, the next missile picks a new one.
- 25% critical chance and 25% more damage to bosses stay.
- **Price:** the explosions hurt teammates and the fortress, **5 to a player and 10 to a building** for each missile (ours, as for Willow's explosions). It is fire, so rain halves it, and hay burns.

## What the simulation says

Median of 12 random builds, with the weapon at its top level and everything from the Forge. Damage per second to **one tough enemy**, and to a crowd in brackets. The trait is switched off for the epic.

| | 0 cards: today | With the epic | 10 cards: today | With the epic | 20 cards: today | With the epic |
|---|---|---|---|---|---|---|
| **Wilson**, enemy 2 units away | 59 (157) | **163** (46) | 169 (397) | **278** (63) | 712 (1,193) | 596 (151) |
| **Wilson**, 13 units away | 115 | **277** | 246 | **467** | 632 | **980** |
| **Wilson**, 18 units away | out of reach | **306** | out of reach | **514** | out of reach | **1,077** |
| **Willow** | 126 (610) | **296** (597) | 252 (984) | **380** (674) | 525 (1,279) | 535 (844) |
| **Wolfgang** | 310 (638) | 334 (530) | 494 (971) | **627** (969) | 772 (1,253) | **1,261** (1,522) |
| **Wurt**, while he walks | 152 (897) | 74 (321) | 221 (1,174) | 128 (764) | 392 (1,362) | 244 (1,125) |
| **Winona** | 293 (130) | **352** (400) | 493 (177) | 472 (**494**) | 816 (417) | 800 (**645**) |

- **Wilson** needs distance. Against a boss next to him he only gains with few cards, and against a crowd he loses most of his damage.
- **Willow** gains early and against big enemies. Later she pays for the safety: with 20 cards a third less against a crowd.
- **Wolfgang** gains most with many cards. *Today* is the average of both forms, with the largest share of werewolf time he can reach.
- **Wurt** deals about half as much to one enemy while he walks, and **nothing while he stands still**. His gain, monsters leaving the walls alone, can't be seen here. Alone he could not win a night like this: it is a card for a team, or for a fortress with good towers.
- **Winona** becomes good against crowds and stays as good against bosses herself. What her towers lose comes on top of that.
- **Not measured:** the hunger, damage to friends and walls, cards that turn into something else (apart from Wilson's), and all towers.

## What the owner decided, 2027-01-02

1. Wilson on the roof: weak up to one tile behind the corner towers, for this card only.
2. Willow's ring: 15 a second to teammates and 30 to walls, the 50% included.
3. Wurt: deflecting stops at 50%, and he deals no damage while he stands still.
4. Every werewolf gets the long claws now.
5. Music for No Way Back: Mozart's Symphony No. 25, from 5:13 to 7:40, all night long.

Still open: which card to build first.

**Cheapest to build first:** Wilson and Wolfgang, which use what is already there. Winona needs a new projectile, Willow a new effect, and Wurt a new rule for what monsters go for.

The drawings are made by `python Tools/art/epics.py`.
