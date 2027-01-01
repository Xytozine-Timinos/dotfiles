if hl.plugin.overview ~= nil then
	local function file_exists(path)
		if not (io and io.open) then
			return false
		end
		local f = io.open(path, "r")
		if f then
			f:close()
			return true
		end
		return false
	end

	-- Initialize only if nil so reloads don't overwrite active state
	if _G.overview_hid_waybar == nil then
		_G.overview_hid_waybar = false
	end

	hl.bind("ALT + grave", function()
		if _G.overview_hid_waybar then
			hl.exec_cmd("pkill -USR1 waybar")
			_G.overview_hid_waybar = false
		elseif not file_exists("/tmp/waybar.hidden") then
			hl.exec_cmd("pkill -USR1 waybar")
			_G.overview_hid_waybar = true
		end
		hl.plugin.overview.toggle()
	end, { description = "Toggle Hyprspace overview" })

	hl.bind("ALT + escape", function()
		if _G.overview_hid_waybar then
			hl.exec_cmd("pkill -USR1 waybar")
			_G.overview_hid_waybar = false
		end
		hl.plugin.overview.close()
	end, { description = "Close Hyprspace overview" })

	hl.config({
		plugin = {
			overview = {
				panelColor = "#16162d",
				-- workspaceActiveBackground = "rgba(49, 50, 68, 0.8)",
				workspaceActiveBorder = "rgba(b4befeff)",
				workspaceBorderSize = 5,
				onBottom = true,
				autoDrag = true,
				showNewWorkspace = true,
				showEmptyWorkspace = false,
				exitOnClick = false,
				exitKey = "",
			},
		},
	})
end
