# JunkMark

JunkMark is an addon for World of Warcraft: Forever that marks bag items the way Diablo 4 does: hover an item and press Space to mark it as junk, press again to make it a favorite. Junk is sold or disenchanted in bulk, and favorites cannot be sold.

## Features

- Mark any bag item with one key while hovering it: junk, favorite, or none
- Marks belong to the individual item, so marking one of two identical swords leaves the other alone
- Sell all junk at a vendor with one click, or automatically when a vendor opens
- Junk your character can disenchant can be queued for disenchanting instead, one item per click or key press
- Favorites are blocked from being sold while a vendor is open
- Overlay icons in your bags show what each marked item is and where it is headed
- Refundable items are never sold, and a sale only counts once the item has left your bags
- Marks follow items when bags are sorted, and are saved per character
- Keeps favorites out of the junk selling of Scrap, BetterBags, SellJunk, EllesmereUI, RestedXP and EnhanceQoL, and out of what OneForAll offers to destroy, and warns about sellers it cannot stop

## Getting Started

JunkMark is for World of Warcraft: Forever (Interface `16001`, client 1.60.1).

**With the CurseForge app:** pick your World of Warcraft: Forever installation, search for JunkMark, and click Install. The app keeps it updated.

**By hand:** download the zip from JunkMark's CurseForge page and extract it into the Forever client's AddOns folder. The zip holds one `JunkMark` folder, which must end up here, under that name:

```
World of Warcraft/_forever_/Interface/AddOns/JunkMark/
```

Then exit the game completely and start it again: a newly installed addon is not picked up by `/reload`. Check that JunkMark is listed and enabled in the AddOns list on the character screen.

Open your bags, hover an item, and press **Space**. Nothing is sold or disenchanted until you click for it.

## Marking Items

Hover an item in your bags and press **Space**:

| Press | Mark | Shown as |
| --- | --- | --- |
| 1st | Junk | Dimmed, with a coin (or a profession icon, see below) |
| 2nd | Favorite | Star |
| 3rd | None | |

- Space is only taken over while the cursor is on a bag item. Everywhere else it still jumps.
- It does not work during combat, because the game does not let addons change key bindings in combat.
- An item that can be neither sold nor used by a profession skips junk and goes straight to favorite.
- An item your character can disenchant **and** a vendor will buy has two junk steps: the first press makes it vendor junk (coin), the second queues it for disenchanting instead (purple, with the ability's icon), and the third makes it a favorite.

### Other bag addons

Marking also works in bag addons that draw their own bag window, such as Bagnon, Baganator and EllesmereUIBags. JunkMark has no code specific to any of them: it recognises item buttons built from the game's own bag-button template, which these addons use.

- JunkMark notices such a window the first time your cursor rests on one of its items, and remembers it. That first hover is needed once per character; after that the window's marks show as soon as it opens, including after a login or `/reload`.
- ElvUI, EllesmereUI Bags, BetterBags and Bagnon need no first hover: their bag window, or their item buttons, have fixed names that JunkMark looks for. (Added in 0.7.0 by reading their code; not yet seen in the game.)
- A bag addon reuses its buttons for different slots when it sorts or filters. JunkMark redraws a mark in the same frame the addon gives the button its new item's icon, so a mark does not sit on the wrong item while the bags rearrange. (Also 0.7.0, and also not yet seen in the game. Before that it was checked a few times a second.)
- While Bagnon shows another character's bags, no marks are drawn in its window.
- Only bag slots can be marked, not bank slots.
- Bag addons put things of their own in the corners of an item (Baganator and EllesmereUIBags write the item level top-left). The mark icon sits bottom-left by default, the corner that is usually empty; if that corner is taken in your layout, move it with `/jm corner`.

## Junk

Junk goes to a vendor unless you send it to a profession. Which of the two an item can go to depends on your character and the item.

### Manual or automatic

`/jm mode` sets what counts as junk. It is saved per character.

- **Manual**, the default: nothing is junk until you mark it.
- **Automatic** (`/jm mode auto`): gray items a vendor will buy are junk without being marked, and show the coin. Everything else still has to be marked.

In automatic mode Space on a gray item steps through favorite, then **not junk**, then junk again. Not junk is remembered for that one item, so it is never sold; another copy you loot later is junk like any other gray. Sell Junk, `/jm sell` and auto-sell take automatic junk along with what you marked.

- A gray item bought back from a vendor is junk again. Set it to not junk if you want to keep it.
- Not-junk marks are only cleaned up at the bank, like favorites, and only for items you no longer have.
- `/jm mode manual` switches back. Your not-junk marks are kept in case you return, but mean nothing while junk is manual.

### Selling

JunkMark sells from the game's own **Sell All Junk** button in the vendor window, where the client shows one. A click sells what JunkMark shows as junk and reports the total, in place of the game's own sale of every gray item. So the button never takes a favorite or a gray item you set to not junk, which the game's own sale would. The button is lit when there is something to sell, with the count on it, and there is no confirmation popup.

On a client without that button, a **Sell Junk (N)** button hangs under the bottom-right corner of the vendor window instead, in the same row as its tabs. It narrows to fit beside a tab another addon adds, and only drops to a row of its own when there is no room at all.

Either button sells every junk item bound for the vendor. Shift-click it to include items queued for a profession.

- An item only counts as sold once it has left your bags. Anything the vendor did not take keeps its mark and is reported.
- Items you can still return for a refund are never sold.
- There is no confirmation. Mistakes can be bought back from the vendor's buyback tab.

### Disenchanting

If your character knows an ability that uses an item up, junk it applies to can be queued for that ability instead of being sold: press Space a second time on the item. Currently that is Disenchant, for uncommon-to-epic weapons and armor, except items whose tooltip says they cannot be disenchanted. Queued junk is tinted purple with the ability's icon. Gear a vendor will not buy is queued on the first press, since nothing else can be done with it.

- A small movable panel shows the next item and how many are queued. Click the icon, with either mouse button, to process that item.
- The game requires a real click or key press for every spell cast, so the queue cannot run by itself.
- Items are processed in the order you marked them.
- Shift-right-click the icon to send that item back to the vendor pile instead.
- Shift-click **Sell Junk** to sell the queued items too.
- The queue pauses during combat.
- Some gear cannot be disenchanted and the game does not say so until you try. When the game refuses a queued item outright, JunkMark removes its mark, tells you, and stops offering to disenchant that kind of item.

A character with no such ability sells all junk. Junk marked for the vendor stays vendor junk if the ability is learned later.

## Favorites

While a vendor window is open, a favorite cannot be right-clicked or dragged; trying shows a red error. **Sell Junk** never touches favorites.

The protection covers selling only:

- A favorite can still be disenchanted by hand, deleted, or traded.
- The vendor window's **Sell All Junk** button sells for JunkMark (see [Selling](#selling)), so it never takes a favorite. An addon that calls the game's own sale of every gray item directly can still sell a gray favorite; the known ones are in the table below.
- Another addon that sells junk may not know about favorites. See below.
- `/jm clear` removes favorites along with junk marks.

### Other addons that sell junk

Other junk addons decide what is junk by item type, so they cannot tell a favorite from another copy of the same item. Run `/jm check` to see which of them JunkMark found on your character and what it did about each.

> Added in 0.7.0 (EnhanceQoL in 0.10.0, OneForAll in 1.1.0) by reading each addon's code at the version named. The guards have not each been checked in the game; OneForAll's were also run against its own code outside the game.

| Addon | Version read | What JunkMark does |
| --- | --- | --- |
| Scrap | 12.1.10 | Guarded: it never sells or destroys a favorite |
| BetterBags (its own selling) | development, 2026-11-18 | Guarded: it never sells a favorite |
| SellJunk | Beast-Masters copy, 2026-11-08 | Guarded: by slot where that version allows, otherwise for every copy of a favorited item |
| RestedXP inventory manager (auto-sell, delete when bags are full) | 4.11.36 | Guarded: it never treats a favorite as junk |
| EllesmereUI junk marker (Sell Junk, and Auto Sell Junk while the Junk Icon is on) | 9.8.9 | Guarded: no copy of an item is junk to it while one copy in your bags is a favorite |
| EnhanceQoL Vendor and Bags (selling by quality, by list and by category; the destroy queue; the loot-window delete button) | 13.23.0 | Guarded: no copy of an item is sold or deleted by it while one copy in your bags is a favorite |
| OneForAll Bags full helper (offers to destroy the cheapest item when loot does not fit) | 6.17.0 | Guarded: it never offers to destroy a favorite |
| OneForAll leftover quest items (a list in its settings, deleted when you click) | 6.17.0 | Guarded: a favorite is not on the list |
| OneForAll junk list (sold by its Sell junk) | 6.17.0 | Cannot be stopped; read for each new favorite, and warns if the item is on it |
| Dejunk | 3.5.1 | Cannot be stopped; asked about each new favorite, and warns if it counts it as junk |
| Vendor | 6.14.0 | Cannot be stopped; asked about each new favorite, and warns if it would sell it |
| Peddler | Cartas's copy, 2026-11-09 | Cannot be stopped; warns about gray favorites |
| EllesmereUI Auto Sell Junk with the Bags Junk Icon off | 9.8.9 | Cannot be stopped; warns about gray favorites |
| Leatrix Plus "Sell junk automatically" | 1.60.32 | Cannot be stopped; warns about gray favorites |
| EnhanceQoL "Automatically sell all junk items" | 13.23.0 | Cannot be stopped; warns about gray favorites |
| OneForAll "Sell junk" | 6.17.0 | Cannot be stopped; warns about gray favorites |

- A guard changes only what the other addon is told about favorites. Nothing is written to its settings, and JunkMark's junk marks are not passed to it.
- EnhanceQoL keeps its selling private, but every part of it skips an item on its own exclusion list. JunkMark makes that list answer for a favorite's item without adding anything to it, so the list in EnhanceQoL's settings shows only what you put there. If `/jm check` says EnhanceQoL is not guarded, the list was not there to hold the guard.
- OneForAll's Bags full helper asks one function of its own for the items it may offer, and JunkMark takes your favorites out of the answer. It goes by the individual item, so a second, unmarked copy of a favorite can still be offered.
  - The helper's Destroy button acts on the item it is already showing. Making that item a favorite while the helper is open does not take it off the helper.
  - A copy of OneForAll installed under another folder name cannot be reached that way. JunkMark then guards the helper through OneForAll's "never suggest" list, as it does EnhanceQoL's list: no copy of a favorited item is offered. OneForAll only makes that list the first time the helper opens or its settings show it, and `/jm check` says "not guarded yet" until then. Its leftover quest items are not guarded in that case.
- OneForAll's leftover quest items list works the same way: your favorites are taken out before it is shown, and before anything on it is deleted. Other stacks of the same item stay on it.
- OneForAll's Sell junk is a single private step that asks nothing about any one item, so JunkMark cannot stop it. With it on, it sells every gray item and everything on its own junk list each time a vendor opens. JunkMark warns when you make a favorite of a gray item or of an item on that list. Holding Shift as you open a vendor makes OneForAll skip that visit.
- Dejunk and Vendor keep their selling private, so JunkMark cannot stop them. It can ask them, so it tells you when a favorite needs adding to their own keep lists, and `/jm check` counts such favorites.
- The gray sellers only take gray items, so only a gray favorite is at risk. JunkMark warns once per session, per seller, when you make a gray item a favorite while one is active.
- EllesmereUI's Junk Items window can still list a gray favorite. It deletes only on your Ctrl-click.
- A junk seller not in this table is not known to JunkMark at all.

### Baganator's junk source

JunkMark offers itself to Baganator as its source of what is junk, and Baganator selects it unless you have picked a source there yourself. JunkMark's answer is exactly what JunkMark counts as junk: what you marked, plus gray items when junk is automatic, and never a favorite or an item set to not junk. Baganator's junk category, its `junk` search word, its sort order and its own junk coin then follow JunkMark, so there is one idea of junk in your bags.

- **One coin.** JunkMark draws its own mark in Baganator's window as it does everywhere. Baganator's own junk coin would say the same thing on the same items, so JunkMark hides it while it is Baganator's junk source. Nothing in Baganator's settings is changed for this.
- You can pick another source with the Junk detection setting on the General tab of Baganator's settings. Baganator then leaves that choice alone, and its own coin shows again.
- Another addon that offers a junk source and loads before JunkMark can be selected in its place the first time you log in with both; EnhanceQoL does this. `/jm check` says when Baganator follows another source. Pick JunkMark in that same setting once and Baganator keeps it.
- OneForAll, while its Sell junk is on, adds its own junk list to the answer of every junk source, JunkMark's included. An item on that list is in Baganator's junk category whatever JunkMark says, and has no coin there while Baganator follows JunkMark. `/jm check` says when this applies.

## Keybindings

Two bindings are listed under Options > Keybindings > AddOns:

- **Cycle mark on hovered item** sets a key of your own for marking. Space keeps working alongside it.
- **Process next queued item** disenchants the next item in the queue, so you can work through it with one key.

## Chat Commands

`/junkmark` works in place of `/jm`.

```bash
# Display a list of commands.
/jm

# List the marked items in your bags.
/jm list

# Sell junk. Requires an open vendor.
/jm sell

# Sell junk, including items queued for a profession.
/jm sell all

# Toggle selling automatically when a vendor opens. Off by default.
/jm auto

# Show or set what counts as junk: only what you mark (manual, the default),
# or gray items a vendor buys as well (auto).
/jm mode
/jm mode auto
/jm mode manual

# Show your professions, their abilities, and how junk is routed.
/jm professions

# Show which corner of an item the mark icon sits in, or set it:
# topleft, topright, bottomleft, bottomright. Bottom left by default.
/jm corner
/jm corner topright

# Forget which items the game refused to disenchant, so they can be queued again.
/jm forget

# Show which bag windows JunkMark is following, which other junk sellers it found,
# and what it did about each.
/jm check

# Write what the game reports about each junk-marked item into the saved data,
# to attach to a bug report. It is on disk after a /reload.
/jm debug

# Remove every mark, favorites included.
/jm clear
```

## Known Limitations

- **Stacks.** Looting more into a marked stack keeps the mark. Splitting a marked stack leaves the new stack unmarked. Dragging a marked stack onto an unmarked one loses the mark; the other way round keeps it.
- **Bank.** A junk mark is dropped if the item is not in your bags when you open a vendor. Favorites are kept, wherever the item is. A favorite mark is only removed for an item you no longer have at all, and that is checked when you open your bank, the one time everything you hold can be seen.
- **Disenchant's spell ID** is assumed to be `13262`. If an enchanter never sees the queue, run `/jm professions`: it lists the real IDs and warns about a mismatch.
- **English only.** There are no translations yet.

## Development

`JunkMark.lua` holds the addon itself. `OtherAddons.lua` holds the guards and warnings for other junk sellers and the Baganator junk source. `Bindings.xml` declares the two key bindings, and `JunkMark.toc` is the manifest.

The source, tests included, is on GitHub at <https://github.com/CannonBowl/JunkMark>; the CurseForge download leaves the tests out. Run the logic tests from a clone:

```bash
lua tests/mock_test.lua
```

The tests load the files `JunkMark.toc` lists. They run outside the game against a fake of the WoW API, and of the few calls JunkMark makes into other addons. A pass shows the addon's logic is self-consistent, not that it works in the client: the fake accepts any method name, and it encodes assumptions about how the real API and the other addons behave. The game runs Lua 5.1.

To guard another junk seller, add a function to `OtherAddons.lua` that wraps the one function that addon asks before selling an item.

### For other addons

JunkMark exposes a small global table, `JunkMarkAPI` (`version = 1`). Bags and slots are the game's own numbers.

| Call | Returns |
| --- | --- |
| `JunkMarkAPI.GetMark(bag, slot)` | `"junk"`, `"favorite"`, or `nil`. Junk includes automatic junk |
| `JunkMarkAPI.IsJunk(bag, slot)` | boolean |
| `JunkMarkAPI.IsFavorite(bag, slot)` | boolean |
| `JunkMarkAPI.IsItemFavorite(itemID)` | whether any copy in the bags is a favorite |
| `JunkMarkAPI.OnChanged(func)` | nothing; `func` is called whenever a mark changes |

To add another ability that is cast on a bag item and uses it up, add an entry to the `ACTIONS` table near the top of `JunkMark.lua`: a spell ID and a rule for which items qualify.

Blizzard's own interface code for this client is mirrored in the `forever` branch of [Gethe/wow-ui-source](https://github.com/Gethe/wow-ui-source/tree/forever), and is the best reference for what the API actually does.

## Feedback & Issues

To report a bug or suggest a change, open an issue on GitHub, <https://github.com/CannonBowl/JunkMark/issues>, or leave a comment on JunkMark's CurseForge page.

A bug report is most useful with JunkMark's saved data attached:

1. Run `/jm debug` on the character that has the problem, then `/reload` (or log out) so the game writes it to disk.
2. Attach this file, for that character:

   ```
   World of Warcraft/_forever_/WTF/Account/<account>/<realm>/<character>/SavedVariables/JunkMark.lua
   ```

It holds your marks, what the game reported about each junk-marked item, and a short trace of recent clicks, key presses and sales. It holds no account or character names, but the folder names in its path do, so attach the file rather than a screenshot of the folder.
Also say which bag addon and which other junk addons you use, or paste what `/jm check` prints.

## Legal

JunkMark is released under the MIT License. Please see the [LICENSE](LICENSE) file.
