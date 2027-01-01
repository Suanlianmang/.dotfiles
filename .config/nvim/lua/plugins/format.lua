return {
    "stevearc/conform.nvim",
    keys = {
        {
            "<leader>f",
            function()
                require("conform").format({ async = true, lsp_format = "fallback" })
            end,
            mode = "", -- Works in Normal and Visual mode
            desc = "Format buffer",
        },
    },
    opts = {
        formatters_by_ft = {
            go = { "goimports", "gofumpt" },
            python = { "ruff_fix", "ruff_format" },
            sql = { "pg_format" },
            html = { "prettierd" },
            css = { "prettierd" },
            javascript = { "prettierd" },
            json = { "prettierd" },
        },
        -- format_on_save = {
        --     timeout_ms = 500,
        --     lsp_fallback = true,
        -- },
    },
}
