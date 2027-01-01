return {
    -- blink.cmp: replaces nvim-cmp stack, native 0.11+ support
    {
        "saghen/blink.cmp",
        dependencies = { "L3MON4D3/LuaSnip" },
        version = "*",
        opts = {
            keymap = {
                ["<C-p>"]     = { "select_prev", "fallback" },
                ["<C-n>"]     = { "select_next", "fallback" },
                ["<C-y>"]     = { "accept", "fallback" },
                ["<C-Space>"] = { "show", "fallback" },
            },
            snippets = { preset = "luasnip" },
            sources = {
                default = { "lsp", "path", "snippets", "buffer" },
            },
            completion = {
                documentation = { auto_show = true },
            },
        },
    },

    -- LSP
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            "williamboman/mason.nvim",
            "williamboman/mason-lspconfig.nvim",
            "j-hui/fidget.nvim",
            "saghen/blink.cmp",
        },
        config = function()
            require("fidget").setup({})
            require("mason").setup()

            -- mason-lspconfig v2: no handlers inside setup()
            require("mason-lspconfig").setup({
                ensure_installed = {
                    "lua_ls",
                    "rust_analyzer",
                    "gopls",
                    "pyright",
                    "ruff",
                    "postgres_lsp",
                },
            })

            -- global capabilities — mason-lspconfig v2 picks this up automatically
            vim.lsp.config('*', {
                capabilities = require("blink.cmp").get_lsp_capabilities(),
            })

            -- pyright: type checking only, ruff owns formatting
            vim.lsp.config('pyright', {
                on_attach = function(client)
                    client.server_capabilities.documentFormattingProvider = false
                    client.server_capabilities.documentRangeFormattingProvider = false
                end,
            })

            -- ruff: formatting only, disable hover (pyright handles that)
            vim.lsp.config('ruff', {
                on_attach = function(client)
                    client.server_capabilities.hoverProvider = false
                end,
            })

            vim.lsp.config('postgres_lsp', {
                settings = {
                    postgres_lsp = {
                        connectionString = os.getenv("DATABASE_URL"),
                    },
                },
            })
            vim.lsp.enable('postgres_lsp')


            vim.diagnostic.config({
                virtual_text = {
                    prefix = "●",
                    source = true,
                },
                float = {
                    focusable = false,
                    style     = "minimal",
                    border    = "rounded",
                    source    = true,
                    header    = "",
                    prefix    = "",
                },
            })

            -- LuaSnip keymaps
            local ls = require("luasnip")
            vim.keymap.set({ "i" }, "<C-s>e", function() ls.expand() end, { silent = true })
            vim.keymap.set({ "i", "s" }, "<C-s>;", function() ls.jump(1) end, { silent = true })
            vim.keymap.set({ "i", "s" }, "<C-s>,", function() ls.jump(-1) end, { silent = true })
            vim.keymap.set({ "i", "s" }, "<C-E>", function()
                if ls.choice_active() then ls.change_choice(1) end
            end, { silent = true })

            -- LSP keymaps
            vim.keymap.set("n", "gr", vim.lsp.buf.references, {})
            vim.keymap.set("n", "K", vim.lsp.buf.hover, {})
            vim.keymap.set("n", "gd", vim.lsp.buf.definition, {})
            vim.keymap.set("n", "gt", vim.lsp.buf.type_definition, {})
            vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, {})
            vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, {})
            vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, {})
            vim.keymap.set("n", "]d", function() vim.diagnostic.jump({ count = 1 }) end, {})
            vim.keymap.set("n", "[d", function() vim.diagnostic.jump({ count = -1 }) end, {})
            vim.keymap.set("i", "<C-k>", vim.lsp.buf.signature_help, {})
        end,
    },
}
