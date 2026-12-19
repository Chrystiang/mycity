furnitureCodec = {
	alphabet = '0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_-',
	offset = 1000,
	slotSeparator = '|',
}

furnitureCodec.lookup = {}
for i = 1, #furnitureCodec.alphabet do
	furnitureCodec.lookup[furnitureCodec.alphabet:sub(i, i)] = i - 1
end

furnitureCodec.encodeNumber = function(value)
	local alphabet = furnitureCodec.alphabet
	value = floor(value)
	if value < 0 then value = 0 end
	if value > 4095 then value = 4095 end
	local high = floor(value / 64)
	local low = value % 64
	return alphabet:sub(high + 1, high + 1) .. alphabet:sub(low + 1, low + 1)
end

furnitureCodec.decodeNumber = function(text, position)
	local lookup = furnitureCodec.lookup
	local high = lookup[text:sub(position, position)]
	local low = lookup[text:sub(position + 1, position + 1)]
	if not high or not low then return nil end
	return high * 64 + low
end

furnitureCodec.encodeSlot = function(slot, limit)
	local parts = {}
	local offset = furnitureCodec.offset
	for _, furniture in next, slot do
		if furniture then
			if #parts >= limit then break end
			local typeCode = furniture.type * 2 + (furniture.mirrored and 1 or 0)
			parts[#parts+1] = furnitureCodec.encodeNumber(typeCode)
				.. furnitureCodec.encodeNumber(furniture.x + offset)
				.. furnitureCodec.encodeNumber(furniture.y + offset)
		end
	end
	return table_concat(parts)
end

furnitureCodec.encode = function(placed, limit)
	local slots = {}
	for slotId = 1, 3 do
		slots[slotId] = furnitureCodec.encodeSlot(placed[slotId] or {}, limit or maxPlacedFurnitures)
	end
	return table_concat(slots, furnitureCodec.slotSeparator)
end

furnitureCodec.decode = function(text)
	local slots = {}
	local offset = furnitureCodec.offset
	local slotId = 0
	for slotText in (text .. furnitureCodec.slotSeparator):gmatch('([^|]*)|') do
		slotId = slotId + 1
		local slot = {}
		for position = 1, #slotText - 5, 6 do
			local typeCode = furnitureCodec.decodeNumber(slotText, position)
			local x = furnitureCodec.decodeNumber(slotText, position + 2)
			local y = furnitureCodec.decodeNumber(slotText, position + 4)
			if typeCode and x and y then
				local furnitureType = floor(typeCode / 2)
				local mirrored = typeCode % 2 == 1
				slot[#slot+1] = {furnitureType * (mirrored and -1 or 1), x - offset, y - offset}
			end
		end
		slots[slotId] = slot
	end
	for slotId = slotId + 1, 3 do
		slots[slotId] = {}
	end
	return slots
end
