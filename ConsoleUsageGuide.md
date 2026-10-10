# Console Usage Guide - ZokersModMenu v2.2.0

ZokersModMenu adds a few global Lua functions you can call from a console mod. Balatro has no console of its own, so you need one such as DebugPlus. Open its console, then run a command with its Lua evaluation command (in DebugPlus: `eval cs_show()`).

Everything here can also be done from the menu; the commands are a shortcut.

## Starting stats

Values are limited to the same ranges as the menu. They apply to new runs when "Starting Stats" is on.

| Command | Sets | Range |
|---|---|---|
| `cs_money(100)` | Starting money | 0-5000 |
| `cs_hands(8)` | Hands per round | 1-25 |
| `cs_discards(5)` | Discards per round | 0-25 |
| `cs_hand_size(12)` | Hand size | 1-50 |
| `cs_hand_levels(5)` | Starting level of every poker hand | 1-100 |
| `cs_slots(8)` | Joker slots | 0-100 |
| `cs_consumable_slots(4)` | Consumable slots | 0-15 |

## Switches

Pass `true` or `false`.

| Command | Switch |
|---|---|
| `cs_custom_stats(true)` | Starting Stats |
| `cs_starting_items(true)` | Starting Items |
| `cs_custom_deck(true)` | Custom Deck (`cs_enable_custom_deck()` / `cs_disable_custom_deck()` also work) |
| `cs_free_rerolls(true)` | Free Rerolls |

## Starting items

The key can be given with or without its prefix.

| Command | Does |
|---|---|
| `cs_add_joker('j_joker')` | Adds a starting joker. Optional edition: `cs_add_joker('joker', 'negative')` (`foil`, `holo`, `polychrome`, `negative`) |
| `cs_add_voucher('v_blank')` | Adds a starting voucher |
| `cs_add_tag('tag_charm')` | Adds a starting tag |
| `cs_list_jokers()` | Prints every joker key and name, including modded ones |
| `cs_list_vouchers()` | Prints every voucher key and name |
| `cs_list_tags()` | Prints every tag key and name |

To remove starting items, use the Starting Items menu.

## Other

| Command | Does |
|---|---|
| `cs_show()` | Prints the current settings |
| `cs_open()` | Opens the mod menu |
| `cs_unlock_all()` | Unlocks and discovers all jokers, consumables, vouchers, decks, blinds and tags |

## Notes

- Commands are case sensitive.
- Output is printed to the game log, which a console mod shows on screen.
- Settings are saved immediately.
