if hl.plugin.overview ~= nil then
	hl.bind("ALT + grave", function()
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
				showNewWorkspace = false,
				showEmptyWorkspace = false,
			},
		},
	})
end
