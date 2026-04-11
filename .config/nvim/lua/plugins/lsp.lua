return {
    "neovim/nvim-lspconfig",
    dependencies = {
        "williamboman/mason.nvim",
        "williamboman/mason-lspconfig.nvim",
        "hrsh7th/cmp-nvim-lsp",
        "hrsh7th/cmp-buffer",
        "hrsh7th/cmp-path",
        "hrsh7th/cmp-cmdline",
        "hrsh7th/nvim-cmp",
        "L3MON4D3/LuaSnip",
        "saadparwaiz1/cmp_luasnip",
        "j-hui/fidget.nvim",
    },

    config = function()
        local cmp = require('cmp')
        local cmp_lsp = require("cmp_nvim_lsp")
        local capabilities = vim.tbl_deep_extend(
            "force",
            {},
            vim.lsp.protocol.make_client_capabilities(),
            cmp_lsp.default_capabilities())

        require("fidget").setup({})
        require("mason").setup()
        require("mason-lspconfig").setup({
            ensure_installed = {
                "lua_ls",
                "rust_analyzer",
                "gopls",
                "pyright",
            },
            handlers = {
                function(server_name) -- default handler (optional)

                    require("lspconfig")[server_name].setup {
                        capabilities = capabilities
                    }
                end,
            }
        })

        local cmp_select = { behavior = cmp.SelectBehavior.Select }

        cmp.setup({
            snippet = {
                expand = function(args)
                    require('luasnip').lsp_expand(args.body) -- For `luasnip` users.
                end,
            },
            mapping = cmp.mapping.preset.insert({
                ['<C-p>'] = cmp.mapping.select_prev_item(cmp_select),
                ['<C-n>'] = cmp.mapping.select_next_item(cmp_select),
                ['<C-y>'] = cmp.mapping.confirm({ select = true }),
                ["<C-Space>"] = cmp.mapping.complete(),
            }),
            sources = cmp.config.sources({
                { name = 'luasnip' },
                { name = 'nvim_lsp' },
                { name = 'buffer' },
            })
        })


        vim.diagnostic.config({
            float = {
                focusable = false,
                style = "minimal",
                border = "rounded",
                source = "always",
                header = "",
                prefix = "",
            },
        })
        local ls = require("luasnip")
        vim.keymap.set({"i"}, "<C-s>e", function() ls.expand() end, {silent = true})
        vim.keymap.set({"i", "s"}, "<C-s>;", function() ls.jump(1) end, {silent = true})
        vim.keymap.set({"i", "s"}, "<C-s>,", function() ls.jump(-1) end, {silent = true})
        vim.keymap.set({"i", "s"}, "<C-E>", function()
            if ls.choice_active() then ls.change_choice(1) end
        end, {silent = true})

        vim.keymap.set("n", "gr",          vim.lsp.buf.references, {})
        vim.keymap.set("n", "K",           vim.lsp.buf.hover, {})
        vim.keymap.set("n", "gd",          vim.lsp.buf.definition, {})
        vim.keymap.set("n", "gt",          vim.lsp.buf.type_definition, {})
        vim.keymap.set("n", "<leader>ca",  vim.lsp.buf.code_action, {})
        vim.keymap.set("n", "<leader>rn",  vim.lsp.buf.rename, {})
        vim.keymap.set("n", "<leader>d",   vim.diagnostic.open_float, {})
        vim.keymap.set("n", "]d",          vim.diagnostic.goto_next, {})
        vim.keymap.set("n", "[d",          vim.diagnostic.goto_prev, {})
        vim.keymap.set("i", "<C-k>",       vim.lsp.buf.signature_help, {})
    end
}
