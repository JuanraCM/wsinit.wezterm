---@type Wezterm
local wezterm = require("wezterm")

local M = {}

local is_windows = wezterm.target_triple:find("windows") ~= nil
local separator = is_windows and "\\" or "/"

local workspaces = {}

local load_workspace = function(path)
  local workspace = assert(loadfile(path))()

  if type(workspace) ~= "table" or type(workspace.setup) ~= "function" then
    error("Invalid workspace file: " .. path)
  end

  return workspace
end

M.load_all = function(workspaces_dir)
  for _, path in ipairs(wezterm.glob(workspaces_dir .. separator .. "*.lua")) do
    local ok, workspace = pcall(load_workspace, path)

    if ok then
      local workspace_id = path:match("([^" .. separator .. "]+)%.lua$")
      workspaces[workspace_id] = workspace
    else
      wezterm.log_error("Failed to load workspace " .. path)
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
