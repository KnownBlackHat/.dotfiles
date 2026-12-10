-- TODO(hyprvalidate convert): 'workspace' isn't a modeled top-level directive (hyprland.conf line 31)
-- TODO(hyprvalidate convert): 'workspace' isn't a modeled top-level directive (hyprland.conf line 32)
-- TODO(hyprvalidate convert): 'workspace' isn't a modeled top-level directive (hyprland.conf line 33)

for i = 1, 3 do
	hl.workspace_rule({ workspace = tostring(i), monitor = "DP-1", persistent = true, default = (i == 1) })
end

for i = 4, 6 do
	hl.workspace_rule({ workspace = tostring(i), monitor = "eDP-1", persistent = true, default = (i == 4) })
end

for i = 7, 9 do
	hl.workspace_rule({ workspace = tostring(i), monitor = "HDMI-A-1", persistent = true, default = (i == 7) })
end
