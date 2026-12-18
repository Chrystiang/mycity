Sound = {
	list = {
		click      = 'tfmadv/click.mp3',
		close      = 'transformice/son/bouton2.mp3',
		open       = 'transformice/son/bouton1.mp3',
		coin       = 'tfmadv/ting.mp3',
		buy        = 'tfmadv/sel.mp3',
		levelUp    = 'tfmadv/niveausup.mp3',
		questStep  = 'tfmadv/objectif.mp3',
		questDone  = 'transformice/son/victoire.mp3',
		sideQuest  = 'tfmadv/objectif2.mp3',
		badge      = 'tfmadv/brille.mp3',
		cook       = 'tfmadv/cuisson1.mp3',
		plant      = 'tfmadv/plante1.mp3',
		harvest    = 'tfmadv/buisson1.mp3',
		fishCast   = 'tfmadv/whoosh.mp3',
		fishCatch  = 'tfmadv/sploutch1.mp3',
		explosion  = 'transformice/son/petard.mp3',
		arrest     = 'tfmadv/metal1.mp3',
		rob        = 'tfmadv/swoosh.mp3',
		eat        = 'tfmadv/plop.mp3',
		potion     = 'tfmadv/elixir.mp3',
		talk       = 'transformice/son/message.mp3',
		door       = 'transformice/son/dash.mp3',
		mineHit    = 'tfmadv/coup1.mp3',
		mineBreak  = 'tfmadv/casse.mp3',
		pickup     = 'tfmadv/plop2.mp3',
		chest      = 'tfmadv/coffre1.mp3',
		trade      = 'tfmadv/ting.mp3',
		error      = 'tfmadv/tampon.mp3',
	},
	lastPlayed = {},
}

Sound.enabled = function(player)
	local playerData = players[player]
	return playerData and playerData.settings and playerData.settings.disableSounds ~= 1
end

Sound.play = function(name, player, x, y, volume)
	local file = Sound.list[name]
	if not file then return end
	if not player then
		for target in next, ROOM.playerList do
			Sound.play(name, target, x, y, volume)
		end
		return
	end
	if not Sound.enabled(player) then return end
	local now = os_time()
	local key = player..name
	if Sound.lastPlayed[key] and now - Sound.lastPlayed[key] < 120 then return end
	Sound.lastPlayed[key] = now
	TFM.playSound(file, volume or 60, x, y, player)
end
