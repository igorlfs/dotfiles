---@param p table<string,string>
return function(p)
    local g = vim.g

    g.terminal_color_0 = p.overlay
    g.terminal_color_8 = p.overlay
    g.terminal_color_1 = p.red
    g.terminal_color_9 = p.red
    g.terminal_color_2 = p.green
    g.terminal_color_10 = p.green
    g.terminal_color_3 = p.yellow
    g.terminal_color_11 = p.yellow
    g.terminal_color_4 = p.blue
    g.terminal_color_12 = p.blue
    g.terminal_color_5 = p.pink
    g.terminal_color_13 = p.pink
    g.terminal_color_6 = p.sky
    g.terminal_color_14 = p.sky
    g.terminal_color_7 = p.text
    g.terminal_color_15 = p.text
end
