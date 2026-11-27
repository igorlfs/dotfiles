local hl = require("igorlfs.util").hl

return function()
    hl("@lsp.typemod.variable.defaultLibrary", { link = "@variable.builtin" })
    hl("@lsp.typemod.function.defaultLibrary", { link = "@function.builtin" })

    -- Language specific stuff

    -- Emmylua loud semantic tokens
    hl("@lsp.type.keyword.lua", {})
    hl("@lsp.type.string.lua", {})
    hl("@lsp.typemod.string.static.lua", { link = "String" })
    hl("@lsp.type.comment.lua", {})
end
