---@type Wezterm
local wezterm = require("wezterm")

local M = {
  opts = {},
  workspaces = {},
}

local default_opts = {
  workspaces_dir = wezterm.config_dir .. "/workspaces",
  init_workspace_keys = {
    key = "w",
    mods = "LEADER",
  },
}

local load_workspace = function(path)
  local workspace_file = assert(loadfile(path))

  return workspace_file()
end

local load_workspaces = function()
  for _, path in ipairs(wezterm.glob(M.opts.workspaces_dir .. "/*.lua")) do
    local workspace_id = path:match("workspaces/(.+)%.lua$")

    if workspace_id then
      local sucess, workspace_config = pcall(load_workspace, path)

      if not sucess then
        wezterm.log_error("Failed to load workspace '" .. workspace_id .. "'")
      else
        M.workspaces[workspace_id] = workspace_config
      end
    end
  end
end

local list_workspaces = function()
  local labels = {}

  for wid, workspace in pairs(M.workspaces) do
    table.insert(labels, { id = wid, label = workspace.label })
  end

  return labels
end

local setup_workspace = function(wid, window)
  local workspace = M.workspaces[wid]

  if workspace then
    local mux_window = wezterm.mux.get_window(window:window_id())
    workspace.setup(mux_window, wezterm.home_dir)
  end
end

M.setup = function(opts)
  opts = opts or {}

  for opt, value in pairs(default_opts) do
    opts[opt] = opts[opt] or value
  end

  M.opts = opts

  load_workspaces()
end

M.apply_to_config = function(config)
  config.keys = config.keys or {}

  table.insert(config.keys, {
    key = M.opts.init_workspace_keys.key,
    mods = M.opts.init_workspace_keys.mods,
    action = wezterm.action.InputSelector({
      title = "Select workspace",
      choices = list_workspaces(),
      action = wezterm.action_callback(function(window, _, wid)
        if wid then
          setup_workspace(wid, window)
        end
      end),
    }),
  })
end

return M
