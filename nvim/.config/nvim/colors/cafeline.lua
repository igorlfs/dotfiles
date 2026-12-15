if vim.g.colors_name then
    vim.cmd("highlight clear")
end
vim.g.colors_name = "cafeline"

local dark = vim.o.background == "dark"

local colors = require("colors")
local hl = require("igorlfs.util").hl
local p = require("igorlfs.cafeline").palette()

require("igorlfs.cafeline.groups")(p)
require("igorlfs.cafeline.syntax")(p)
require("igorlfs.cafeline.treesitter")(p)
require("igorlfs.cafeline.terminal")(p)
require("igorlfs.cafeline.tokens")()
require("igorlfs.cafeline.plugins")(p)

hl("DiagnosticError", { fg = p.red })
hl("DiagnosticWarn", { fg = p.yellow })
hl("DiagnosticInfo", { fg = p.blue })
hl("DiagnosticHint", { fg = p.sky })
hl("DiagnosticOk", { fg = p.green })
hl("DiagnosticUnderlineError", { sp = p.red, update = true })
hl("DiagnosticUnderlineWarn", { sp = p.yellow, update = true })
hl("DiagnosticUnderlineInfo", { sp = p.blue, update = true })
hl("DiagnosticUnderlineHint", { sp = p.sky, update = true })
hl("DiagnosticUnderlineOk", { sp = p.green, update = true })
hl("DiagnosticUnnecessary", { dim = true })

hl("debugPC", { bg = p.crust })

hl("LspReferenceText", { bg = dark and p.surface or colors.blend(p.mantle, p.text, 0.9) })

hl("TextPutPost", { bg = dark and p.mantle or p.crust })
hl("TextYankPost", { bg = dark and p.mantle or p.crust, bold = true })

hl("StatusLinePathDir", { bg = dark and p.surface or p.crust, bold = true })
hl("StatusLineVimSelection", { link = "TermCursor" })
hl("StatusLineAutoFormat", { link = "DiagnosticWarn" })
hl("StatusLineVimSpell", { link = "Function" })
hl("StatusLineDapIcon", { link = "Boolean" })
hl("StatusLineCursorFollow", { link = "Boolean" })
hl("StatusLineBusy", { link = "Boolean" })

hl("ModeCommand", { fg = p.base, bg = p.peach, bold = true })
hl("ModeInsert", { fg = p.base, bg = p.green, bold = true })
hl("ModeNormal", { fg = p.base, bg = p.blue, bold = true })
hl("ModeOther", { fg = p.base, bg = p.sky, bold = true })
hl("ModeReplace", { fg = p.base, bg = p.red, bold = true })
hl("ModeVisual", { fg = p.base, bg = p.mauve, bold = true })
