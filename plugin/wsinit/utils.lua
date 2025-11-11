---@type Wezterm
local wezterm = require("wezterm")

local M = {}

local is_windows = wezterm.target_triple:find("windows") ~= nil

M.separator = is_windows and "\\" or "/"

return M
