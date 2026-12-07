---@type vim.lsp.Config
return {
    cmd = { "stylua", "--lsp" },
    filetypes = { "lua" },
    root_markers = { ".stylua.toml", "stylua.toml" },
    workspace_required = true,
}
