local circleSlices = {
	[ 1] = '174558f6393.png',
	[ 2] = '1745588b429.png',
	[ 3] = '17455904362.png',
	[ 4] = '17455876d27.png',
	[ 5] = '1745590f162.png',
	[ 6] = '17455847e27.png',
	[ 7] = '1745591a12a.png',
	[ 8] = '1745581e99b.png',
	[ 9] = '174559244ca.png',
	[10] = '1745572fc55.png',
	[11] = '1745592d979.png',
	[12] = '174557c2791.png',
	[13] = '17455936450.png',
	[14] = '174557f051a.png',
}

local currentOrders = {
	images = {},
	playerImages = {},
	orders = {},
	index  = {},
	stopwatches = {},
}

local stopwatchFullImage = '174082ea765.png'

local function drawStopwatch(npc)
	local stopwatch = currentOrders.stopwatches[npc]
	if not stopwatch then return end
	if stopwatch.image then
		removeImage(stopwatch.image, false)
	end
	local row = currentOrders.index[npc] or 0
	local image = stopwatch.slice >= 14 and stopwatchFullImage or circleSlices[stopwatch.slice]
	stopwatch.image = image and addImage(image, "_1001", 16020, 1577 + row*40, nil, 1, 1, 0, 1, 0, 0, false) or nil
end

showDishOrders = function(target)
	if target then
		removeGroupImages(currentOrders.playerImages[target])
		currentOrders.playerImages[target] = {}
	else
		removeGroupImages(currentOrders.images)
		for player, list in next, currentOrders.playerImages do
			removeGroupImages(list)
		end
		currentOrders.playerImages = {}
	end

	local list = target and currentOrders.playerImages[target] or currentOrders.images
	local counter = 0
	for npc, order in next, currentOrders.orders do
		list[#list+1] = addImage(bagItems[order].png, "_1000", 15900, 1560+counter*40, target)
		showTextArea(4444441+counter, npc, target, 15940, 1575+counter*40, nil, nil, 1, 1, 0)
		if not target then
			currentOrders.index[npc] = counter
		end
		counter = counter + 1
	end
	if not target then
		for i = counter, counter + 2 do
			removeTextArea(4444441+i)
		end
		for npc in next, currentOrders.stopwatches do
			drawStopwatch(npc)
		end
	end
end

local function pickNextOrder()
	local candidates = {}
	for npc, place in next, gameNpcs.orders.canOrder do
		local placeData = places[place]
		local opened = placeData and placeData.opened or '-'
		if opened == '-' or checkGameHour(opened) then
			candidates[#candidates+1] = npc
		end
	end
	if #candidates == 0 then return nil end
	return candidates[random(#candidates)]
end

local function scheduleNextOrder()
	local nextOrder = pickNextOrder()
	if nextOrder then
		gameNpcs.setOrder(nextOrder)
	else
		addTimer(scheduleNextOrder, 30000, 1)
	end
end

gameNpcs.setOrder = function(npcName)
	local npc = gameNpcs.characters[npcName]
	if not npc then return scheduleNextOrder() end
	local type = npc.type
	local x = npc.x
	local y = npc.y
	local character = gameNpcs.orders
	local order = table_randomKey(recipes)
	local place = character.canOrder[npcName]
	local orderTime = random(60*2, 60*3)

	character.orderList[npcName] = {order = order, fulfilled = {}}
	character.canOrder[npcName] = nil
	currentOrders.orders[npcName] = order
	currentOrders.stopwatches[npcName] = {slice = 14}

	showDishOrders()

	local images = character.orderList[npcName].fulfilled
	for _, player in next, jobs['chef'].working do
		images[player] = {
			icons = {
				addImage('171c7ac4232.png', type.."1000", x, y-20, player),
				addImage(bagItems[order].png, type.."1000", x+25, y-20, player),
			},
			completed = false,
		}
	end

	local sliceDuration = floor(orderTime/14)
	local stopwatchTimer = addTimer(function()
		local stopwatch = currentOrders.stopwatches[npcName]
		if not stopwatch or stopwatch.slice <= 1 then return end
		stopwatch.slice = stopwatch.slice - 1
		drawStopwatch(npcName)
	end, sliceDuration * 1000, 13)

	addTimer(function()
		local orderData = character.orderList[npcName]
		if orderData then
			for player, k in next, orderData.fulfilled do
				if not k.completed then
					removeGroupImages(k.icons)
				end
			end
		end
		character.orderList[npcName] = nil
		character.canOrder[npcName] = place

		removeTimer(stopwatchTimer)
		local stopwatch = currentOrders.stopwatches[npcName]
		if stopwatch and stopwatch.image then
			removeImage(stopwatch.image)
		end
		currentOrders.stopwatches[npcName] = nil
		currentOrders.index[npcName] = nil
		currentOrders.orders[npcName] = nil

		showDishOrders()
		scheduleNextOrder()
	end, orderTime * 1000, 1)
end

gameNpcs.startNextOrder = scheduleNextOrder
