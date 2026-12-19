leftPlayers = {}

cleanupLeftPlayers = function()
	local now = os_time()
	local toClear = {}
	for name, leftAt in next, leftPlayers do
		if ROOM.playerList[name] or now - leftAt >= 120000 then
			toClear[#toClear+1] = name
		end
	end
	for i = 1, #toClear do
		local name = toClear[i]
		if not ROOM.playerList[name] then
			players[name] = nil
			playerData.players[name] = nil
		end
		leftPlayers[name] = nil
	end
end

onEvent("PlayerLeft", function(player)
	if player and isExploiting[player] then return end
	leftPlayers[player] = os_time()
	if room.isInLobby then return end
	local playerData = players[player]
	if playerData.isTrading and playerData.tradeId then
		tradeSystem.endTrade(tradeSystem.trades[playerData.tradeId], false, player)
	end
	HouseSystem.new(player):removeHouse()
	if playerData.robbery.robbing then
		removeTimer(playerData.timer)
		arrestPlayer(player, 'AUTO')
		giveCoin(-300, player)
	end
	if playerData.job then
		job_fire(player)
	end
	if playerData.fishing[1] then
		stopFishing(player)
	end

	if playerData.dataLoaded then
		savedata(player, true)
	end
	for i = #room.gardens, 1, -1 do
		if room.gardens[i].owner == player then
			table_remove(room.gardens, i)
		end
	end
	for _, terrain in next, room.terrains do
		terrain.guests[player] = nil
	end
	dialogs[player] = nil
	for soundName in next, Sound.list do
		Sound.lastPlayed[player..soundName] = nil
	end
	setPlayerData(player)
end)
