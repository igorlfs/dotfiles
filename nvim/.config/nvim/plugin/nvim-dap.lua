local util = require("igorlfs.util")

local ok, _ = pcall(require, "dap")

if not ok then
    return
end

local dap = require("dap")

local api = vim.api
local fn = vim.fn

local switchbuf = "usevisible,usetab,newtab"

dap.defaults.fallback.switchbuf = switchbuf

---@param line integer?
---@return dap.bp?
local function get_breakpoint_by_line(line)
    local line_ = line or api.nvim_win_get_cursor(0)[1]
    local buf = api.nvim_get_current_buf()
    local breakpoints = require("dap.breakpoints").get(buf)
    local breakpoint = vim.iter(breakpoints[buf] or {}):find(function(bp)
        return bp.line == line_
    end)

    return breakpoint
end

-- Adapters
dap.adapters.emmylua = { type = "executable", command = "emmylua_dap" }
require("igorlfs.dap.debugpy")
require("igorlfs.dap.js-debug-adapter")

--- Keymaps
util.keymap("[f", dap.up, "DAP Up")
util.keymap("]f", dap.down, "DAP Down")
util.keymap("<F5>", dap.continue, "DAP Continue")
util.keymap("<F7>", dap.focus_frame, "DAP Focus Frame")
util.keymap("<F19>", function()
    dap.defaults.fallback.switchbuf = "uselast"
    dap.focus_frame()
    dap.defaults.fallback.switchbuf = switchbuf
end, "DAP Force Focus Frame")
util.keymap("<F8>", function()
    local default = get_breakpoint_by_line()

    vim.ui.input({
        prompt = "Log point message: ",
        completion = "customlist,v:lua.require'dap-view'.complete",
        default = default and default.logMessage,
    }, function(input)
        if input then
            dap.set_breakpoint(default and default.condition, default and default.hitCondition, input)
        end
    end)
end, "Toggle Logpoint")
util.keymap("<F9>", dap.toggle_breakpoint, "Toggle Breakpoint")
util.keymap("<F10>", dap.step_over, "Step Over")
util.keymap("<F11>", dap.step_into, "Step Into")
util.keymap("<F16>", function()
    dap.terminate({ hierarchy = true })
end, "DAP Terminate")
util.keymap("<F18>", dap.run_to_cursor, "Run to Cursor")
util.keymap("<F21>", function()
    local default = get_breakpoint_by_line()

    vim.ui.input({
        prompt = "Breakpoint condition: ",
        completion = "customlist,v:lua.require'dap-view'.complete",
        default = default and default.condition,
    }, function(input)
        if input then
            dap.set_breakpoint(input, default and default.hitCondition, default and default.logMessage)
        end
    end)
end, "Conditional Breakpoint")
util.keymap("<F23>", dap.step_out, "Step Out")

-- Signs
for _, group in ipairs({
    "DapBreakpoint",
    "DapBreakpointCondition",
    "DapBreakpointRejected",
    "DapLogPoint",
}) do
    fn.sign_define(group, { text = "●" })
end
fn.sign_define("DapStopped", { text = "", numhl = "debugPC" })

api.nvim_create_autocmd("SessionWritePre", {
    callback = function()
        local breakpoints = {}

        for buf, buf_breakpoints in pairs(require("dap.breakpoints").get()) do
            local fname = api.nvim_buf_get_name(buf)

            for _, breakpoint in ipairs(buf_breakpoints) do
                breakpoints[#breakpoints + 1] = {
                    filename = fname,
                    line = breakpoint.line,
                    condition = breakpoint.condition,
                    log_message = breakpoint.logMessage,
                    hit_condition = breakpoint.hitCondition,
                }
            end
        end

        vim.g.DAP_breakpoints = vim.json.encode(breakpoints)
    end,
})

api.nvim_create_autocmd("SessionLoadPost", {
    callback = function()
        ---@type table<string,integer>
        local bufs_by_name = {}

        for _, buf in ipairs(api.nvim_list_bufs()) do
            local buf_name = api.nvim_buf_get_name(buf)
            bufs_by_name[buf_name] = buf

            if vim.startswith(buf_name, "dap-src://") then
                vim.schedule(function()
                    if api.nvim_buf_is_valid(buf) then
                        api.nvim_buf_delete(buf, { force = true })
                    end
                end)
            end
        end

        if vim.g.DAP_breakpoints == nil then
            return
        end

        for _, breakpoint in ipairs(vim.json.decode(vim.g.DAP_breakpoints) or {}) do
            local buf = bufs_by_name[breakpoint.filename]

            if buf == nil then
                buf = fn.bufadd(breakpoint.filename)
                bufs_by_name[breakpoint.filename] = buf
            end

            if buf and api.nvim_buf_is_valid(buf) then
                require("dap.breakpoints").set(breakpoint, buf, breakpoint.line)
            end
        end
    end,
})

dap.listeners.after.event_initialized["nvim-dap-repl-highlights"] = function(session)
    vim.iter(api.nvim_list_bufs())
        :filter(function(buf) return vim.bo[buf].filetype == "dap-repl" and api.nvim_buf_is_valid(buf) end)
        :each(function(buf)
            require("dap-repl-highlights").attach(buf, session)
        end)
end
