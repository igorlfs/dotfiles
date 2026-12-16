local util = require("igorlfs.util")

local api = vim.api
local uv = vim.uv

api.nvim_create_autocmd("FileType", {
    desc = "Enable Softwrap",
    pattern = { "typst", "markdown", "liquid" },
    command = "setlocal wrap",
})

api.nvim_create_autocmd("FileType", {
    desc = "cursorlineopt",
    pattern = { "csv", "nvim-pack", "NeogitLogView" },
    command = "setlocal cursorlineopt+=screenline",
})

api.nvim_create_autocmd("BufWinEnter", {
    desc = "Reset miscellaneous options for miscellaneous buffers",
    callback = function()
        local buftype = vim.bo[0].buftype
        -- It's more efficient to disable the statuscolumn here than to add a condition to the general case
        -- (not that this matters anyway)
        if buftype == "help" or buftype == "terminal" then
            -- rnu and nu don't matter for help buffers, but also don't hurt
            vim.cmd("setlocal statuscolumn= nornu nonu")
        end
    end,
})

-- See https://github.com/neovim/neovim/pull/31443#issuecomment-2521958704
api.nvim_create_autocmd("TermOpen", {
    desc = "Terminal settings",
    command = "setlocal scrolloff=0 cursorlineopt=line statuscolumn= nornu nonu",
})

-- From https://github.com/neovim/neovim/pull/30164#issuecomment-2315421660
api.nvim_create_autocmd("FileType", {
    desc = "Enable Treesitter",
    callback = function(args)
        if not pcall(vim.treesitter.start, args.buf) then
            return
        end

        if vim.bo[args.buf].buftype == "" then
            util.keymap("<CR>", function() vim.cmd.normal("v" .. vim.v.count1 .. "an") end, { buf = args.buf })
            util.keymap("<CR>", "an", { remap = true, buf = args.buf }, { "x", "o" })
            util.keymap("<BS>", "in", { remap = true, buf = args.buf }, { "x", "o" })
        end

        vim.wo[0][0].foldexpr = vim.treesitter.foldexpr
    end,
})

api.nvim_create_autocmd({ "TermRequest", "ModeChanged" }, {
    desc = "Refresh tabline",
    command = "redrawtabline",
})

api.nvim_create_autocmd("User", {
    desc = "Refresh statusline",
    pattern = { "DapProgressUpdate", "GitSignsUpdate" },
    command = "redrawstatus",
})

api.nvim_create_autocmd({ "TextYankPost", "TextPutPost" }, {
    desc = "Highlight after operation",
    callback = function(args)
        vim.hl.hl_op({ higroup = args.event })
    end,
})

-- From https://github.com/neovim/neovim/issues/27489
api.nvim_create_autocmd("DirChanged", {
    desc = "Reload .nvim.lua when changing directory",
    callback = function(args)
        local contents = vim.secure.read(string.format("%s/.nvim.lua", args.file))
        if type(contents) == "string" then
            assert(loadstring(contents))()
        end
    end,
})

api.nvim_create_autocmd("DirChanged", {
    desc = "Increase zoxide score when changing directory",
    callback = function(args)
        vim.system({ "zoxide", "add", "--", args.file })
    end,
})

api.nvim_create_autocmd("TermRequest", {
    desc = "Manipulates 'path' option on dir change",
    callback = function(ev)
        local dir, n = string.gsub(ev.data.sequence, "\027]7;file://[^/]*", "")
        local stat = uv.fs_stat(dir)
        local buf = ev.buf

        if n > 0 and stat and stat.type == "directory" and api.nvim_get_current_buf() == buf then
            local dir_ = vim.b[buf].osc7_dir

            if dir_ then
                api.nvim_set_option_value("path", dir_, { operation = "remove", buf = buf })
            end

            api.nvim_set_option_value("path", dir, { operation = "append", buf = buf })

            vim.b[buf].osc7_dir = dir
        end
    end,
})

api.nvim_create_autocmd("OptionSet", {
    desc = "Refresh statusline when enabling follow",
    pattern = "follow",
    command = "redrawstatus",
})

api.nvim_create_autocmd("FileType", {
    desc = "Enable Spellchecker",
    pattern = { "gitcommit", "typst" },
    command = "setlocal spell",
})

api.nvim_create_autocmd("LspAttach", {
    desc = "LSP",
    callback = function(args)
        local lsp = vim.lsp
        local buf = args.buf
        local client = lsp.get_client_by_id(args.data.client_id)

        -- We are attaching, the client should always exist
        assert(client ~= nil, "Has LSP client")

        if client:supports_method("textDocument/documentHighlight") then
            api.nvim_create_autocmd({ "CursorHold", "InsertLeave" }, {
                buffer = buf,
                callback = lsp.buf.document_highlight,
            })
            api.nvim_create_autocmd({ "CursorMoved", "InsertEnter", "BufLeave" }, {
                buffer = buf,
                callback = lsp.buf.clear_references,
            })
        end

        if client:supports_method("textDocument/formatting", buf) then
            api.nvim_create_autocmd("BufWritePre", {
                buffer = buf,
                callback = function()
                    if vim.g.disable_autoformat then
                        return
                    end

                    ---@type string[]
                    ---@param cli vim.lsp.Client
                    ---@return string
                    local clients = vim.b.clients
                        or vim.tbl_map(function(cli) return cli.name end, lsp.get_clients({ bufnr = buf }))

                    -- This can get outdated if a client detaches, but that's unlikely irl
                    if vim.b.clients == nil then
                        vim.b.clients = clients
                    end

                    if
                        vim.tbl_contains(clients, "stylua")
                        and vim.tbl_contains({ "lua_ls", "emmylua_ls" }, client.name)
                    then
                        return
                    end

                    lsp.buf.format({ bufnr = buf, id = client.id })
                end,
            })
        end

        local toggle_inlay_hints = function()
            lsp.inlay_hint.enable(not lsp.inlay_hint.is_enabled({ bufnr = buf }), { bufnr = buf })
        end

        util.keymap("<A-h>", toggle_inlay_hints, { buf = buf, desc = "Toggle Hints" })
    end,
})

api.nvim_create_autocmd("CmdlineChanged", {
    pattern = { ":", "/", "?" },
    -- Sigh... https://github.com/neovim/neovim/issues/36985
    command = "call wildtrigger()",
})

api.nvim_create_autocmd("LspProgress", {
    callback = function(ev)
        local value = ev.data.params.value or {}
        local msg = value.message or "done"

        api.nvim_echo({ { msg } }, false, {
            id = "lsp",
            kind = "progress",
            source = "vim.lsp",
            title = value.title,
            status = value.kind ~= "end" and "running" or "success",
            percent = value.percentage,
        })
    end,
})
