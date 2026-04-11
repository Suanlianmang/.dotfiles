local keymaps = {
    { section = "LSP" },
    { key = "gd",            desc = "Go to definition" },
    { key = "gr",            desc = "Find all references" },
    { key = "K",             desc = "Hover docs" },
    { key = "<leader>ca",    desc = "Code action (quick fixes, imports)" },
    { key = "<leader>rn",    desc = "Rename symbol across all files" },
    { key = "gt",            desc = "Go to type definition" },
    { key = "<C-k>",         desc = "Signature help (insert mode)" },

    { section = "Diagnostics" },
    { key = "<leader>d",     desc = "Show full error in float" },
    { key = "]d / [d",       desc = "Next / prev diagnostic" },

    { section = "Editing" },
    { key = "gcc",           desc = "Comment / uncomment line" },
    { key = "gc",            desc = "Comment / uncomment selection (visual)" },
    { key = "<leader>ss",    desc = "Rename word under cursor (file-wide)" },
    { key = "<leader>p",     desc = "Paste without overwriting clipboard (visual)" },
    { key = "J / K",         desc = "Move line down / up (visual)" },
    { key = "<C-d> / <C-u>", desc = "Scroll half page down / up (cursor centered)" },
    { key = "<leader>+/-",   desc = "Increment / decrement number" },
    { key = "-",             desc = "Jump to end of line" },

    { section = "Search" },
    { key = "<leader>fs",    desc = "Live grep across project" },
    { key = "<leader>fa",    desc = "Search word under cursor" },
    { key = "* / #",         desc = "Search word under cursor forward / backward" },
    { key = "n / N",         desc = "Next / prev search match" },

    { section = "Files" },
    { key = "<leader>ff",    desc = "Find files" },
    { key = "<leader>fg",    desc = "Find git files" },
    { key = "<leader>fd",    desc = "Document symbols" },
    { key = "<leader>fw",    desc = "Workspace symbols" },
    { key = "<leader>fh",    desc = "Search help tags" },
    { key = "gf",            desc = "Go to file path under cursor" },

    { section = "Harpoon — quick file switching" },
    { key = "<leader>a",     desc = "Pin current file" },
    { key = "<leader>w",     desc = "Harpoon menu" },
    { key = "<leader>1-4",   desc = "Jump to pinned file 1-4" },

    { section = "Jump" },
    { key = "<C-o> / <C-i>", desc = "Jump back / forward in history" },
    { key = "gi",            desc = "Go to last insert position" },

    { section = "Git" },
    { key = "<leader>G",     desc = "Open Fugitive" },

    { section = "Splits" },
    { key = "<C-h/j/k/l>",  desc = "Navigate splits / tmux panes" },
    { key = "<leader>sv",    desc = "Split vertical" },
    { key = "<leader>sh",    desc = "Split horizontal" },
    { key = "<leader>se",    desc = "Equalize splits" },
    { key = "<leader>sx",    desc = "Close split" },

    { section = "Tabs" },
    { key = "<leader>to",    desc = "New tab" },
    { key = "<leader>tx",    desc = "Close tab" },
    { key = "<leader>tn",    desc = "Next tab" },
    { key = "<leader>tp",    desc = "Prev tab" },

    { section = "Macros" },
    { key = "q{letter}",     desc = "Start recording macro" },
    { key = "q",             desc = "Stop recording" },
    { key = "@{letter}",     desc = "Replay macro" },
    { key = "@@",            desc = "Replay last macro" },

    { section = "Misc" },
    { key = "<leader>f",     desc = "Format buffer" },
    { key = "<leader>dv",    desc = "Open file explorer (netrw)" },
    { key = "<leader>md",    desc = "Toggle markdown preview" },
    { key = "<leader>.",     desc = "Show this help" },
    { key = "<leader>,",     desc = "Vim built-in reference" },
}

local function show()
    local lines = {}
    local width = 70

    table.insert(lines, string.rep("─", width))
    table.insert(lines, string.format("  %-22s %s", "Key", "Description"))
    table.insert(lines, string.rep("─", width))

    for _, item in ipairs(keymaps) do
        if item.section then
            table.insert(lines, "")
            table.insert(lines, "  " .. item.section)
            table.insert(lines, "  " .. string.rep("·", width - 2))
        else
            table.insert(lines, string.format("  %-22s %s", item.key, item.desc))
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
        title = " Keymaps ",
        title_pos = "center",
    })

    vim.api.nvim_set_option_value("winhl", "Normal:Normal", { win = win })
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf, silent = true })
    vim.keymap.set("n", "<Esc>", "<cmd>close<cr>", { buffer = buf, silent = true })
end

vim.keymap.set("n", "<leader>.", show, { desc = "Show keymap help" })
