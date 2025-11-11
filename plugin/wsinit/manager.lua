---@type Wezterm
local wezterm = require("wezterm")
local utils = require("wsinit.utils")

local M = {}

local workspaces = {}

local load_workspace = function(path)
  local workspace = assert(loadfile(path), "Failed to load workspace: " .. path)()

  if type(workspace) ~= "table" or type(workspace.setup) ~= "function" then
    error("Invalid workspace: " .. path)
  end

  return workspace
end

M.load_all = function(workspaces_dir)
  for _, path in ipairs(wezterm.glob(workspaces_dir .. utils.separator .. "*.lua")) do
    local ok, workspace = pcall(load_workspace, path)

    if ok then
      local workspace_id = path:match("([^" .. utils.separator .. "]+)%.lua$")
      workspaces[workspace_id] = workspace
    else
      wezterm.log_error(tostring(workspace))
    end
  end
end

M.list = function()
  local labels = {}

  for wid, workspace in pairs(workspaces) do
    table.insert(labels, { id = wid, label = workspace.label })
  end

  return labels
end

M.setup_workspace = function(wid, window)
  local workspace = workspaces[wid]

  if workspace then
    local mux_window = wezterm.mux.get_window(window:window_id())
    workspace.setup(mux_window)
  end
end

return M
