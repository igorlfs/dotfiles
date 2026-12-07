vim.lsp.config("*", {
    capabilities = {
        workspace = {
            didChangeWatchedFiles = {
                -- Enable file watching for LSP
                --
                -- It's disabled because the default implementation is considered slow.
                dynamicRegistration = true,
            },
        },
    },
})

vim.lsp.enable({ "jsonls", "lua_ls", "emmylua_ls", "stylua" })
