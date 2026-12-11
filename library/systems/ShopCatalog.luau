--!strict
-- Server-defined fixed-price exchange. Inject a private ResourceLedger instance.
-- No real-money purchases, persistence, client-supplied prices or stock tracking.
local S = {}
type Offer = {currency: string, item: string, buy: number, sell: number}
local function idValid(s: any): boolean
	return type(s) == "string" and #s >= 1 and #s <= 64 and string.match(s, "^[%w_%-]+$") ~= nil
end
local function integer(n: any, lo: number, hi: number): boolean
	return type(n) == "number" and n % 1 == 0 and n >= lo and n <= hi
end
function S.new(offers: {[string]: Offer})
	local catalog: {[string]: Offer} = {}
	local count = 0
	local pairsSeen: {[string]: boolean} = {}
	for id, offer in offers do
		count += 1
		assert(count <= 128 and idValid(id), "offer id")
		assert(type(offer) == "table" and idValid(offer.currency) and idValid(offer.item)
			and offer.currency ~= offer.item, "offer resources")
		assert(integer(offer.buy, 1, 1000000) and integer(offer.sell, 0, offer.buy), "offer price")
		-- Avoid duplicate same-resource offers with conflicting prices.
		local key = offer.currency .. ":" .. offer.item
		assert(not pairsSeen[key], "duplicate resource pair")
		pairsSeen[key] = true
		catalog[id] = {currency = offer.currency, item = offer.item, buy = offer.buy, sell = offer.sell}
	end
	local shop = {}
	function shop.quote(id: string, side: string, quantity: number): (number?, string)
		if type(id) ~= "string" or not integer(quantity, 1, 100) then return nil, "invalid" end
		local offer = catalog[id]
		if not offer then return nil, "unknown" end
		if side == "buy" then return offer.buy * quantity, "ok" end
		if side == "sell" and offer.sell > 0 then return offer.sell * quantity, "ok" end
		return nil, "unavailable"
	end
	function shop.exchange(ledger: any, id: string, side: string, quantity: number): (boolean, string)
		local cost, reason = shop.quote(id, side, quantity)
		if cost == nil then return false, reason end
		local offer = catalog[id]
		local sign = if side == "buy" then 1 else -1
		-- ResourceLedger applies both changes or neither; no yielding.
		return ledger.apply({[offer.currency] = -sign * cost, [offer.item] = sign * quantity})
	end
	return shop
end
return S
