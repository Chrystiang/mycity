onEvent("Loop", function()
	if GAME_PAUSED then return end
	if room.gameMode then return end
	if room.started then
		room.currentGameHour = room.currentGameHour + 1
		checkWorkingTimer()
		if room.currentGameHour%15 == 0 then
			updateHour()
		elseif room.currentGameHour == 1440 then
			room.currentGameHour = 0
		end
	end
	if ROOM.uniquePlayers >= room.requiredPlayers then
		room.enoughPlayersAt = os_time()
		room.lowPlayersSince = nil
		if room.isInLobby then	
			genMap()
			removeTextArea(0, nil)
			removeTextArea(1, nil)
		end
	else
		if not room.isInLobby then
			room.lowPlayersSince = room.lowPlayersSince or os_time()
			if os_time() - room.lowPlayersSince >= 45000 then
				for name in next, ROOM.playerList do
					if players[name] and players[name].dataLoaded then
						savedata(name, true)
					end
				end
				room.lowPlayersSince = nil
				genLobby()
				removeTextArea(0, nil)
				removeTextArea(1, nil)
			end
		end
	end
end)