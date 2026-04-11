local reference = {
    { section = "Motions — character" },
    { key = "f{c} / F{c}",    desc = "Jump to char on line (forward / backward)" },
    { key = "t{c} / T{c}",    desc = "Jump to just before char (forward / backward)" },
    { key = "; / ,",           desc = "Repeat last f/t forward / backward" },

    { section = "Motions — line & file" },
    { key = "0 / ^",           desc = "Start of line / first non-blank" },
    { key = "$ / -",           desc = "End of line" },
    { key = "gg / G",          desc = "Top / bottom of file" },
    { key = "{N}G",            desc = "Jump to line N" },
    { key = "{ / }",           desc = "Jump up / down by blank-line paragraph" },
    { key = "%",               desc = "Jump to matching bracket" },

    { section = "Motions — screen" },
    { key = "H / M / L",       desc = "Top / middle / bottom of screen" },
    { key = "zz / zt / zb",    desc = "Center / top / bottom cursor in screen" },
    { key = "<C-d> / <C-u>",   desc = "Half page down / up" },
    { key = "<C-f> / <C-b>",   desc = "Full page down / up" },

    { section = "Text objects  (use with d / c / y / v)" },
    { key = "iw / aw",         desc = "Inner word / around word (includes space)" },
    { key = "i\" / a\"",       desc = "Inside quotes / around quotes" },
    { key = "i( / a(",         desc = "Inside parens / around parens" },
    { key = "i{ / a{",         desc = "Inside braces / around braces" },
    { key = "i[ / a[",         desc = "Inside brackets / around brackets" },
    { key = "ip / ap",         desc = "Inner paragraph / around paragraph" },
    { key = "it / at",         desc = "Inside tag / around tag (HTML/XML)" },

    { section = "Operators" },
    { key = "d{motion}",       desc = "Delete  e.g. dw, d$, dip, dt)" },
    { key = "c{motion}",       desc = "Change (delete + enter insert)" },
    { key = "y{motion}",       desc = "Yank (copy)" },
    { key = ">{motion}",       desc = "Indent" },
    { key = "<{motion}",       desc = "Unindent" },
    { key = "={motion}",       desc = "Auto-indent  (gg=G = whole file)" },
    { key = "~",               desc = "Toggle case of char / selection" },

    { section = "Insert mode entry" },
    { key = "i / a",           desc = "Insert before / after cursor" },
    { key = "I / A",           desc = "Insert at line start / end" },
    { key = "o / O",           desc = "New line below / above and enter insert" },
    { key = "s / S",           desc = "Delete char / line and enter insert" },
    { key = "ea",              desc = "Append at end of word" },

    { section = "Visual mode" },
    { key = "v / V / <C-v>",   desc = "Char / line / block visual mode" },
    { key = "o",               desc = "Swap to other end of selection" },
    { key = "I / A",           desc = "Insert at start / end of each line (block)" },

    { section = "Editing" },
    { key = ".",               desc = "Repeat last change" },
    { key = "u / <C-r>",       desc = "Undo / redo" },
    { key = "J",               desc = "Join line below to current" },
    { key = "dd / yy / cc",    desc = "Delete / yank / change whole line" },
    { key = "D / C / Y",       desc = "Delete / change / yank to end of line" },
    { key = "p / P",           desc = "Paste after / before cursor" },
    { key = "xp",              desc = "Swap two characters" },

    { section = "Marks (built-in)" },
    { key = "m{letter}",       desc = "Set mark at cursor position" },
    { key = "'{letter}",       desc = "Jump to mark" },
    { key = "''",              desc = "Jump back to last jump position" },

    { section = "Folds" },
    { key = "za",              desc = "Toggle fold under cursor" },
    { key = "zR / zM",         desc = "Open / close all folds" },

    { section = "Command line" },
    { key = ":w / :q / :wq",   desc = "Save / quit / save and quit" },
    { key = ":e {file}",       desc = "Open file" },
    { key = ":%s/old/new/g",   desc = "Replace all in file" },
    { key = ":noh",            desc = "Clear search highlight" },
}

local function show()
    local lines = {}
    local width = 70

    table.insert(lines, string.rep("─", width))
    table.insert(lines, string.format("  %-24s %s", "Key", "Description"))
    table.insert(lines, string.rep("─", width))

    for _, item in ipairs(reference) do
        if item.section then
            table.insert(lines, "")
            table.insert(lines, "  " .. item.section)
            table.insert(lines, "  " .. string.rep("·", width - 2))
        else
            table.insert(lines, string.format("  %-24s %s", item.key, item.desc))
        end
    end

    table.insert(lines, "")
    table.insert(lines, string.rep("─", width))

    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.api.nvim_set_option_value("modifiable", false, { buf = buf })
    vim.api.nvim_set_option_value("filetype", "help", { buf = buf })

    local ui = vim.api.nvim_list_uis()[1]
    local win_height = math.min(#lines, ui.height - 4)
    local win_width = width + 2

    local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = win_width,
        height = win_height,
        row = math.floor((ui.height - win_height) / 2),
        col = math.floor((ui.width - win_width) / 2),
        style = "minimal",
        border = "rounded",
        title = " Vim Reference ",
        title_pos = "center",
    })

    vim.api.nvim_set_option_value("winhl", "Normal:Normal", { win = win })
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf, silent = true })
    vim.keymap.set("n", "<Esc>", "<cmd>close<cr>", { buffer = buf, silent = true })
end

vim.keymap.set("n", "<leader>,", show, { desc = "Vim reference" })
