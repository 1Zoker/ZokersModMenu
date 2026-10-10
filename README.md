# ZokersModMenu v2.2.0

A customization menu for Balatro. Change your starting conditions, build a custom deck, pick starting jokers, vouchers and tags, and give yourself any item during a run. Modded content is picked up automatically.

## What's New in v2.2.0
- **Fixed empty item lists.** Starting Jokers/Vouchers/Tags and Give Consumable/Voucher/Tag could show no items after a content mod was removed. The menu no longer saves which tab it was on, and always falls back to a list that exists.
- **Item lists come from the game itself.** Jokers, vouchers, tags and consumables are read from the game, with one tab per mod and proper in-game names.
- **Vouchers apply cleanly.** Starting and given vouchers use the same path as a deck's built-in vouchers: no money spent, no shop voucher lost.
- **Tags take effect.** Starting and given tags now trigger straight away (money, hand levels, booster packs).
- **Right-click to remove.** Right-clicking an item in any list removes it: from your starting selection, your custom deck, or (in the Give lists) from what you hold in the run.
- **Typed stat values are limited** to the ranges listed below, and Shift+click steps by 10.
- **Console commands actually exist now** (see ConsoleUsageGuide.md).
- Rewritten from about 6,300 lines to about 1,750, with the unused code removed.

See changelog.md for the full history.

## Features

### Starting Stats
- Money ($0-5000), Hands (1-25), Discards (0-25), Hand Size (1-50)
- Starting level for all poker hands (1-100)
- Joker slots (0-100), Consumable slots (0-15)
- Ante scaling for blind requirements (1x, 1.5x, 2x, 3x, 5x)
- Click a value to type it, or use - / + (hold Shift for steps of 10)

### Deck Builder
- Each card can have its own enhancement, seal and edition
- Enhancements: Bonus, Mult, Wild, Glass, Steel, Stone, Gold, Lucky
- Seals: Gold, Red, Blue, Purple
- Editions: Foil, Holographic, Polychrome
- "Standard 52" builds a full deck using the current options
- Colour-coded counts (Green, Gold, Orange, Red)

### Starting Items
- Jokers (any number of copies, with an edition including Negative)
- Vouchers
- Tags
- Applied to new runs only; continued runs are left alone

### Give (during a run)
- Money: $10, $50, $100, $1000, "infinite", or reset to $0
- Playing cards with any enhancement, seal and edition (to hand during a round, otherwise to deck)
- Jokers with any edition
- Tarot, Planet, Spectral and modded consumable types
- Vouchers and tags
- Right-click any joker, consumable, voucher or tag in these lists to remove one you are holding. Removing a base-game voucher also undoes its effect (Hieroglyph and Petroglyph give back the hand/discard but leave the ante where it is); for vouchers from other mods the effect is only undone if that mod supports it.

### Other
- Free rerolls toggle
- Unlock: unlocks and discovers all jokers, consumables, vouchers, decks, blinds and tags
- Configurable menu key and a disable switch in the Steamodded config tab
- Console commands for use with a console mod such as DebugPlus

## Installation

1. Install Steamodded (and Lovely, which it requires)
2. Put the `ZokersModMenu` folder in your Balatro `Mods` folder, or install it with a Thunderstore mod manager
3. Launch Balatro and press `C`

## Usage

### Opening the menu
- Press `C` in the main menu or during a run (press it again to close)
- Or: Mods -> ZokersModMenu -> Config -> Open Mod Menu
- The key can be changed in that same config tab

### Main menu
Each feature has a YES/NO switch at the bottom of the main menu. A feature's button is greyed out until its switch is on. The switches are locked while a run is in progress, so set them from the title screen.

- **Starting Stats / Starting Items / Custom Deck** take effect when you start a new run
- **Give Items** must be switched on before starting a run to use the Give menu in it
- **Free Rerolls** makes every shop reroll cost $0

### Item lists
- Starting jokers: click to add a copy, right-click (or Shift+click) to remove one
- Starting vouchers and tags: click to select, right-click to deselect
- Give lists: click to give, right-click to remove one copy you are holding
- If content mods are installed, each mod gets its own tab next to Vanilla

### Deck builder
1. Choose the enhancement, seal and edition
2. Click a rank to add that card, right-click (or Shift+click) to remove it
3. Switch "Custom Deck" to YES in the main menu and start a new run

Keep at least one card of every suit in a custom deck.

## Support

If something goes wrong:
1. Check that Steamodded is installed and up to date
2. Try with other mods disabled to rule out a conflict
3. Report it at https://github.com/1Zoker/ZokersModMenu/issues with the crash screen or log

## Credits

- **Author**: Zoker
- **Community**: Balatro modding community for testing and feedback
