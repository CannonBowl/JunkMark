-- JunkMark: working with other addons that deal in junk.
--
-- JunkMark's own selling never touches a favorite, and its click blocker stops the
-- player selling one by hand. Neither stops another addon. This file deals with the
-- ones it knows, in one of three ways:
--
--   * Guarded. The addon asks one function of its own whether to sell an item, and
--     that function can be reached. JunkMark wraps it so it answers "no" for a
--     favorite, and otherwise answers as before. Nothing is written to that addon's
--     saved settings, and JunkMark's junk marks are not passed to it: JunkMark sells
--     its own junk. EnhanceQoL has no such function, and is guarded through the
--     exclusion list it reads instead, still without writing to it. OneForAll's Bags
--     full helper and its list of leftover quest items each ask one function for the
--     items they may destroy, and JunkMark takes the favorites out of those answers.
--   * Asked. The addon cannot be stopped, but it will say whether it counts an item
--     as junk. JunkMark asks about each new favorite and warns if the answer is yes.
--     For OneForAll's Sell junk the answer is read from its saved junk list, which
--     is there whatever its folder is called.
--   * Warned about. The addon sells every gray item through code that cannot be
--     reached or asked. JunkMark says so when a gray item is made a favorite.
--
-- The game's own Sell All Junk button is not in any of these lists: since 0.9.0
-- JunkMark.lua takes that button over, so a click runs JunkMark's sale. Addons that
-- call the game's sell-all-junk function themselves are still only warned about.
--
-- Last in the file, JunkMark offers itself to Baganator as a source of what is junk.
--
-- /jm check reports what was found. Each addon was read at the version named with
-- it; everything touched is checked for first, so a version that has moved things is
-- skipped rather than raising errors. The guards have not each been checked in the game.

local _, ns = ...;

local guarded = {}; -- one /jm check line for each addon whose test was wrapped

-- Replaces owner[method] with a function that is handed the original first.
-- Returns whether there was such a method to replace.
local function Wrap(owner, method, replacement)
	if type(owner) ~= "table" or type(owner[method]) ~= "function" then
		return false;
	end
	local original = owner[method];
	owner[method] = function(...)
		return replacement(original, ...);
	end;
	return true;
end

-- Addons built on the Ace libraries keep their table private, but can be looked up
-- by name.
local function GetAceAddon(name)
	local ace = LibStub and LibStub("AceAddon-3.0", true);
	return ace and ace:GetAddon(name, true) or nil;
end

local function IsAddOnLoaded(name)
	return C_AddOns ~= nil and C_AddOns.IsAddOnLoaded ~= nil and C_AddOns.IsAddOnLoaded(name) == true;
end

local function IsFavoriteSlot(bag, slot)
	return bag ~= nil and slot ~= nil and ns.GetSlotMarkKind(bag, slot) == ns.KIND_FAVORITE;
end

--------------------------------------------------------------------------------
-- Guarded
--------------------------------------------------------------------------------

-- EllesmereUI, read at 9.8.9. Its Bags module marks junk by item ID, account-wide,
-- and counts unmarked gray items as junk too. Its Sell Junk button, its automatic
-- selling while the Junk Marker is on, and the marked items in its Junk Items window
-- all ask EUI_CategoryManager:IsJunk(itemID, quality). That call carries no bag slot,
-- so the guard works by item ID: no copy is junk while one copy is a favorite.
local function GuardEllesmere()
	if Wrap(EUI_CategoryManager, "IsJunk", function(original, self, itemID, ...)
		if ns.IsItemIDFavorite(itemID) then
			return false;
		end
		return original(self, itemID, ...);
	end) then
		-- Its Junk Items window lists by quality first, without asking IsJunk, so a
		-- gray favorite can still appear there. That window deletes only on a Ctrl-click.
		guarded[#guarded + 1] = "EllesmereUI's junk marker: guarded. Its Sell Junk button and automatic selling skip an item while a copy of it is a favorite. Its Junk Items window can still list a gray favorite.";
	end
end

-- RestedXP Guides, read at 4.11.36. Its inventory manager treats gray items, and
-- items the player marks, as junk. With its options on it sells them at a vendor and
-- deletes the cheapest when the bags are full. Both ask
-- inventoryManager:IsJunk(id, bag, slot).
local function GuardRestedXP()
	local rxp = GetAceAddon("RXPGuides");
	if Wrap(rxp and rxp.inventoryManager, "IsJunk", function(original, self, id, bag, slot, ...)
		if bag and slot then
			if IsFavoriteSlot(bag, slot) then
				return false;
			end
		elseif ns.IsItemIDFavorite(id) then
			return false;
		end
		return original(self, id, bag, slot, ...);
	end) then
		guarded[#guarded + 1] = "RestedXP's inventory manager: guarded. It will not sell or delete a favorite.";
	end
end

-- Scrap, read at 12.1.10. Selling and destroying both walk Scrap:IterateJunk, which
-- asks Scrap:IsJunk(id, bag, slot) for each slot. Calls without a slot are Scrap's own
-- list editing and are left alone.
local function GuardScrap()
	if Wrap(Scrap, "IsJunk", function(original, self, id, bag, slot, ...)
		if IsFavoriteSlot(bag, slot) then
			return false;
		end
		return original(self, id, bag, slot, ...);
	end) then
		guarded[#guarded + 1] = "Scrap: guarded. It will not sell or destroy a favorite.";
	end
end

-- BetterBags, read at the development version of 2026-11-18. Every sale it makes goes
-- through its Seller module, which asks Seller:StillThere(data, forSale) just before
-- sending each item and skips the item when the answer is nil.
local function GuardBetterBags()
	local addon = GetAceAddon("BetterBags");
	local seller = type(addon) == "table" and type(addon.GetModule) == "function" and addon:GetModule("Seller", true) or nil;
	if Wrap(seller, "StillThere", function(original, self, data, forSale, ...)
		if forSale and type(data) == "table" and IsFavoriteSlot(data.bagid or data.bag, data.slotid or data.slot) then
			return nil;
		end
		return original(self, data, forSale, ...);
	end) then
		guarded[#guarded + 1] = "BetterBags' selling: guarded. It will not sell a favorite.";
	end
end

-- SellJunk. Two versions are about. One asks SellJunk:CheckItemIsJunk(link, bag, slot)
-- (as Baganator 864 calls it). The other, read in the Beast-Masters copy of
-- 2026-11-08, sells an item when it is gray and not an exception, or not gray and an
-- exception, and asks SellJunk:isException(item) with the item's container info. That
-- carries no bag slot, so there the guard works by item ID, and answers whichever way
-- keeps the item: a gray favorite is an exception, another favorite is not.
local function GuardSellJunk()
	local done = Wrap(SellJunk, "CheckItemIsJunk", function(original, self, link, bag, slot, ...)
		if IsFavoriteSlot(bag, slot) then
			return false;
		end
		return original(self, link, bag, slot, ...);
	end);
	done = Wrap(SellJunk, "isException", function(original, self, item, ...)
		if type(item) == "table" and ns.IsItemIDFavorite(item.itemID) then
			return item.quality == Enum.ItemQuality.Poor;
		end
		return original(self, item, ...);
	end) or done;
	if done then
		guarded[#guarded + 1] = "SellJunk: guarded. It will not sell or destroy a favorite.";
	end
end

-- EnhanceQoL, read at 13.23.0. Its Vendor module can sell by rules (a quality, an item
-- level, a list of item IDs), delete from a destroy queue, and delete the cheapest gray
-- stack from a button under the loot window; its Bags module can sell a whole
-- category. All of that is in local functions, so there is nothing to wrap. What every
-- one of them does do, both when it picks items and again just before it acts on each,
-- is skip an item whose ID is in the player's exclusion list,
-- EnhanceQoL.db.vendorExcludeSellList (EnhanceQoLVendor.lua: lookupItems, sellItems,
-- the destroy button's click; AutoJunk.lua: GetCandidate; EnhanceQoLBags/BagsCore.lua).
--
-- So the guard is on that list: it is given a metatable whose lookup answers for an
-- item ID that is not in the list but has a favorite copy in the bags. Nothing is put
-- in the list, so nothing reaches EnhanceQoL's saved settings, its list editor shows
-- only what the player added, and the answer stops when the favorite does. It works by
-- item ID: no copy is sold or deleted while one copy is a favorite.
--
-- EnhanceQoL can replace the list with another table (a profile change or import), so
-- the guard is put back whenever the bags change, a vendor opens or a mark changes. A
-- list that already has a metatable is left alone and reported as not guarded.
local ENHANCEQOL_ANSWER = "JunkMark favorite"; -- entries in that list are item names

local enhanceQoLGuard = { __index = function(_, itemID)
	if ns.IsItemIDFavorite(itemID) then
		return ENHANCEQOL_ANSWER;
	end
	return nil;
end };

-- "guarded" when the guard is on EnhanceQoL's current list, "open" when EnhanceQoL is
-- there and it is not, nil when there is no EnhanceQoL.
local function GuardEnhanceQoL()
	local settings = type(EnhanceQoL) == "table" and EnhanceQoL.db;
	if type(settings) ~= "table" then
		return nil;
	end
	local list = settings.vendorExcludeSellList;
	if type(list) ~= "table" then
		return "open";
	end
	local current = getmetatable(list);
	if current == nil then
		setmetatable(list, enhanceQoLGuard);
	elseif current ~= enhanceQoLGuard then
		return "open";
	end
	return "guarded";
end

-- OneForAll, read at 6.2.17, 6.3.0 and 6.17.0 (Data.lua, QoL.lua). It publishes its whole
-- table as a global named after its folder (Data.lua: _G[ADDON] = FLT), so as installed
-- it is OneForAll, with its Quality of Life functions in OneForAll.QoL. Its saved
-- settings are OneForAllDB.qol for the account and OneForAllCharDB for the character,
-- whatever the folder is called.
--
-- Its Bags full helper offers to destroy the cheapest item in the bags when loot does
-- not fit. It gets the items it may offer from QoL.FindCandidates(), called through
-- that table each time the helper is shown or refreshed, as a list of
-- { bag, slot, link, id, ... }, cheapest first. JunkMark wraps that function and takes
-- the favorites out of its answer, by slot, so another copy of the same item can still
-- be offered.
--
-- The one other thing in it that deletes is "Leftover quest items" in its settings
-- (since 6.5.0): a list of quest items whose quests are done, deleted when the player
-- clicks one or clears the list. The list and the deleting both ask
-- QoL.LeftoverQuestItems(), through that table, for { [item ID] = { count, slots =
-- { { bag, slot }, ... } } }, so JunkMark takes the favorites out of that answer too.
--
-- One limit: the helper's Destroy button acts on the item it is already showing and
-- does not ask again, so an item made a favorite while the helper shows it stays on
-- the helper until it next refreshes.
--
-- Where there is no such function to wrap (a copy in a renamed folder has another
-- global name; a later version may move things), the helper is guarded through the
-- player's "never suggest" list instead, OneForAllDB.qol.bagsNever, which
-- FindCandidates leaves out by item ID. That is the EnhanceQoL method: a metatable
-- answers for an item ID that is not in the list but has a favorite copy in the bags,
-- and nothing is put in the list. It is the weaker guard. It works by item ID, and
-- OneForAll only makes the list the first time the helper opens or its settings show
-- it, so until then there is nothing to hold it; JunkMark does not make the list.
-- OneForAll swaps the list for another table when the player clears it or changes
-- profile, so that guard is put back at the same moments as EnhanceQoL's.
--
-- Its Sell junk is another matter, and is further down with the sellers that can only
-- be warned about. It is one local function (sellJunk), run by OneForAll's own event
-- handler as a vendor opens, that sells every gray item and every item on the player's
-- junk list and asks nothing about any one item. The table gives no way into it.

local oneForAllWrapped = false; -- whether FindCandidates was there to wrap

local function GuardOneForAllHelper()
	local qol = type(OneForAll) == "table" and OneForAll.QoL;
	oneForAllWrapped = Wrap(qol, "FindCandidates", function(original, ...)
		local list = original(...);
		if type(list) ~= "table" then
			return list;
		end
		for index = #list, 1, -1 do
			local candidate = list[index];
			if type(candidate) == "table" and IsFavoriteSlot(candidate.bag, candidate.slot) then
				table.remove(list, index);
			end
		end
		return list;
	end);
	if oneForAllWrapped then
		guarded[#guarded + 1] = "OneForAll's Bags full helper: guarded. It never offers to destroy a favorite.";
	end
end

local function GuardOneForAllLeftovers()
	local qol = type(OneForAll) == "table" and OneForAll.QoL;
	if Wrap(qol, "LeftoverQuestItems", function(original, ...)
		local items = original(...);
		if type(items) ~= "table" then
			return items;
		end
		for itemID, entry in pairs(items) do
			local slots = type(entry) == "table" and entry.slots;
			if type(slots) == "table" then
				for index = #slots, 1, -1 do
					local bag, slot = slots[index][1], slots[index][2];
					if IsFavoriteSlot(bag, slot) then
						table.remove(slots, index);
						-- The count is what its list shows, so it has to match what is left.
						local info = C_Container.GetContainerItemInfo(bag, slot);
						entry.count = (entry.count or 0) - (info and info.stackCount or 1);
					end
				end
				if #slots == 0 then
					items[itemID] = nil;
				end
			end
		end
		return items;
	end) then
		guarded[#guarded + 1] = "OneForAll's leftover quest items: guarded. A favorite is not on that list, so it is not deleted with the rest.";
	end
end

-- OneForAll's Quality of Life settings, or nil when it is not there.
local function GetOneForAllSettings()
	if type(OneForAllDB) ~= "table" or type(OneForAllDB.qol) ~= "table" then
		return nil;
	end
	return OneForAllDB.qol;
end

-- OneForAll reads its switches as true or not, whatever they hold.
local function OneForAllSellsJunk()
	local settings = GetOneForAllSettings();
	return settings ~= nil and settings.sellJunk and true or false;
end

local oneForAllGuard = { __index = function(_, itemID)
	if ns.IsItemIDFavorite(itemID) then
		return true;
	end
	return nil;
end };

-- The guard through the list, for when FindCandidates was not there to wrap. "guarded"
-- when the guard is on OneForAll's current list, "waiting" when OneForAll has not made
-- the list yet, "open" when something else holds it, nil when there is no OneForAll or
-- the helper is already guarded where it picks its items.
local function GuardOneForAllList()
	local settings = GetOneForAllSettings();
	if not settings or oneForAllWrapped then
		return nil;
	end
	local list = settings.bagsNever;
	if type(list) ~= "table" then
		return "waiting";
	end
	local current = getmetatable(list);
	if current == nil then
		setmetatable(list, oneForAllGuard);
	elseif current ~= oneForAllGuard then
		return "open";
	end
	return "guarded";
end

--------------------------------------------------------------------------------
-- Asked: addons that cannot be stopped but will say what they count as junk
--------------------------------------------------------------------------------

local RULE_SELLERS = {
	{
		-- Read at 6.2.17 to 6.17.0. The list its Sell junk sells from is read from
		-- the saved data: item IDs in OneForAllCharDB.junkList, put there with its junk
		-- list key. (Its QoL.IsJunk says the same, but only where its table can be
		-- found.) The list is only sold from, and only shown, while Sell junk is on.
		name = "OneForAll's junk list",
		advice = "Take the item off that list: click it in your bags with OneForAll's junk list key, which is Alt + right-click unless you changed it.",
		IsPresent = OneForAllSellsJunk,
		CountsAsJunk = function(bag, slot)
			local list = type(OneForAllCharDB) == "table" and OneForAllCharDB.junkList;
			local info = C_Container.GetContainerItemInfo(bag, slot);
			return type(list) == "table" and info ~= nil and info.itemID ~= nil and list[info.itemID] and true or false;
		end,
	},
	{
		-- Read at 3.5.1. Its seller is private; DejunkApi is its public table.
		name = "Dejunk",
		advice = "Add the item to Dejunk's exclusions.",
		IsPresent = function()
			return type(DejunkApi) == "table" and type(DejunkApi.IsJunk) == "function";
		end,
		CountsAsJunk = function(bag, slot)
			return DejunkApi:IsJunk(bag, slot) == true;
		end,
	},
	{
		-- Read at 6.14.0. Vendor.EvaluateItem returns 0 for an item it will leave alone.
		name = "Vendor",
		advice = "Add the item to Vendor's Keep list.",
		IsPresent = function()
			return type(Vendor) == "table" and type(Vendor.EvaluateItem) == "function";
		end,
		CountsAsJunk = function(bag, slot)
			return (Vendor.EvaluateItem(bag, slot) or 0) ~= 0;
		end,
	},
};

-- Protected, because the answer comes from another addon's code.
local function CountsAsJunk(seller, bag, slot)
	local ok, result = pcall(seller.CountsAsJunk, bag, slot);
	return ok and result == true;
end

--------------------------------------------------------------------------------
-- Warned about: sellers of every gray item
--------------------------------------------------------------------------------

local GRAY_SELLERS = {
	{
		-- Read at version 1.60.32. Its selling loop is a local function.
		name = "Leatrix Plus",
		advice = "Turn off \"Sell junk automatically\" in Leatrix Plus, or add the item to its exclusions.",
		IsActive = function()
			return type(LeaPlusDB) == "table" and LeaPlusDB["AutoSellJunk"] == "On";
		end,
	},
	{
		-- Read at version 9.8.9. With its Bags module's Junk Marker on, automatic
		-- selling goes through the junk test guarded above. Otherwise it calls the
		-- game's own "sell all junk".
		name = "EllesmereUI's Auto Sell Junk",
		advice = "Turn off Auto Sell Junk in EllesmereUI's Quality of Life options, or turn on the Junk Icon in its Bags options so that it sells through its junk marker, which JunkMark guards.",
		IsActive = function()
			if type(EllesmereUIDB) ~= "table" or EllesmereUIDB.autoSellJunk == false or not IsAddOnLoaded("EllesmereUIQoL") then
				return false;
			end
			local bags, manager = EUI_Bags, EUI_CategoryManager;
			local throughMarker = type(bags) == "table" and bags.SellJunk ~= nil
				and type(manager) == "table" and type(manager.IsJunkMarkerEnabled) == "function"
				and manager:IsJunkMarkerEnabled();
			return not throughMarker;
		end,
	},
	{
		-- Read at version 13.23.0. With this setting on it calls the game's own "sell
		-- all junk" as a vendor opens (EnhanceQoLVendor.lua, MERCHANT_SHOW), which asks
		-- no addon and so is out of reach of the guard above.
		name = "EnhanceQoL's \"Automatically sell all junk items\"",
		advice = "Turn that setting off in EnhanceQoL's Vendor options. Its selling by quality, which JunkMark guards, can sell gray items instead.",
		IsActive = function()
			local settings = type(EnhanceQoL) == "table" and EnhanceQoL.db;
			return type(settings) == "table" and settings.sellAllJunk == true and IsAddOnLoaded("EnhanceQoLVendor");
		end,
	},
	{
		-- Read in Cartas's copy of 2026-11-09. Its table is private. It sells gray
		-- items unless that is switched off or the item is unmarked in Peddler.
		name = "Peddler",
		advice = "Unmark the item in Peddler, or turn off its automatic selling of gray items.",
		IsActive = function()
			return IsAddOnLoaded("Peddler") and AutoSellGreyItems ~= false;
		end,
	},
	{
		-- Read at 6.2.17 to 6.17.0. With its "Sell junk" switch on it sells every gray item as a
		-- vendor opens (QoL.lua, sellJunk, on MERCHANT_SHOW), unless Shift is held.
		name = "OneForAll's Sell junk",
		advice = "Turn off Sell junk in OneForAll's Quality of Life options, or hold Shift as you open a vendor, which makes it skip that visit.",
		IsActive = OneForAllSellsJunk,
	},
};

local warned = {}; -- gray seller name -> true once warned about this session

local function OnFavorited(bag, slot, info)
	for _, seller in ipairs(RULE_SELLERS) do
		if seller.IsPresent() and CountsAsJunk(seller, bag, slot) then
			ns.Print(string.format("|cffff4040%s counts this item as junk, and JunkMark cannot stop it selling or destroying it.|r %s", seller.name, seller.advice));
		end
	end

	-- A gray item with a vendor price is the only kind the gray sellers take.
	if not info or info.quality ~= Enum.ItemQuality.Poor or info.hasNoValue then
		return;
	end
	for _, seller in ipairs(GRAY_SELLERS) do
		if not warned[seller.name] and seller.IsActive() then
			warned[seller.name] = true;
			ns.Print(string.format("|cffff4040%s sells every gray item, and JunkMark cannot stop it.|r This favorite is not safe from it. %s", seller.name, seller.advice));
		end
	end
end

--------------------------------------------------------------------------------
-- Baganator's junk source (read at version 864, checked against 865)
--
-- Baganator lets another addon say which items are junk. Its junk category, its
-- "junk" search word, its sort order and its own junk coin then follow that addon.
-- JunkMark's answer is exactly what JunkMark itself counts as junk: what the player
-- marked, plus gray items when junk is automatic (/jm mode), and never a favorite or
-- an item set to not junk. So there is one idea of junk, JunkMark's, and Baganator's
-- own gray-item rule no longer runs beside it. (0.7.0 answered "junk" for every
-- unmarked gray whatever the mode, which the player could not clear.)
--
-- Registering makes JunkMark Baganator's junk source unless the player has picked
-- another: Baganator itself switches its "Junk detection" setting (General tab of its
-- settings; API/Main.lua, AutoSet) to a newly registered source when the current
-- choice is not a registered one, and its default is not.
--
-- JunkMark still draws its own marks in Baganator's window, the same way as in any
-- other bag addon. Baganator's own junk coin would then sit on the same items and say
-- the same thing, so while JunkMark is the source that coin is made invisible
-- (ns.HidesJunkCoin, used by JunkMark.lua): one coin for junk, JunkMark's. A junk
-- source cannot ask Baganator not to draw the coin, which is the player's "Icon
-- Corners" setting there, and JunkMark does not write to that setting. If the player
-- picks another junk source in Baganator, its coin shows again.
--------------------------------------------------------------------------------

local BAGANATOR_ID = "junkmark";
local baganator; -- Baganator.API once registered

local function OfferJunkToBaganator()
	local api = Baganator and Baganator.API;
	if type(api) ~= "table" or type(api.RegisterJunkPlugin) ~= "function" or type(api.RequestItemButtonsRefresh) ~= "function" then
		return;
	end
	baganator = api;
	api.RegisterJunkPlugin("JunkMark", BAGANATOR_ID, function(bag, slot)
		return ns.GetSlotMarkKind(bag, slot) == ns.KIND_JUNK;
	end);
	ns.On("changed", function()
		api.RequestItemButtonsRefresh();
	end);
end

-- Whether another addon's own junk coin on this item button only repeats JunkMark's
-- verdict, and so should not be seen. True for a Baganator item button (they carry a
-- BGR table, ItemViewCommon/ItemButton.lua) while JunkMark is Baganator's junk source.
function ns.HidesJunkCoin(button)
	if not baganator or type(button.BGR) ~= "table" then
		return false;
	end
	return baganator.IsJunkPluginActive == nil or baganator.IsJunkPluginActive(BAGANATOR_ID) == true;
end

--------------------------------------------------------------------------------

ns.On("login", function()
	GuardEllesmere();
	GuardRestedXP();
	GuardScrap();
	GuardBetterBags();
	GuardSellJunk();
	GuardEnhanceQoL();
	GuardOneForAllHelper();
	GuardOneForAllLeftovers();
	GuardOneForAllList();
	OfferJunkToBaganator();
end);

ns.On("favorited", OnFavorited);
ns.On("changed", GuardEnhanceQoL);
ns.On("vendor", GuardEnhanceQoL);
ns.On("bags", GuardEnhanceQoL);
ns.On("changed", GuardOneForAllList);
ns.On("vendor", GuardOneForAllList);
ns.On("bags", GuardOneForAllList);

ns.checks[#ns.checks + 1] = function(lines)
	if baganator then
		if baganator.IsJunkPluginActive and not baganator.IsJunkPluginActive(BAGANATOR_ID) then
			lines[#lines + 1] = "Baganator: its junk coin, search and junk category follow another junk source, not JunkMark. That is the Junk detection setting on the General tab of Baganator's settings. An addon that loads before JunkMark can take it at login (EnhanceQoL does, the first time); pick JunkMark there once and Baganator keeps it.";
		else
			lines[#lines + 1] = "Baganator: its junk category, search, sort and junk coin follow JunkMark, whichever way /jm mode is set. Baganator's own junk coin is hidden while that is so, since JunkMark's mark already says it.";
		end
		-- Read in OneForAll 6.2.17, 6.3.0 and 6.17.0 (QoL.lua): as it loads it wraps Baganator's
		-- RegisterJunkPlugin, so the answer of every junk source registered after that,
		-- JunkMark's at login among them, is "junk" for an item on OneForAll's list.
		if OneForAllSellsJunk() then
			lines[#lines + 1] = "Baganator: while its Sell junk is on, OneForAll adds its junk list to what every junk source tells Baganator, JunkMark's included. An item on that list is in Baganator's junk category whatever JunkMark says, and has no coin there while Baganator follows JunkMark.";
		end
	end

	local found = #guarded;
	for _, line in ipairs(guarded) do
		lines[#lines + 1] = line;
	end
	-- Asked afresh each time, since EnhanceQoL can swap its list during a session.
	local enhanceQoL = GuardEnhanceQoL();
	if enhanceQoL == "guarded" then
		found = found + 1;
		lines[#lines + 1] = "EnhanceQoL's Vendor and Bags selling: guarded. Its selling by rules and by category, its destroy queue and its loot-window delete button skip an item while a copy of it is a favorite.";
	elseif enhanceQoL == "open" then
		found = found + 1;
		lines[#lines + 1] = "|cffff4040EnhanceQoL|r is not guarded: its exclusion list was not there to hold the guard, or was already held by something else. Its selling and deleting would not spare a favorite.";
	end
	-- Asked afresh as well: OneForAll swaps its list on a clear or a profile change.
	-- Nothing comes back when the helper was guarded at login, which has its line above.
	local oneForAll = GuardOneForAllList();
	if oneForAll == "guarded" then
		found = found + 1;
		lines[#lines + 1] = "OneForAll's Bags full helper: guarded through its \"never suggest\" list. It does not offer to destroy an item while a copy of it is a favorite.";
	elseif oneForAll == "open" then
		found = found + 1;
		lines[#lines + 1] = "|cffff4040OneForAll's Bags full helper|r is not guarded: its \"never suggest\" list was already held by something else. It may offer to destroy a favorite.";
	elseif oneForAll == "waiting" and GetOneForAllSettings().bagsFull then
		-- With the helper switched off there is nothing to guard against yet.
		found = found + 1;
		lines[#lines + 1] = "|cffff4040OneForAll's Bags full helper|r is not guarded yet: OneForAll has not made its \"never suggest\" list, which holds the guard, and JunkMark writes nothing to OneForAll's settings. The first time the helper opens it may offer a favorite. From the next change to your bags after that, it is guarded.";
	end
	for _, seller in ipairs(RULE_SELLERS) do
		if seller.IsPresent() then
			found = found + 1;
			local count = 0;
			ns.ForEachFavorite(function(bag, slot)
				if CountsAsJunk(seller, bag, slot) then
					count = count + 1;
				end
			end);
			if count > 0 then
				lines[#lines + 1] = string.format("|cffff4040%s|r cannot be guarded, and counts %d of your favorites as junk right now. %s", seller.name, count, seller.advice);
			else
				lines[#lines + 1] = string.format("%s: cannot be guarded, but counts none of your favorites as junk right now.", seller.name);
			end
		end
	end
	for _, seller in ipairs(GRAY_SELLERS) do
		if seller.IsActive() then
			found = found + 1;
			lines[#lines + 1] = string.format("|cffff4040%s|r sells every gray item, favorites included, and JunkMark cannot stop it. %s", seller.name, seller.advice);
		end
	end
	if found == 0 then
		lines[#lines + 1] = "Sellers: no other addon that sells junk was found.";
	end
end;
