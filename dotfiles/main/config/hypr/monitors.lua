local function read_first_line(path)
	local f = io.open(path, "r")
	if not f then
		return nil
	end
	local line = f:read("*l")
	f:close()
	return line
end

local hostname = read_first_line("/etc/hostname") or ""

-- Returns the connected DRM connectors (e.g. "DP-1", "HDMI-A-1"), sorted.
local function connected_outputs()
	local outputs = {}
	local p = io.popen("ls /sys/class/drm 2>/dev/null")
	if not p then
		return outputs
	end
	for entry in p:lines() do
		local name = entry:match("^card%d+%-(.+)$")
		if name and read_first_line("/sys/class/drm/" .. entry .. "/status") == "connected" then
			table.insert(outputs, name)
		end
	end
	p:close()
	table.sort(outputs)
	return outputs
end

local function first_matching(outputs, pattern)
	for _, name in ipairs(outputs) do
		if name:match(pattern) then
			return name
		end
	end
	return nil
end

if hostname == "Fujitsu" then
	-- Desktop: DisplayPort screen on the left, HDMI screen on the right.
	-- "highres" = highest resolution, at the best refresh rate it supports.
	local outputs = connected_outputs()
	local left = first_matching(outputs, "^DP%-") or "DP-1"
	local right = first_matching(outputs, "^HDMI%-") or "HDMI-A-1"

	hl.monitor({ output = left, mode = "highres", position = "0x0", scale = "1" })
	hl.monitor({ output = right, mode = "highres", position = "auto-right", scale = "1" })
	hl.monitor({ output = "", mode = "highres", position = "auto-right", scale = "1" })

	for ws = 1, 5 do
		hl.workspace_rule({ workspace = tostring(ws), monitor = left })
	end
	for ws = 6, 10 do
		hl.workspace_rule({ workspace = tostring(ws), monitor = right })
	end
else
	-- Laptop (ThinkpadT480)
	hl.monitor({
		output = "eDP-1",
		mode = "preferred",
		position = "0x0",
		scale = "1",
	})

	hl.monitor({
		output = "",
		mode = "preferred",
		position = "auto-right",
		scale = "1",
	})

	for ws = 1, 5 do
		hl.workspace_rule({ workspace = tostring(ws), monitor = "eDP-1" })
	end
	for ws = 6, 10 do
		hl.workspace_rule({ workspace = tostring(ws), monitor = "HDMI-A-2" })
	end
end
