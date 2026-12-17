string_nick = function(name)
	if not name then return end
	local var = name:lower():gsub('%a', string.upper, 1)
	for i, v in next, ROOM.playerList do
		if i:find(var) then
			return i
		end
	end
end

local stringReplaceCache = {}

string_replace = function(name, args)
	local playerData = players[name]
	local key, value = args['{0}'], args['{1}']
	if playerData and playerData.lang and key and value ~= nil and next(args, next(args, next(args))) == nil then
		local lang = playerData.lang
		local langCache = stringReplaceCache[lang]
		if not langCache then
			langCache = {}
			stringReplaceCache[lang] = langCache
		end
		local template = langCache[key]
		if not template then
			local label = translate(key, name)
			template = gsub(translate('multiTextFormating', name), '{.-}', function(tag)
				if tag == '{0}' then return label end
				if tag == '{1}' then return '\1' end
			end)
			langCache[key] = template
		end
		return (gsub(template, '\1', function() return '<font color="#7bbd40">'..value..'</font>' end))
	end
	for i, v in next, args do
		if i == '{1}' then
			args[i] = '<font color="#7bbd40">'..v..'</font>'
		else
			args[i] = translate(v, name)
		end
	end
	local str = translate('multiTextFormating', name)
	return (gsub(str, '{.-}', args, #str /3))
end

string_toTable = function(x)
	return (type(x) == "table" and x or {x})
end