---@type Wezterm
local wezterm = require("wezterm")

local M = {}

local is_windows = wezterm.target_triple:find("windows") ~= nil
local separator = is_windows and "\\" or "/"

local find_root_dir = function()
  for _, plugin in ipairs(wezterm.plugin.list()) do
    if plugin.url:find("wsinit.wezterm") then
      return plugin.plugin_dir
    end
  end
end

package.path = package.path .. ";" .. table.concat({ find_root_dir(), "plugin", "?.lua" }, separator)

M.setup = function(opts)
  require("wsinit.config").setup(opts)
end

M.apply_to_config = function(config)
  require("wsinit.config").apply_to_config(config)
end

return M
