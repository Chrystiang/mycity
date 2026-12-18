genMap = function()
	room.groundsPosition = {250, 749+250, 50}
	room.isInLobby = false
	local xml = {}
	local xml2 = {}
	local obj = {}
	local spawn = {}
	local aps = '16bb480f649.png,1,5791,4596,205,200,5791,4596;16f8fd6e0e9.png,1,8505,6230,2000,500,8498,5950'

	-- Police Station
		-- Jail
		local aps2 = {}
		for i = 1, 18 do
			aps2[#aps2+1] = '16f9672ce4a.png,1,' .. (8045 + (i-1)*25) .. ',6260,30,174,' .. (8045 + (i-1)*25) .. ',6260;16f96805a4f.png,1,0,0,30,174,' .. (8045 + (i-1)*25) .. ',6260;'
		end
		spawn[#spawn+1] = '<P P="1,0" C="e8e9eb,cf8531" Y="6405" T="119" X="8475" />'

	local theme = getMapTheme()

	-- Boat Shop
		aps2[#aps2+1] = '1727230e19e.jpg,1,650,9125,1400,300,650,9125;1727230e19e.jpg,1,650,9425,1400,300,650,9425;17276006818.png,1,830,9075,300,350,830,9075;'
		aps2[#aps2+1] = '17201b0f743.jpg,1,1100,8050,3410,860,1100,8050;'

	local barriers = {{'<S T="12" L="30" H="90" X="1582" Y="8437" P="0,0,1,0.3,0,0,0,0" o="e2ad32"/>', '<S T="12" L="30" H="90" X="1953" Y="8547" P="0,0,1,0.3,0,0,0,0" o="e2ad32"/>', '<S T="12" L="30" H="90" X="1688" Y="8817" P="0,0,1,0.3,0,0,0,0" o="e2ad32"/>'}, {'<S T="12" L="30" H="90" X="1953" Y="8417" P="0,0,1,0.3,0,0,0,0" o="e2ad32"/>', '<S T="12" L="40" H="90" X="2103" Y="8522" P="0,0,1,0.3,0,0,0,0" o="e2ad32"/>', '<S T="12" L="100" H="25" X="2138" Y="8662" P="0,0,1,0.3,0,0,0,0" o="e2ad32"/>'}}
	local allowedPaths = {
		{{1, 2}, {1, 3}, {4},},
		{{1, 4}, {2}, {3},},
		{{1, 4}, {2}, {3},},
	}
	randomseed(room.mathSeed)
	local step1 = random(1, 3)
	if step1 == 1 then -- top barrier
		xml[#xml+1] = barriers[1][2] .. barriers[1][3]
	elseif step1 == 2 then -- mid barrier
		xml[#xml+1] = barriers[1][1] .. barriers[1][3]
	else
		xml[#xml+1] = barriers[1][1] .. barriers[1][2]
	end
	randomseed(room.mathSeed * step1); randomseed(room.mathSeed * step1 * random())
	local step3 = random(1, #allowedPaths[step1])
	for i = 1, 4 do
		if not table_find(allowedPaths[step1][step3], i) then
			xml[#xml+1] = barriers[2][i]
		end
	end
	randomseed(os_time())

	aps2[#aps2+1] = theme.townImage..',1,0,7670,1765,1200,0,7625;'
	TFM.newGame(([[
		<C>
			<P mc="" dodue="" APS="]] .. table_concat(aps2) .. aps .. [[" Ca="" L="27000" H="13000" />
			<Z>
				<S>
					<S X="17460" Y="1520" T="13" L="20" H="20" N="" o="324650" P="1,0,0.3,0.2,0,0,500,0" i="-150,-148,172e7303b3b.png" c="3" nosync=""/>
					]] .. theme.grounds .. table_concat(xml2) .. table_concat(xml) .. [[
				</S>
				<D>
					<F Y="-100" X="-300" /><F Y="-100" X="-200" /><F Y="-100" X="-100" /><DS Y="7770" X="2155" />]] .. table_concat(spawn) .. [[
				</D>
				<O>
				</O>
				<L>
					<JR P1="17460,1520" MV="Infinity,0.2" M1="1"/>
				</L>
			</Z>
		</C>
	]]):gsub("[\n\r\t]+", ""))
	startRoom()
end