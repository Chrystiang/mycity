startRoom = function()
	players = {}

	for name in next, ROOM.playerList do 
		eventNewPlayer(name)
	end

	if not room.isInLobby then
		room.terrains = {}
		room.houseImgs = {}
		room.gameLoadedTimes = room.gameLoadedTimes + 1
		
		for i = 1, #mainAssets.__terrainsPositions do
			room.terrains[i] = {img = {}, bought = false, owner = nil, settings = {}, groundsLoadedTo = {}, guests = {}}
			room.houseImgs[i] = {img = {}, furnitures = {}, expansions = {}}
		end
		room.started = true

		eventNewPlayer('Oliver')
		eventNewPlayer('Remi')

		removeTimer(room.temporaryTimer)
		if room.gameLoadedTimes == 1 then 
			addTimer(function()
				local delay = 0
				for player in next, ROOM.playerList do
					delay = delay + 400
					addTimer(function()
						if not players[player] or not ROOM.playerList[player] then return end
						players[player].timePlayed = (players[player].timePlayed or 0) + 1
						updateLifeBar(player)
					end, delay, 1)
				end
			end, 60000, 0)

			addTimer(function()
				HouseSystem.gardening()
			end, 1000, 0)
		end
	end
end

for resource, callback in next, initialization do
	callback()
end

initializingModule = false