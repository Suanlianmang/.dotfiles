return {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    config = function()
        local treesitter = require("nvim-treesitter")
        local languages = {
            "vimdoc", "javascript", "typescript", "c", "lua",
            "bash", "go", "python"
        }

        vim.treesitter.language.register("templ", "templ")

        -- One install task per language. A second install call for a language
        -- that is still installing would block the editor until it finishes.
        local installs = {}
        local startup = treesitter.install(languages)
        for _, language in ipairs(languages) do
            installs[language] = startup
        end

        local function start(buffer, language)
            if not vim.treesitter.language.add(language) then
                return
            end
            vim.treesitter.start(buffer, language)
            if vim.bo[buffer].filetype == "markdown" then
                vim.bo[buffer].syntax = "ON"
            end
            if vim.treesitter.query.get(language, "indents") then
                vim.bo[buffer].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
        end

        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
            callback = function(event)
                local filetype = event.match
                local language = vim.treesitter.language.get_lang(filetype)
                if not language then
                    return
                end

                -- Only count what this plugin installed, so that parser and queries
                -- match. Queries are checked too because they are linked after the
                -- parser file appears.
                local installed = vim.list_contains(treesitter.get_installed("parsers"), language)
                    and vim.list_contains(treesitter.get_installed("queries"), language)
                if installed or not vim.list_contains(treesitter.get_available(), language) then
                    start(event.buf, language)
                    return
                end

                installs[language] = installs[language] or treesitter.install(language)
                installs[language]:await(vim.schedule_wrap(function()
                    if vim.api.nvim_buf_is_valid(event.buf) and vim.bo[event.buf].filetype == filetype then
                        start(event.buf, language)
                    end
                end))
            end,
        })
    end
}
