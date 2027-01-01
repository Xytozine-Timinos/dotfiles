if hl.plugin.overview ~= nil then
	local function file_exists(path)
		local f = io.open(path, "r")
		if f then
			f:close()
			return true
		end
		return false
	end

	hl.bind("ALT + grave", function()
		local waybar_hidden = file_exists("/tmp/waybar.hidden")
		if waybar_hidden == false then
			hl.exec_cmd("pkill -USR1 waybar")
		end
		hl.plugin.overview.toggle()
	end, { description = "Toggle Hyprspace overview" })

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
			},
		},
	})
end
