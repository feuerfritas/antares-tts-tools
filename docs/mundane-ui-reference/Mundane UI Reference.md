# Mundane UI: what the fighter card supports

This page lists every action, skill, piece of wargear, ability, weapon trait, weapon accessory and Wyrd power, and how the Mundane fighter card in Tabletop Simulator handles each one. Rosters are imported from **MundaManager (N26 export)**.

**Disclaimer**
- Supported: the Core Rules, Gangs of the Underhive and Gangs of the Outlands.
- Journals: House Escher's (Chem-Alchemy), House Goliath's (Gene-Smithing) and House Orlock's journals are supported; see **Journals** at the end. Other journals: only the gang rules, unless MundaManager also lists the item. Resolve their stimms and special wargear by hand, unless an existing card feature already covers them.
- Not supported yet: Dramatis Personae and Hangers-on. Support is planned for later.
- Every D3 is rolled as a D6 and halved, rounded up (1-2 = 1, 3-4 = 2, 5-6 = 3). The card shows the D6 as it fell, with "(D6 halved)" in the title and the halved number at the right end. A "natural 1" is a 1 on the D6 itself; a 2 halves to 1 but is not a natural 1.

## Legend

| Mark | Meaning |
| --- | --- |
| ✅ **Card** | The card resolves it: it rolls the dice, changes the stats and asks any questions. |
| 📋 **Roster** | MundaManager includes it in the statline or weapon profile; the card shows it as imported. |
| 🎲 **Table** | Resolved by moving models on the table; the card is not involved. |
| ⚠️ **Partly** | The card resolves the main part; **By hand:** in the entry says what is left to you. |
| ❌ **Not yet** | Not supported yet; resolve it by hand. |
| 🗓️ **Campaign** | Applies between battles only. |

Where to find things on the card:
- **Skills list**: under the stats. Hover it to show the **wargear list** (wargear and abilities); right-click it to switch back to the skills.
- **Actions panel**: hover **A**. The **Generic** tab holds the actions of the fighter's current status. The **Special** tab holds the dice rolls and every action granted by a skill, wargear, ability or Wyrd power.
- **Conditions panel**: hover **C**.
- **Weapons**: the diamonds W1–W3 (further weapons as W4+). Hover a weapon for its profile popup.
- **Questions and rolls**: questions ("Did the target move?", "Fight Back?" and so on) open in the panel over the stats. The item or effect asking is named in place of the skills list.
- **Selected fighters**: an action that targets "the selected enemy" or "the selected friend" uses the models selected on the table.

General rules:
- **Skills** stop working while the fighter is at 0 wounds, Seriously Injured or Out of Action.
- **Wargear** and **abilities** always work, even at 0 wounds.
- **Wyrd powers** work at 0 wounds, but not while Seriously Injured or Out of Action.
- **Stat colours**: green when better, orange when worse, purple when changed by a Wyrd power. Hover a stat to see what changed it.
- **Items in use** (Stimm-Slug, Jump Booster, Combat Chems, Escher stimms, Medi Skull, Stimm Implant, Stand Firm, Wild Snake, Glys Injector, Wheel Scythes, Legendary Names): the name turns green in the wargear list. Left-click the name to switch the item off or on (a stimm only on; right-click it to end its dose).
- **Save dice**: pale blue when saved by the invulnerable save, green when saved by the armour save, red for a natural 1 or 2 (always a fail), orange for any other fail.
- **Save modifiers**: "+1 Sv" means one better (4+ becomes 3+).
- **Friends**: fighters of the same gang, or of a team-mate's gang. To form a team, two players each place a model of their gang in front of the same side panel of the Mundane Controller (Team Alpha on the left, Team Omega on the right). Gang rules (House Delaque, Outcasts) count only the fighter's own gang.

---

## Abilities

Abilities belong to particular fighters, mostly pets and special gangers. They come from the roster's **Rules:** line (e.g. `Rules: "Grub's Up", Well Fed`), in any capitalisation. The abilities below are shown in the wargear list and, like wargear, always work, even at 0 wounds. Any other rule on that line is not shown; resolve it by hand.

| Ability | Status | What the card does |
| --- | --- | --- |
| Ambush Predator | ✅ Card + 🎲 Table | Adds the Fade (D) action to the Special tab, usable while Active. **On the table:** redeploying the model, as with Infiltrate. |
| Ashwing Lure | ✅ Card + 🎲 Table | Adds the Deploy Lure (S) action to the Special tab, usable while Active. **On the table:** the lure's effect. |
| Combat Chems Stash | ✅ Card | +D3 A until the end of the round; on a natural 1 (the D6 shows 1), A becomes 1 instead. Asks "Use Combat Chems?" when the fighter activates. Left-click its name in the wargear list to switch the chems off, or on again with a new roll. |
| Erratic Movement | ✅ Card | Sets M to 3" + D3" each time the fighter activates, until its next activation. |
| Fear Inducing | ✅ Card | Same as the Fearsome skill. |
| Frenzied | ✅ Card | +1 A (Frenzy condition). |
| Lands On Their Feet | ✅ Card | Counts every fall as 3" shorter, whether or not the Agility test passes. |
| Poison Blood | ✅ Card | Re-rolls Wound roll dice that show a 1 on the fighter's Toxin (X+) attacks, ranged or melee. No die is re-rolled more than once. |
| Precognition | ✅ Card | 4+ invulnerable save (3+ on a Caryatid Prime). |
| Regenerate | ✅ Card | Adds the Regenerate (S) action to the Special tab, usable while Active: on a D6 roll of 4+, the fighter regains 1 wound. |
| Rule Of Iron | ✅ Card | Re-rolls the gang's failed Bottle Check on the Mundane Controller while the fighter is on the table (not Out of Action). The second roll stands. |
| Small Target | ✅ Card | -1 to hit for ranged attacks against the fighter. |
| Bodyguard | ✅ Card | A friendly Leader or Champion within 2" of the fighter hit by a ranged attack (Template and Blast too): the attack pauses and the fighter's card asks "Transfer to Bodyguard?". Yes: that hit (with its Rapid Fire hits) is resolved against the fighter instead. Two bodyguards: the nearest is asked first. Also a skill in the House Orlock journal. |

---

## Pets

A pet's role line names its owner (`Cyber-Mastiff • Beast, Pet • Owner: Captain`): the fighter of that name in the same gang. The importer keeps the owner out of the pet's rank and type. The pet's **Leash Range** comes from its **Rules:** line (`Leash Range (3")`). "Within Leash Range" is measured base to base between the pet and its owner, as the cards stand on the table. A pet's rules below that help its owner work only while the pet is within its Leash Range of the owner, unless the entry says otherwise. They are listed in the pet's wargear list.

| Rule | Status | What the card does |
| --- | --- | --- |
| **The pet and its owner** | | |
| Activating together | ✅ Card | When a pet or its owner activates, the rest of the group (the owner and all its pets) that is still Ready gets a yellow Ready marker on S instead of green: "Rex and Rat are Ready to activate next, with Captain". Either may activate first. The yellow clears when that fighter activates, loses its Ready marker, goes Out of Action, or at the next round. Models Out of Action or not on the table are left out. |
| Group Activation | ✅ Card | Fighters a Group Activation takes along also get the yellow Ready marker until they activate. |
| Leash Range | ✅ Card | A pet that activates more than its Leash Range from its owner panics: "Panicked: Dash" shows over the stats for a moment and is said in chat. The action depends on the status it activated in: Dash when Active, Move when Suppressed, Crawl when Seriously Injured, Retreat when Engaged. No check while the owner is Out of Action or not on the table, nor for a pet without a Leash Range. **By hand:** taking that action. |
| **The pets' rules** | | |
| Sensor Array | ✅ Card | The owner's Intelligence checks are rolled with 3D6 and the best two kept: the highest die is dropped ("Sensor Array (Rex): 3D6, 6 dropped"). |
| Loyal Protector | ✅ Card | An enemy taking Coup de Grace with the owner selected is asked "Ignore Loyal Protector?" on its own card first. No: nothing happens and nothing is spent. Yes: the action goes ahead as normal. |
| Tenacious | ✅ Card | Taken Out of Action while it still has its Ready marker, the pet stays on the table instead ("Tenacious" over the stats) but still counts as Out of Action for its gang's Bottle Check. Without a Ready marker, it goes Out of Action as normal. |
| Omen Of Fortune | ✅ Card | The owner has a 4+ invulnerable save, if that is better ("Omen Of Fortune (Rex)"). |
| Psychic Manifestation | ✅ Card | While the pet is on the table (no Leash Range needed), the owner re-rolls a failed Willpower check to manifest a Wyrd power, once per round. |
| Charmed Companion | ✅ Card | The owner re-rolls one failed save die per round, armour or invulnerable ("Charmed Companion (Rex): 2 re-rolled"). |
| Target Paint | 🎲 Table | Nothing on the card. |
| Spare Mount | 🎲 Table | Nothing on the card. |
| Ashwing Lure | ✅ Card + 🎲 Table | See **Abilities**. |
| Beast Trainer | ✅ Card | An Orlock skill of the owner: see **House Orlock**. |

---

## Actions

Actions are in the actions panel (hover **A**). The Generic tab shows the actions of the fighter's current status. Taking an action spends its cost (S simple, D double, F free) and dims it until the activation ends.

| Action | Cost | Status | What the card does |
| --- | --- | --- | --- |
| Move | S | ✅ Card | Shows the move distance (M) in inches. |
| Dash | D | ✅ Card | Shows the move distance (M + I) in inches. Ranged weapons cannot fire afterwards, except Assault weapons. |
| Engage | S | ✅ Card | Rolls a D6 and shows the move distance in inches. Makes the next Fight or Coup de Grace free. |
| Charge | D | ✅ Card | Rolls M + D6 and shows the move distance in inches. Until the activation ends: +2 I, the next Fight is free, and charge bonuses apply (Bull Charge, Lance, Jump Booster). |
| Coup de Grace | S | ✅ Card | Rolls off against the selected enemy, D6 + S on each card. On an equal or higher roll, the enemy goes Out of Action. |
| Interact | S | ✅ Card | Spends the action. **On the table:** its effect. |
| Shoot | S | ✅ Card | Pays for the next shot from a weapon popup. Once per activation, unless a skill allows more. |
| Braced Shot | D | ✅ Card | Pays for a shot with a Heavy weapon. |
| Aimed Shot | D | ✅ Card | +1 to hit with every weapon that can aim (more with Sharpshooter or a Mono-Sight); their popups open in aimed mode. |
| Reload | S | ✅ Card | Reloads the weapon profile that is out of ammo, rolling for Scarce first. With several out of ammo, click the OUT marker of the one to reload. |
| Treat Ally | S | ✅ Card | Opens the Recovery Test of the selected Seriously Injured friend within 1". |
| Group Activation | S | ✅ Card | Takes a Leadership check, -1 for each Ready friend selected after the first. If passed, the selected friends within 3" are marked ⚡ and activate next. |
| Fight | D | ✅ Card | Pays for a round of close combat. The first weapon is the primary (A + 1 on the charge); a second weapon opens at x1. |
| Retreat | D | ✅ Card | Shows the move distance (I) in inches. |
| Crawl | D | ✅ Card | Shows the move distance (S) in inches. |
| Desperate Escape | D | ✅ Card | Rolls the die and applies the result: Out Cold or Out of Action. |
| Tend Wounds | D | ✅ Card | Adds its die to the fighter's own Recovery Test. |
| Recovery Test | – | ✅ Card | Opens the Recovery Test panel, with extra dice from helpers, a Medicae Kit and Tend Wounds. An enemy within 1" (not Seriously Injured) takes the fighter Out of Action instead. |
| Maintain Control | S or F | ✅ Card | Keeps a Continuous Wyrd power in effect. On the Special tab. |
| Concentrate | S | ✅ Card | A bonus to the Wyrd's Willpower checks to manifest powers until the activation ends. On the Special tab. |

**Special tab** (every status): Roll Dice, Roll Firepower, Roll Injuries, Agility Test, Falling Down, Nerve Check and Recovery Test each roll and show the result; Falling Down also works out the fall's height, Agility test, wounds and Injury dice. Out of Action takes the fighter Out of Action. Below the dice are the actions granted by skills, wargear, abilities and Wyrd powers, and the Wyrd actions Maintain Control and Concentrate. A Seriously Injured fighter has the dice only.

**Activation flow** (✅ Card): Ready and Active markers, the actions left, the Nerve Check, Recovery Test and Out of Action panels, Fight Back when a fighter is taken Out of Action in a fight, and Engaged set automatically when models are placed in base contact.

---

## Skills

| Skill | Status | What the card does |
| --- | --- | --- |
| **Agility** | | |
| Catfall | ✅ Card | Counts a fall as one level less (never below the lowest). An Active fighter then takes an Agility test; if passed, it is not Suppressed. A fall that still counts more than 0" ends the activation; one brought to 0" by the fall's own Agility test does no harm and does not end it. |
| Clamber | 🎲 Table | Climbing is resolved on the table. |
| Dodge | ✅ Card | Rolls a D6 for each wound that gets through the saves; on a 6 the wound is ignored. Not against Blast, Template or Web. |
| Mighty Leap | 🎲 Table | Leaping is resolved on the table. |
| Spring Up | ✅ Card | Regains the second action on a passed Agility test, taken when the fighter activates while Suppressed. |
| Sprint | ✅ Card | Adds the Sprint (D) action to the Special tab, usable while Active: shows the move distance (M + 2× I) in inches. |
| **Brawn** | | |
| Bull Charge | ✅ Card | +1 S and Knockback (6+) on melee weapons when charging. |
| Bulging Biceps | ⚠️ Partly | Allows a second, non-Heavy weapon alongside a Heavy melee primary. Braced Shot from A's panel shows the move it allows over the stats, "Braced Shot (D) - Initiative" and the inches (a Controller homebrew rule picks Initiative, Strength or the better of the two). **By hand:** making the move (before or after the shot). |
| **Combat** | | |
| Berserker | ✅ Card | +1 A (Frenzy condition). |
| Combat Master | ✅ Card | Always gives Assist and always Interferes. Never suffers Interference. |
| Counter-Attack | ✅ Card | Melee weapons open at x2 instead of x1 when fighting back (attacking outside the fighter's own activation). |
| Headbutt | ✅ Card | Adds a Headbutt weapon (E, S+1, AP -, L1, Additional Attack (1), Melee). |
| Heavy Blows | ✅ Card | +1 S on Heavy melee weapons. |
| Rain Of Blows | ✅ Card | A second, free round of close combat if the fighter is still Engaged after the first. |
| Two-Weapon Fighter | ✅ Card | The declared secondary weapon opens at x2. |
| **Ferocity** | | |
| Fearsome | ✅ Card | An enemy attacking the fighter in melee during its own activation takes a Willpower check first; on a fail, it is Feared (WS 6+). Shown as the Fearsome condition. |
| Iron Jaw | ✅ Card | +2 T against melee hits with AP - (including Light weapons in a fight). Not against Toxin. |
| Nerves Of Steel | ✅ Card | Avoids Suppression from a ranged hit on a passed Cool check. |
| Unstoppable | ✅ Card | Regains 1 wound on a passed Willpower check, taken when the fighter activates while wounded. |
| **Cunning** | | |
| Backstab | ✅ Card | Every melee weapon counts as having Backstab; one that already has the trait gets +2 S. |
| Cut-Throat | ✅ Card | Re-rolls the enemy's die once in a Coup de Grace when the enemy rolls higher. |
| Infiltrate | 🎲 Table | Setting up before round 1 is resolved on the table. |
| Lie Low | ✅ Card | Blocks ranged attacks from beyond the weapon's Short Range while the fighter is Suppressed: the shooter's card asks to Continue or call the attack off. |
| Overwatch | ❌ Not yet | **By hand:** interrupting an enemy's action to shoot it. |
| **Leadership** | | |
| Inspiring | ✅ Card | Group Activation is a free action (F). |
| Iron Will | ✅ Card | +1 to the gang's Bottle Check on the Mundane Controller. |
| Juggernaut | ✅ Card | Suppressed by a ranged attack only once the attack is over, and only if a wound got through. |
| **Savant** | | |
| Connected | 🗓️ Campaign | Campaign only. |
| Fast Reload | ✅ Card | Reloads every weapon that is out of ammo with one Reload action. |
| Medicate | ✅ Card | Adds the Heal Ally (S) action to the Special tab, usable while Active or Suppressed: the selected friend (or the fighter itself) regains 1 wound. |
| Mentor | 🗓️ Campaign | Campaign only. |
| Munitioneer | ✅ Card | Adds the Distribute Ammo (S) action to the Special tab, usable while Active or Suppressed: friends within 6" with a weapon out of ammo take an Int check; if passed, the weapon is reloaded. |
| **Shooting** | | |
| Fast Shot | ✅ Card | Two Shoot actions per activation. |
| Gunfighter | ✅ Card | A second Light weapon fires for free when the fighter shoots with a Light weapon. |
| Hip-Shooting | ✅ Card | Ranged weapons without Heavy count as Assault. |
| Marksman | ✅ Card | +1 to hit beyond Short Range (within Long Range), shown in the weapon popup. |
| Precision Shot | ✅ Card | No armour save against a wound from a natural 6 to hit (not Blast or Rapid Fire). |
| Sharpshooter | ✅ Card | +2 to hit with Aimed Shot instead of +1. |
| **Other** | | |
| Hit & Run | 🎲 Table | The consolidation move is resolved on the table. |

---

## Wargear

| Wargear | Status | What the card does |
| --- | --- | --- |
| Bio-Booster | ✅ Card | -1 Lethality on the first wound that takes the fighter to 0 wounds; at Lethality 0, rolls 2 Injury dice and keeps the better. Then it is used up (greyed out). |
| Bomb Delivery Rats | ❌ Not yet | Shown in the wargear list only. Resolve by hand. |
| Carapace Armour (Light / Heavy) | 📋 Roster + ✅ Card | Sv and I are included in the roster's statline. Heavy: -1 to every Agility test, shown as "Agility Test (-1)". |
| Chaos Familiar | ❌ Not yet | Shown in the wargear list only. Resolve by hand. |
| Cult Icon | ✅ Card | Re-rolls a failed Group Activation check once. |
| Dirt Bike | 📋 Roster | The mount's stats are included in the roster's statline. Its M cannot be changed by wargear or Wyrd powers. |
| Drop Rig | ✅ Card | Adds the Descend (S) action to the Special tab: shows 3" horizontally and 12" vertically. |
| Grapnel Launcher | ✅ Card | Adds the Grapnel (D) action to the Special tab: shows 12" in a straight line, ending on a higher level. |
| Grav Chute | ✅ Card | No damage from falls, and never Suppressed by one. The fall is otherwise worked out as usual (height, Agility test); a fall that counts more than 0" still ends the activation. |
| Hazard Suit | ✅ Card | Immune to Blaze and Rad-Phage. |
| Medicae Kit | ✅ Card | One extra Injury dice when the fighter assists a Recovery Test, the best one kept. |
| Mesh Armour | ✅ Card | +1 Sv against close combat attacks (melee weapons, and Light weapons used in a fight). |
| Photo-Goggles | ✅ Card | -2 to the Initiative check against Flash. **On the table:** seeing through smoke. |
| Photo-Lumens | 🎲 Table | Visibility is resolved on the table. |
| Reflec Shroud | ✅ Card | Las, Plasma and Melta weapons count as AP - against the fighter. |
| Refractor Field | ✅ Card | 5+ invulnerable save. Burns out on a natural 1 (greyed out); left-click its name in the wargear list to restore it. |
| Respirator | ✅ Card | 5+ invulnerable save against Gas. |
| Servo-Harness (Partial / Full) | 📋 Roster | Its stat changes must come from the roster's statline. |
| Stimm-Slug Stash | ✅ Card | +2 M, S and T until the fighter's next activation, then a D6: on a 1, the fighter loses a wound with no save. Adds the Stimm-Slug (F) action to the Special tab, once per battle. Left-click its name in the wargear list to end it early (no roll) or to start it (counts as used). |
| Extra Arm (rule or wargear) | ✅ Card | Braced Shot costs S instead of D, but not in the same activation as a Move or a Shoot. |

### Gang wargear and mutations

Outcast mutations are listed in the roster as wargear, so they appear in the wargear list.

| Wargear | Gang | Status | What the card does |
| --- | --- | --- | --- |
| Seven-Pointed Breastplate | Outcasts | 📋 Roster | +1 Sv must come from the roster's statline. Whether MundaManager includes it is not confirmed yet. |
| Conduit Of Ozostium | Outcasts | ✅ Card (import) | Adds the Wyrd subtype and the Force Blast power on import, if the roster does not already have them. |
| Gloves Of Ozostium | Outcasts | ✅ Card (import) | Adds the Wyrd subtype and the Flaming Weapon power on import, if the roster does not already have them. |
| Seven-Pointed Talisman | Outcasts | ✅ Card | +1 Cl for the bearer, and for every fighter (friend or enemy) while within 6" of it. |
| Void Soul | Outcasts | ✅ Card | Asks before a Wyrd power is cast with the fighter selected as a target: Continue casts the power, X calls it off with nothing spent. |
| Extra Appendage | Outcasts | 📋 Roster | +1 A, included in the roster's statline. A fourth weapon goes to the W4+ list. |
| Horrific Appearance | Outcasts | ✅ Card | Same as the Fearsome skill, at 0 wounds too. |
| Massive Claws | Outcasts | 📋 Roster | Imported as the roster's own weapon. |
| Needle Spines | Outcasts | ✅ Card | +1 Sv in close combat. Adds the Fire Spines (S) action to the Special tab, once per battle, usable while Active or Suppressed: every other fighter within 3" takes an automatic Toxin (3+) hit (S -, AP -, L1), resolved nearest first. Afterwards the item is greyed out and the Sv bonus is lost. |
| Tentacles | Outcasts | ✅ Card | Re-rolls a failed Agility test once, shown as "Agility Test (RR)". |
| Toxic Blood | Outcasts | ✅ Card | Counts each wound that gets through the fighter's saves (until it is at 0 wounds). After the attack, every other fighter within 1" takes that many Agility tests; each failure is an automatic Toxin (3+) hit, resolved nearest first. |
| Wing Membranes | Outcasts | ✅ Card | Passes the Agility test of a fall automatically when jumping down: Falling Down asks "Jumping down?". |
| Exo Suit | Ironhead Squats | ✅ Card | Immune to Blaze and Rad-Phage. |
| Book Of The Redemption | Cawdor | ❌ Not yet | Shown in the wargear list only. **By hand:** Words of Wrath. |
| Pyromantic Mantle | Cawdor | ✅ Card | Blaze (5+) on melee weapons during the fighter's activation. A weapon's own Blaze is kept as it is. |
| Psychomancer's Harness | Delaque | 🎲 Table | Its movement is resolved on the table. |
| Jump Booster | Orlock | ✅ Card | +3 M and Flying for the activation; on the charge, +1 to hit and +1 S with every weapon; grenades and Template weapons become Unstable. Asks "Activate Jump Booster?" when the fighter activates. Left-click its name in the wargear list to switch it off or on. |
| Augurspex | Van Saar | 🎲 Table | Its set-up distance is resolved on the table. |
| Refraction Cloak | Van Saar | ✅ Card | -1 to hit for shots at the fighter if it moved, -2 if it did not. The shooter's card asks "Did the target move?". |
| Servo-Medicae | Van Saar, Escher | ✅ Card | Adds the Auto-Medicate (F) action to the Special tab, usable while Active: on a passed Int check, the selected fighter (itself or a friend, Active or Suppressed) regains 1 wound. Also read as "Servo-Medicate". |
| Vox Array | Van Saar | ✅ Card | Group Activation is a free action (F), at 0 wounds too. |
| Magnacles | Palanite Enforcers | ✅ Card | Adds the Restrain (D) action to the Special tab, usable while Engaged: the selected enemy takes an Agility test; on a fail, it is Webbed. |
| Orrus Hunting Rig | Spyrers | ✅ Card | Invulnerable save by the fighter's Tier: 6+ at Tier 0, 5+ at Tier 1, 4+ at Tier 2 and up. |
| Sovereign Hunting Rig | Spyrers | ✅ Card | Invulnerable save by the fighter's Tier: 6+ at Tier 0, 5+ at Tier 1 and up. |
| Yeld Hunting Rig | Spyrers | ✅ Card | +1 to saves against shooting attacks while in cover, from Tier 2. The cover question starts 1 higher and can go 1 past the usual maximum; set it to 0 when the fighter is not in cover. |
| Mirror Shield (weapon) | Spyrers | ✅ Card | Invulnerable save by the Tier in its name: none for a plain "Mirror Shield", 6+ at Tier 1 and 2, 5+ at Tier 3. |
| Corpse Grinder Cult Icon | Corpse Grinder Cults | ✅ Card | Adds the Enrage (S) action to the Special tab, usable while Active: Ready and Active friends wholly within 6" each add D3 to M until the end of the round. |

**Spyrer Tiers**: MundaManager's export does not include a hunting rig's Tier. Add it to the fighter's **Note** in MundaManager, e.g. `Note: Tier 1` or `Note: Tier 2, any other notes`. A fighter with no Tier in its note counts as Tier 0. The Mirror Shield's Tier is part of its name in the export ("Mirror Shield (Tier 3)"), so it needs no note. If a fighter has several invulnerable saves (a rig and a Mirror Shield), the best one counts. Every item that gives an invulnerable save shows it after its name in the wargear list, e.g. "Sovereign Hunting Rig (6++)", "Refractor Field (5++)", "Precognition (4++)"; a Mirror Shield that gives one is listed there as "Mirror Shield (5++)".

**Flying** (the subtype, or a Jump Booster in use): no damage from falls, and never Suppressed by one. The fall is otherwise worked out as usual (height, Agility test); a fall that counts more than 0" still ends the activation, as for every fighter.

---

## Weapon traits

| Trait | Status | What the card does |
| --- | --- | --- |
| Additional Attacks (X) | ✅ Card | +X attacks, once per round. Never declared primary or secondary; while Engaged with a primary declared, its diamond shows "AA". |
| Ammo (X+) | ✅ Card | Rolls the Ammo check after firing; below X, the weapon is out of ammo. |
| Arc (X) | 🎲 Table | The field of fire is resolved on the table. |
| Assault | ✅ Card | One free Shoot with the weapon after a Dash. |
| Auxiliary | 📋 Roster | Included in the roster's weapon profile. |
| Backstab | ✅ Card | +1 S when a friend is also fighting the target. |
| Blast (3" / 5") | ⚠️ Partly | Rolls to hit, scatters on a miss and misfires on a double 1. Select the fighters under the marker; each is resolved on its own card. **By hand:** the extra markers from Rapid Fire. |
| Blaze (X+) | ✅ Card | One extra hit on a Wound roll of X+. |
| Breaching (X+) | ✅ Card | No armour save against a wound from a Wound roll of X+. |
| Combi | ✅ Card | Fires one profile, or both at the same target at -1 to hit each. |
| Concussive (X+) | ✅ Card | Concussion (-1 I) until the end of the target's next activation, on a Wound roll of X+. With the Controller's "Single Knockback/Concussive" homebrew rule: one stack at most; more renew it. |
| Cursed | ✅ Card | Insanity for a fighter hit that fails a Willpower check. A natural 1 to hit curses the wielder. |
| Damage (X) | ✅ Card | Each unsaved wound removes X wounds. |
| DriveBy (homebrew) | ✅ Card | Keeps a Heavy melee weapon usable for a Mounted fighter, as Lance does. Given by the Heavy Hand Weapon homebrew rule. |
| Drag | ⚠️ Partly | Drags the target D3" towards the attacker if a D6, rolled on the target's card after the attack, equals or beats its S. **By hand:** Drag from Blast or Template hits. |
| Flash | ✅ Card | Replaces the Wound roll with an Initiative check; on a fail, the target is Blind and loses its Ready marker. |
| Gas | ✅ Card | No armour save (a Respirator gives a 5+ invulnerable save). |
| Graviton Pulse | ✅ Card | Replaces the Wound roll with a Strength check; on a fail, the target is wounded with no armour save. **On the table:** the marker's terrain effect. |
| Heavy | ✅ Card | Braced Shot only, no Aimed Shot. No second weapon in melee (unless Bulging Biceps). A Mounted fighter cannot use a Heavy melee weapon unless it has Lance or DriveBy. |
| Independent | ✅ Card | Can be fired at any time in the fighter's activation, even after its Shoot action or a Dash, and costs no action ("SHOOT (Independent)"). Its hit rolls are always at BS 4+, and nothing modifies them: its Hit shows "-" (a middle click still sets its re-rolls), no Aimed Shot, and its popup shows BS 4+ over the stats. Engaged, it can't be fired, as any ranged weapon without Light. |
| Knockback (X+) | ✅ Card | Pushes the target 1" on a Hit roll of X+. With Blast, rolls a D6 for each fighter caught. With the Controller's "Single Knockback/Concussive" homebrew rule: a fighter is knocked back once in an attacker's activation. |
| Lance | ✅ Card | +1 S on the charge for a Mounted fighter. Keeps a Heavy melee weapon usable while Mounted. |
| Lance-Bomb | ✅ Card | Spent after its first hit (SPENT); click it to prime it again. |
| Light | ✅ Card | Usable while Engaged as part of a Fight, as the primary or secondary weapon. A Light ranged weapon then makes one attack only (x1), regardless of traits or skills: no Rapid Fire, no Additional Attacks. Declared secondary automatically when there is no second melee weapon. Cannot be used in melee while out of ammo, jammed or spent, until reloaded. |
| Limited | ✅ Card | Out of ammo for the rest of the battle (SPENT). |
| Melee | ✅ Card | Usable while Engaged. |
| Paired (X) | ✅ Card | A + X when declared primary. No second weapon alongside it. |
| Parry | ✅ Card | +1 Sv against close combat attacks, only on the declared primary weapon (PRI), or also on the secondary during the fighter's own activation. When defending, left-click the weapon to make it the primary. |
| Power Pack | 📋 Roster | Included in the roster's weapon profile. |
| Rad-Phage | ✅ Card | Radphage condition (-1 T) on a wound. |
| Ram | ❌ Not yet | **By hand:** usable only after a Charge. |
| Rapid Fire (X) | ✅ Card | Fires in RF mode with Firepower dice. |
| Reckless | ❌ Not yet | **By hand:** a random target among the models near the intended one. |
| Reliable | ✅ Card | Ignores the first ammo symbol each round. |
| Rending (X+) | ✅ Card | +1 AP (AP -1 becomes -2) on a natural Wound roll of X+. |
| Scarce (X+) | ✅ Card | Reloading needs a D6 roll of X+. |
| Shield | ✅ Card | +1 Sv against ranged attacks from outside the fight. |
| Shock (X+) | ✅ Card | Automatic wound on a Hit roll of X+. |
| Shred (X+) | ✅ Card | +1 Lethality on a Wound roll of X+. |
| Single Shot | ✅ Card | Spent after one shot (SPENT). |
| Smoke | ✅ Card | Never wounds or Suppresses. **On the table:** the smoke cloud. |
| Template | ✅ Card | No Hit roll. Every selected fighter is hit, each resolved on its own card. |
| Toxin (X+) | ✅ Card | Wounds on X+ instead of comparing S to T. |
| Twin-Linked | ✅ Card | Offers to re-roll the Firepower dice on a hit in Rapid Fire mode. |
| Unstable | ✅ Card | Hits the shooter on a natural 1 to hit: in Rapid Fire mode with every hit the Firepower dice show, otherwise with one. With the Controller's "Unstable: One Hit" homebrew rule, always one. |
| Unwieldy | ✅ Card | I counts as 1 in close combat. |
| Web | ✅ Card | No armour save. Webbed condition instead of losing a wound. |

**Ranged hits and cover**: every ranged hit Suppresses an Active target (except Smoke). Shooting at a Seriously Injured target is -1 to hit. Cover is asked at the save roll.

## Weapon accessories

| Accessory | Status | What the card does |
| --- | --- | --- |
| Focusing Crystal, Hotshot Las Pack, Infra-Sight, Suspensors | 📋 Roster | Included in the roster's weapon profile. The name is shown after the weapon's traits. |
| Las-Projector | ✅ Card | -1 to the target's cover within Short Range. |
| Mono-Sight | ✅ Card | +2 to hit with Aimed Shot. |
| Telescopic Sight | ✅ Card | -1 to the target's cover beyond Short Range. |

An accessory carried by one of the fighter's weapons is named in that weapon's profile, so it is left out of the wargear list even when the roster also lists it as wargear.

---

## Wyrd powers

**Casting** (✅ Card): Wyrd powers are shown in the skills list and cast from the Special tab, which makes the Willpower check. Every enemy Wyrd within 18" is asked "Disrupt Power?" on its own card; the first to accept rolls to disrupt (-2 to the caster, or a natural 2 stops the power). Meanwhile the caster's card shows "Awaiting Disruption" with a Skip button. A Continuous power stays in effect (⏳ before its name, Maintaining Power condition) until it ends or is not maintained; left-click its name in the skills list to switch it on or off by hand. Wyrd powers work at 0 wounds.

| Power | Cost | Status | What the card does once manifested |
| --- | --- | --- | --- |
| Force Blast | F/C | ✅ Card | Arms the Wyrd with the Force Blast weapon while in effect. |
| Flaming Weapon | F/C | ✅ Card | Blaze (5+) on one melee weapon while in effect (click the weapon to choose if there are several). |
| Freeze Time | D | ✅ Card | Everyone within 12" gets only one action when activated this round. |
| Weapon Jinx | S | ⚠️ Partly | Cast only. **By hand:** its effect. |
| Terrify | D | ✅ Card | Suppresses the selected enemy within 18". If it is Ready, it takes a Cool check; on a fail, it loses its Ready marker. |
| Quickening | S/C | ✅ Card | +3 M and +2 I while in effect (may exceed the maximum). |
| Hypnosis | S | ⚠️ Partly | Cast only. **By hand:** its effect. |
| Unbreakable Will | F/C | ✅ Card | Friends within 9" may use the Wyrd's Wil and Cl while in effect. |
| Zealot | S/C | ⚠️ Partly | Cast only. **By hand:** its effect. |
| Mind Control | S | ⚠️ Partly | Cast only. **By hand:** its effect. |
| Assail | S | ✅ Card | Suppresses the selected enemy on a passed BS check. |
| Force Wave | S | ⚠️ Partly | Cast only. **By hand:** its effect. |
| Catalyst | F/C | ⚠️ Partly | Cast only. **By hand:** its effect. |
| Hypnotic Gaze | D | ✅ Card | Removes the Ready marker of a Ready enemy within 9" that fails an Agility test. |
| The Horror | S | ✅ Card | A Nerve Check for the selected enemy within 12". |
| Leech Essence | S | ✅ Card | One hit (S3, AP -1, L1) on the selected enemy within 12". |
| Paroxysm | S/C | ✅ Card | BS and WS 6+ for the selected enemy within 9" while in effect. |
| Aura Of Despair | F/C | ✅ Card | -1 Cl for enemies while in effect. |
| Hallucinations | S | ✅ Card | Insanity for the selected enemy within 12" if it fails a Wil check. |
| Crush | F | ⚠️ Partly | Cast only. **By hand:** its effect. |
| Force Field | S/C | ⚠️ Partly | Cast only. **By hand:** its effect. |
| Terrible Truths | S | ✅ Card | Insanity for the selected enemy within 6" if it fails a Wil check. |
| Psychotic Lure | S | ⚠️ Partly | Cast only. **By hand:** its effect. |
| Deceitful Thoughts | D | ✅ Card | A Wil check for the selected enemy within 6". **By hand:** the outcome. |
| Cacophony Of Silence | S/C | ✅ Card | Enemies re-roll their ranged hits while in effect. A hit already re-rolled by the weapon's own rule is not re-rolled again. |
| A Perfect Void | F/C | ✅ Card | Enemies within 10" count the Wyrd as at Long range while in effect. |
| Eternal Slumber | S | ✅ Card | Takes a Seriously Injured enemy within 3" Out of Action. |
| Scouring | F/C | ✅ Card | Arms the Wyrd with the Scouring weapon (Template, Blaze (5+)) while in effect. |
| Levitation | F/C | ✅ Card | +3 M while in effect. |
| Warp Strength | F/C | ✅ Card | +2 S and +1 L on melee weapons while in effect. |
| Warp Shield | S | ✅ Card | +1 Sv for the Wyrd and friends within 3" until the end of the round. |
| Maddening Visions | S | ✅ Card | Insanity for any enemy that ends its activation within 3" this round. |

---

## Gang / Subtype rules

| Rule | Status | What the card does |
| --- | --- | --- |
| House Escher | ✅ Card | Re-rolls a natural 1 on Agility tests. |
| Wyld Hunt | ✅ Card | Re-rolls any failed Agility test. |
| Chymist Cult | ✅ Card | Shred (6+) on Toxin weapons. |
| House Delaque | ✅ Card | +1 Ld and +1 Wil with 2 or more friends of its own gang within 3", updated as models move. |
| House Goliath | ✅ Card | +1 S on the charge. |
| Palanite Enforcers | ✅ Card | Group Activation is a free action (F) while Active. |
| Outcasts | ✅ Card | No Nerve Checks, and no Willpower check against Fearsome, while the Leader is within 6". |
| Genestealer Cults | ✅ Card | +1 to Coup de Grace rolls. |
| Hangers-on | ✅ Card | No gang rules apply to them. |
| Spyrers | ✅ Card | Two activations per round. |
| Caryatid Prime | ✅ Card | Two activations per round, as for Spyrers. |
| Mounted | ✅ Card | M is never changed by wargear or Wyrd powers (except the Glys Injector). Heavy melee weapons cannot be used or declared unless they have Lance or DriveBy. |

---

## Journals

### House Escher: Chem-Alchemy

Any fighter may have these skills and wargear; they are listed here because they come from the Escher journal.

**Stimms** are wargear, each usable once per battle. Each one adds an action named "Stimm: <name>" (Administer Dose, cost S) to the Special tab, usable only while the fighter is **Active**. It counts as the fighter's Interact: one stimm (or the Interact action, or Wild Snake) per activation. Taking it turns the stimm's name green in the wargear list and the action grey; the dose lasts until the end of the battle. **Right-click** the grey action or the stimm's name to end the dose and make the stimm usable again. **Left-click** the stimm's name to dose it by hand, for a fighter that starts the battle with it.

| Stimm | Status | What the card does |
| --- | --- | --- |
| Blood Rush | ✅ Card | Regains 1 lost wound. The action is dimmed and refused while no wound is lost. Ending the dose by hand (right click) only re-arms it: the wound stays. |
| Grace | ✅ Card | +1 I and +1 to every Agility test. As each activation ends (the one it is taken in too, unless the fighter is Out of Action), asks "Moved 3" away?". **X**: an automatic S2, AP -2, Damage 1 hit on the fighter itself: Wound roll, armour or invulnerable save (no cover), then damage and Injury dice. |
| Hyper | ✅ Card | +2 M, and +3" in all on the Charge action. -1 to hit with every weapon, shown in the Hit column. |

**Skills**

| Skill | Status | What the card does |
| --- | --- | --- |
| Acrobatic | 🎲 Table | Resolved on the table. |
| Deadly Blows | ✅ Card | While the fighter's current Initiative (boosts included) is higher than that of every enemy engaged with it, each close combat attack (fighting back too) re-rolls one Injury dice: an Injury die first, a Serious Injury die only if the enemy is already Seriously Injured. Nothing is re-rolled when an Out of Action die shows. |
| Let's Dance | ✅ Card | After a Fight action, the next Shoot with a Light ranged profile in that activation is free. A Gunfighter's second weapon can follow it as usual. Also read as "Let´s Dance". |
| Lightning Reflexes | ✅ Card | 5+ invulnerable save against close combat attacks. Retreat costs F. |
| Perfect Strike | ✅ Card | In its own activation, left-clicking a melee weapon goes PRI → SEC → PS → PRI (with one melee weapon, PRI → PS → PRI). PS: one attack at WS 2+ (hit modifiers still apply; a natural 1 still fails), and no other weapon attacks in that fight except Additional Attacks. A second Fight (Rain Of Blows) unlocks the other weapons again. Not when fighting back. |
| Somersault | 🎲 Table | Adds the Somersault (D) action to the Special tab, usable while Active: "Move -> visible Point in 6"". The move itself is made on the table. |

**Chem effects** are written in brackets after a weapon's name in the roster, like accessories ("Needle rifle (Irradiating, Paralysing)"). The card takes them out of the name and writes them after the traits of every profile of that weapon. A chem on a weapon is left out of the wargear list. They start **off** (dark red). **Left-click** one in a profile popup to switch it on (bright green) or off for every profile of that weapon; it stays as set.

| Chem | Kind | Status | What the card does |
| --- | --- | --- | --- |
| Hallucinogen | Gaseous ammo | ✅ Card | If Injury dice were rolled for the target from an attack with this weapon (fighting back too), the target takes a Willpower check once the attack is over; on a fail, it gains Insanity. |
| Lifting | Gaseous ammo | 🎲 Table | Resolved on the table. |
| Pyrophoric | Gaseous ammo | ✅ Card | The weapon gains Blaze (5+), unless it already has Blaze (5+) or better. |
| Exploding | Poison | ✅ Card | If the target goes Out of Action to this weapon, once the attack is over the attacker's card asks "Exploding: Select Targets". The fighters selected are hit as by a Blast weapon with S -, AP -, Damage 1, Gas and Toxin (the weapon's own Toxin number; 3+ without one). |
| Irradiating | Poison | ✅ Card | The weapon gains Rad-Phage. |
| Paralysing | Poison | ✅ Card | Once the attack is over, the target takes a Toughness check for every successful Wound roll, all thrown at once. If any fails, it is Webbed. |

**Wargear**

| Wargear | Status | What the card does |
| --- | --- | --- |
| Auto-Chem | ✅ Card | Every stimm's action (Administer Dose) is a free action (F). |
| Multi-Harness | ✅ Card | Every profile of a ranged weapon with Light gains Reliable (shown after its traits, clickable like the trait's own). |
| Servo-Medicae | ✅ Card | See **Gang wargear and mutations**: Auto-Medicate (F) while Active, healing one friend (or itself) who is Active or Suppressed on a passed Int check. |

### House Goliath: Gene-Smithing

Any fighter may have these skills and wargear; they are listed here because they come from the Goliath journal. Gene-smithing comes in the roster's wargear line ("Wargear: Adaptive Biology, Drop rig, Over-Engineered, Stimm-slug stash").

**Gene-smithing**

| Gene-smithing | Status | What the card does |
| --- | --- | --- |
| Adaptive Biology | ✅ Card | A failed Strength or Toughness check is re-rolled once: said and shown in orange, then thrown again. Paralysing's Toughness checks too. When a Toxin profile's Wound roll against the fighter succeeds, those dice must be re-rolled once, after any other re-rolls; a die re-rolled already is not re-rolled again ("Adaptive Biology: 2 re-rolled"). |
| Adaptive Mind | 🗓️ Campaign | Recorded in MundaManager. |
| Data-Slug Overlay | ✅ Card | The first time the fighter activates in the battle, it takes an Intelligence check; on a fail, it gains Insanity. The name then turns grey. **Right-click** the name to re-arm it (checked again at the next activation); Start Game on the Mundane Controller re-arms it too. |
| Iron Flesh | 🗓️ Campaign | Recorded in MundaManager. |
| Over-Engineered | 🗓️ Campaign | Recorded in MundaManager. |
| Overdeveloped Musculature | 🗓️ Campaign | Recorded in MundaManager. |
| Redundant Organs | 🗓️ Campaign | Recorded in MundaManager. |
| Scar Tissue | ✅ Card | The Lethality of every wound the fighter suffers is 1 less, never below 1 ("Scar Tissue: Lethality 1 less", said when it changes the Injury dice). |
| Stimm Implant | ✅ Card | The Stimm Implant (F) action on the Special tab, in the fighter's own activation, not again while it lasts: +2 S until the end of the round (the name green). When the Mundane Controller starts the next round, it wears off and a D6 is thrown: on 4+ an automatic hit that wounds, S -, AP -, Damage 1, no save of any kind. |
| Survivor | ✅ Card | In a Recovery test, the worst die (unless every die is an Injury) is said and shown in orange, then thrown again once; the best die is then kept as usual ("Survivor: OOA re-rolled"). |

**Wargear**

| Wargear | Status | What the card does |
| --- | --- | --- |
| Chem Slugger | ✅ Card | The Chem Slug (S) action while Active, on the one friend selected (or the fighter itself). That fighter's first action of its next activation costs one less (D becomes S, S becomes F), said when it activates. When that activation ends, a D6: on 1-3 an automatic hit that wounds, S -, AP -, Damage 1, no save. |
| Medi Skull | ✅ Card | On (green) from the start: Treat Ally and Heal Ally cost F, and the Medicate skill keeps working while the fighter is Injured (at 0 wounds; not when Seriously Injured): Heal Ally stays on the Special tab, and the fighter can heal itself (select it). **Left-click** the name to switch it off (grey) or on again. |
| Servo-Medicate | ✅ Card | The same as Servo-Medicae (see **Gang wargear and mutations**). |

**Skills**

| Skill | Status | What the card does |
| --- | --- | --- |
| Fists Of Steel | 🗓️ Campaign | Recorded in MundaManager. |
| Ground Pound | ⚠️ Partly | The Shockwave (D) action while Active: a D6 + the fighter's S; on 6 or more, every other Active fighter within 6" (base to base, friend or enemy) is Suppressed. **By hand:** a fighter without a card. |
| Immovable Object | ✅ Card | The Stand Firm (D) action, in any status: until the fighter's next activation, its armour save is 2 better (not the invulnerable save) and it cannot become Suppressed, except when set by hand ("stands firm" in chat). |
| Tireless Worker | 🗓️ Campaign | Recorded in MundaManager. |
| Unleash The Beast | ⚠️ Partly | The Flex (D) action while Engaged: every other fighter within 1" (friend or enemy) takes a Strength check on its own card; each that fails throws a D3 and shows 'Pushed back X"'. **By hand:** moving the models. |
| Unstoppable Force | ✅ Card | After the Charge action, until the end of that activation, every melee profile gains Knockback (4+), shown bright green after its traits, unless it has Knockback (4+) or better of its own. |

### House Orlock

Any fighter may have these skills and wargear; they are listed here because they come from the Orlock journal. **Legendary Names** come in the roster's skills line ("Skills: Bigman, Iron Hard") but are shown in the **wargear list**, after the wargear, and work like wargear (even at 0 wounds). Each is on (green) from the start: **left-click** the name to switch it off (grey) or on again. A once-per-battle one turns grey once used: **right-click** the name to re-arm it.

**Gang variants**

| Gang | Status | What the card does |
| --- | --- | --- |
| Wrecking Crew | ✅ Card | Hit by a Blast weapon fired by a friend (or by itself), the fighter has a 5+ invulnerable save, if that is better ("5+ Inv (Wrecking Crew)"). The gang's type must read "House Orlock: Wrecking Crew". |
| Outrider Gang | 🎲 Table | Nothing on the card. |

**Legendary Names**

| Legendary Name | Status | What the card does |
| --- | --- | --- |
| Bigman | ✅ Card | Cover against an enemy's attack is 1 less: the cover question starts at +0, its bonus shown yellow, and goes up to +1 at most ("Bigman: less cover" in the save roll's brackets). |
| Bullet Dodger | ✅ Card | Once per battle. Before an enemy's ranged attack at the fighter, its card asks "Use Bullet Dodger?" (the attack waits). Yes: the attacker's successful hit dice are re-rolled once ("Bullet Dodger: re-rolled 5"), and in the fighter's next activation only Move, Dash, Crawl and Retreat can be taken (the rest dimmed). **By hand:** an attacker without a card. |
| Bullet Lord | ✅ Card | Once per battle. Before a hit roll at Rapid Fire, asks "Use Bullet Lord?". Yes: the lowest Firepower dice counts as 3 hits and also as the Ammo symbol ("Bullet Lord: FP 3"). |
| Chancer | 🎲 Table | Nothing on the card. |
| Iron Hard | ✅ Card | The first Serious Injury or Out of Action die of each Injury roll counts as an Injury ("Iron Hard: OOA counts as Inj"). When the fighter goes Out of Action, every gang's Bottle Check on the Mundane Controller is at -2 until the end of the round, shown yellow ("-2 Iron Hard (name)"); two Iron Hard fighters out in one round make it -4, and so on (a fighter counts once a round). |
| Iron Stare | ✅ Card | Until the fighter is first hit by a ranged attack (the name then grey; **right-click** it to re-arm). An enemy shooting at it (selected, or the nearest) takes a Cool check first; on a fail the attack is wasted: the action is spent, no hit dice are thrown. |
| Knockout | ✅ Card | A melee weapon's PRI / SEC diamond cycles through KO too (left click while Engaged): one attack with the weapon at the fighter's WS, wounding on 2+ whatever S and T ("Wound Roll: Knockout (2+)"). |
| One Shot | ✅ Card | Once per battle, for a weapon without Rapid Fire, Blast or Template. Asks "Use One Shot?" before the hit roll; yes: the hit die is a natural 6 ("One Shot: a natural 6"). |
| Slippery Scummer | ✅ Card | The fighter's first Retreat of the battle costs F, later ones D. Desperate Escape always succeeds: the fighter goes Out Cold, no die thrown. |
| Too Pretty For Primus | 🗓️ Campaign | Recorded in MundaManager. |
| True Grit | ✅ Card | Once per battle: the fighter's first Recovery test is an Injury, no dice thrown ("True Grit"). |

**Skills**

| Skill | Status | What the card does |
| --- | --- | --- |
| Beast Trainer | ✅ Card | Each of the fighter's pets within its Leash Range of it has +1 A, shown green ("Beast Trainer (Captain)"). See **Pets**. |
| Bodyguard | ✅ Card | See **Abilities**. |
| Bring It On! | 🎲 Table | Nothing on the card. |
| Demolitionist | 🎲 Table | Nothing on the card. |
| Shotgun Savant | ✅ Card | A weapon with "shotgun" in its name gains Reliable on profiles with an Ammo value or Rapid Fire (shown after its traits). An enemy shot by it gets 1 less from cover, at most +1 (the cover question starts at +0, yellow). |
| Strong Arm | ✅ Card | Grenades' ranges are 3" longer, shown green in the weapon's popup. |
| Sucker Punch | ✅ Card | Adds the Sucker Punch weapon (Melee, S, 1 attack, never PRI / SEC). Nothing else can be used after it in that round of combat, and it cannot be used after another weapon. While its popup is open, I shows 10, green. |

**Wargear**

| Wargear | Status | What the card does |
| --- | --- | --- |
| Bottle Of Wild Snake | ✅ Card | The Interact: Wild Snake (S) action on the Special tab, while Active or Suppressed, once per battle; it counts as the fighter's Interact for the activation. For the rest of the battle +1 Cl and -1 Wil (the name green). Like an Escher stimm: **right-click** the grey action or the name to end it and re-arm it; **left-click** the name to take it by hand. |
| Glys Injector | ✅ Card | Asks "Use Glys Injector?" when the fighter activates. Yes: a D3; M is that many inches more until the end of the activation (Mounted fighters too). On a natural 1 (the D6 shows 1) the fighter also takes an automatic hit, S4, AP -, Damage 1 (Wound roll, save, Injury dice), and is Suppressed. |
| Guard Mastiff | 🗓️ Campaign | Recorded in MundaManager. |
| Gun Harness | 🗓️ Campaign | Recorded in MundaManager. |
| Mechanic Kit | ✅ Card | Assisting a Vehicle's Recovery test (a fighter whose type says "Vehicle"), the fighter adds one more Injury dice. |
| Smoke Launcher | ⚠️ Partly | The Launch Smoke (S) action on the Special tab, while Active or Suppressed, once per battle (grey after; **right-click** it to re-arm). **On the table:** the smoke. |
| Wheel Scythes | ✅ Card | After the Charge action, +1 A until the end of the activation (the name green). |
