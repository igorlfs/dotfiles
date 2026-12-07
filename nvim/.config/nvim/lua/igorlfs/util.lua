M = {}

local api = vim.api

---@param lhs string
---@param rhs string|function
---@param opts? string|vim.keymap.set.Opts
---@param mode? string|string[]
function M.keymap(lhs, rhs, opts, mode)
    opts = type(opts) == "string" and { desc = opts } or opts
    ---@cast opts vim.keymap.set.Opts
    mode = mode or "n"
    vim.keymap.set(mode, lhs, rhs, opts)
end

---@param name string
---@param attr vim.api.keyset.highlight
M.hl = function(name, attr)
    api.nvim_set_hl(0, name, attr)
end

---For replacing certain <C-x>... keymaps
---@param keys string
function M.feedkeys(keys)
    api.nvim_feedkeys(vim.keycode(keys), "n", true)
end

---Is the completion menu open?
---@return boolean
function M.pumvisible()
    return tonumber(vim.fn.pumvisible()) ~= 0
end

---@param x string
---@return string
function M.gh(x)
    return "https://github.com/" .. x
end

return M
