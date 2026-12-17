initialization.Timers = function()
	system.looping(function()
		if GAME_PAUSED then return end
		updateDialogs(4)
		timersLoop(250)
	end, 4)

	local lastSyncMinute
	system.newTimer(function()
		local minute = os_date('%M')
		if minute ~= lastSyncMinute then
			lastSyncMinute = minute
			loadPlayerData('Sharpiebot#0000')
		end
		flushPendingSaves()
		cleanupLeftPlayers()
	end, 1000, true)
end