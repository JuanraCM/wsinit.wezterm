---@type Wezterm
local wezterm = require("wezterm")

local manager = require("wsinit.manager")

local M = {}

local is_windows = wezterm.target_triple:find("windows") ~= nil
local separator = is_windows and "\\" or "/"

local defaults = {
  workspaces_dir = wezterm.config_dir .. separator .. "workspaces",
  init_workspace_keys = {
    key = "w",
    mods = "LEADER",
  },
}
local config = {}

M.setup = function(opts)
  opts = opts or {}

  for opt, value in pairs(defaults) do
    config[opt] = opts[opt] or value
  end

  manager.load_all(config.workspaces_dir)
end

M.apply_to_config = function(wconfig)
  wconfig.keys = wconfig.keys or {}

  table.insert(wconfig.keys, {
    key = config.init_workspace_keys.key,
    mods = config.init_workspace_keys.mods,
    action = wezterm.action.InputSelector({
      title = "Select workspace",
      choices = manager.list(),
      action = wezterm.action_callback(function(window, _, wid)
        if wid then
          manager.setup_workspace(wid, window)
        end
      end),
    }),
  })
end

return M
