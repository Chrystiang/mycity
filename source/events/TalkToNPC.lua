onEvent("TalkToNPC", function(player, npcName)
	if player and isExploiting[player] then return end
	if room.isInLobby then return end
	local playerData = players[player]
	if not playerData or not playerData.dataLoaded then return end
	local callback = playerData._npcsCallbacks.talkTo[npcName]
	if not callback then return end
	eventTextAreaCallback(0, player, callback)
end)
