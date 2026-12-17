updateDialogs = function(counter)
	for npc, v in next, dialogs do
		if v.running then 
			v.length = 100000
			gameNpcs.updateDialogBox(npc)
		end
	end
end