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

local workspace_exists = function(wid)
  for _, name in ipairs(wezterm.mux.get_workspace_names()) do
    if name == wid then
      return true
    end
  end

  return false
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

M.setup_workspace = function(wid)
  local mux = wezterm.mux
  local workspace = workspaces[wid]

  if workspace and not workspace_exists(wid) then
    local tab, pane, window = mux.spawn_window({ workspace = wid })
    workspace.setup(tab, pane, window)
  end

  mux.set_active_workspace(wid)
end

return M
