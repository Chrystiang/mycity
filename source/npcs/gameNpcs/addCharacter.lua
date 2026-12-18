gameNpcs.addCharacter = function(name, image, player, x, y, properties, ...)
	if not properties then properties = {} end
	local playerData = players[player]

	if properties.questNPC and playerData._npcsCallbacks.questNPCS[name] then return end
	local canClick = properties.interactive ~= "nil" and false or true 
	local canOrder = true 

	local npcID = playerData._npcsAdded

	local color = '6c99d6'
	if properties.job then
		color = jobs[properties.job].color 
		if properties.jobConfirm then
			if not properties.endEvent then
				properties.callback = function(player) job_invite(properties.job, player) end
			end
			addImage('17408124c64.png', "!30", x+38, y-5, player)
		end
	elseif properties.color then
		color = properties.color
	elseif properties.canRob then 
		color = 'FF69B4'
		canOrder = false
	elseif properties.questNPC then
		properties.lookAtPlayer = true
		color = 'b69efd'
		canOrder = false
		playerData._npcsCallbacks.questNPCS[name] = {id = npcID}
		local newName = name:gsub('%$', '')
		canClick = quest_checkIfCanTalk(playerData.questStep[1], playerData.questStep[2], newName)
		if gameNpcs.characters[newName] and not image then
			local v = gameNpcs.characters[newName]
			x = v.x 
			y = v.y 
			image = '171a497f4e2.png'
			for id, obj in next, playerData._npcsCallbacks.starting do 
				if obj.name == newName then
					playerData._npcsCallbacks.ending[npcID] = {callback = playerData._npcsCallbacks.starting[id].callback, name = name}
					break
				end
			end
		end
	end
	if properties.formatDialog then
		playerData._npcsCallbacks.formatDialog[name] = properties.formatDialog
	end

	local callback = 'npcDialog_talkWith_'..npcID..'_'..name..'_'..image
	if properties.callback then
		callback = 'npcDialog_talkWith_'..npcID..'_otherCallback'
		playerData._npcsCallbacks.starting[npcID] = {callback = properties.callback, name = name}
	elseif properties.endEvent then 
		playerData._npcsCallbacks.ending[npcID] = {callback = properties.endEvent, name = name}
	elseif properties.sellingItems then
		properties.lookAtPlayer = true
		callback = 'npcDialog_talkWith_'..npcID..'_otherCallback'
		playerData._npcsCallbacks.starting[npcID] = {callback = function(player) showNPCShop(player, name) end, name = name}
		addImage('174080a7702.png', "!30", x+38, y-5, player)
	elseif properties.questNPC then 
		callback = callback .. '_questDialog'
	end

	if not gameNpcs.characters[name] then 
		if canOrder then
			gameNpcs.orders.canOrder[name] = properties.place or 'town' 
		end

		gameNpcs.characters[name] = {visible = true, x = x, y = y, players = {}, runningImages = nil, image = image, callback = callback, color = color, place = properties.place}
		if properties.canRob then 
			gameNpcs.robbing[name] = {x = x+50, y = y+80, cooldown = properties.canRob.cooldown} 				
		end
		if properties.sellingItems then
			gameNpcs.selling[name] = true
		end

		imgsToLoad[#imgsToLoad+1] = image
	end 

	playerData._npcsCallbacks.clickArea[npcID] = {x + 50, y + 83, name}
	playerData._npcsCallbacks.talkTo[name:gsub('%$', '')] = callback

	gameNpcs.characters[name].players[player] = {id = npcID}
	if gameNpcs.characters[name].visible and players[player] then 
		if properties.look then
			gameNpcs.characters[name].players[player] = {id = npcID, properties = (...)} 

			local npcName = name:gsub('%$', '')
			local npcDef = {
				look = properties.look, 
				interactive = true, 
				x = x + 50,
				y = y + 83,
				lookLeft = properties.lookLeft,
				lookAtPlayer = properties.lookAtPlayer,
				title = properties.title,
				female = properties.female,
			}
			playerData._npcDefs[npcName] = npcDef
			addNPC(npcName, npcDef, player)
		else
			chatMessage("Falta descobrir o visual de <rose>"..name:gsub('%$', '').."</rose>!", player)
			if color == 'b69efd' then
				players[player].questLocalData.images[#players[player].questLocalData.images+1] = addImage("174080201fb.png", "!50", x+38, y-5, player)
			end
		end
	end 
	players[player]._npcsAdded = npcID + 1
end