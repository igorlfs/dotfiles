---@type vim.lsp.Config
return {
    cmd = { "emmylua_ls" },
    filetypes = { "lua" },
    root_markers = { ".emmyrc.json" },
    workspace_required = true,
    settings = {
        emmylua = {
            codeLens = { enable = true },
            hint = { enable = true },
        },
    },
}
