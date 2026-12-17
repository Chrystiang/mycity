gameNpcs.hideNPC = function(npcName, target)
	local npc = gameNpcs.characters[npcName]
	if not target then 
		for player, v in next, npc.players do
			-- hideNPC for everyone
		end
		npc.visible = false 
	else
		-- hideNPC for player
	end
end