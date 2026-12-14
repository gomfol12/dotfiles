-- ==================== Plugins ==================== --
-- This file contains general plugins or plugins with litte to no configuration.
-- TODO: overseer, test debug

-- Maybe useful some time
-- { "frabjous/knap" }
-- { "monaqa/dial.nvim" },
-- { "AndrewRadev/switch.vim" },

return {
    { "tpope/vim-sleuth" }, -- Detect tabstop and shiftwidth automatically
    { "tpope/vim-fugitive" }, -- Git wrapper
    { "dlyongemallo/diffview-plus.nvim" },
    { "tpope/vim-surround" },
    { "tpope/vim-unimpaired" },
    { "Konfekt/vim-CtrlXA" },
    { "gomfol12/a.vim", lazy = true, ft = { "c", "cpp" } },
    -- { "stevearc/overseer.nvim" },
    -- { "vim-pandoc/vim-pandoc-syntax" },
    -- { "vim-pandoc/vim-pandoc" },
    {
        "knubie/vim-kitty-navigator",
        init = function()
            vim.g.kitty_navigator_no_mappings = 1
        end,
    },
    { "LunarVim/bigfile.nvim", config = true },
    { "gbprod/stay-in-place.nvim", config = true },
    { "bullets-vim/bullets.vim", lazy = true, ft = { "markdown", "pandoc" } },
    {
        "Mofiqul/vscode.nvim",
        lazy = false,
        priority = 1000,
        config = function()
            vim.cmd([[colorscheme vscode]])
        end,
    },
    { "numToStr/Comment.nvim", opts = {
        ignore = "^$",
    } },
    {
        "moll/vim-bbye",
        keys = {
            { "<leader>x", ":Bdelete<CR>", desc = "Delete buffer" }, -- Bdelete
        },
    },
    {
        "folke/todo-comments.nvim",
        event = "VimEnter",
        dependencies = { "nvim-lua/plenary.nvim" },
        opts = { signs = false },
    },
    -- {
    --     "echasnovski/mini.nvim",
    --     config = function()
    --         require("mini.ai").setup({ n_lines = 500 })
    --         require("mini.surround").setup()
    --     end,
    -- },
    {
        "dhruvasagar/vim-table-mode",
        init = function()
            vim.g.table_mode_corner = "|"
        end,
    },
    {
        "aserowy/tmux.nvim",
        opts = {
            copy_sync = {
                enable = false,
            },
            navigation = {
                cycle_navigation = false,
                -- disables default keybindings (C-hjkl) for normal mode
                enable_default_keybindings = false,
            },
            resize = {
                -- disables default keybindings (A-hjkl) for normal mode
                enable_default_keybindings = false,
            },
            swap = {
                -- disables default keybindings (C-A-hjkl) for normal mode
                enable_default_keybindings = false,
            },
        },
    },
    {
        "mbbill/undotree",
        init = function()
            vim.g.undotree_WindowLayout = 3
        end,
    },
    {
        "stevearc/dressing.nvim",
        opts = {
            input = {
                enabled = false,
            },
        },
    },
    {
        "tpope/vim-speeddating",
        config = function()
            vim.cmd([[
SpeedDatingFormat %d%[/-\\.]%m%1%Y
SpeedDatingFormat %d%[/-\\.]%m%1%Y +%H:%M
SpeedDatingFormat %d%[/-\\.]%m%1%Y +%H:%M:%S
SpeedDatingFormat %d%[/-\\.]%m%1%Y+%H:%M
SpeedDatingFormat %d%[/-\\.]%m%1%Y+%H:%M:%S
SpeedDatingFormat %d%[/-\\.]%m%1%Y %H:%M
SpeedDatingFormat %d%[/-\\.]%m%1%Y %H:%M:%S
SpeedDatingFormat %H:%M
SpeedDatingFormat %H:%M:%S
SpeedDatingFormat %H %M
SpeedDatingFormat %H %M %S
        ]])
        end,
    },
    {
        "andymass/vim-matchup",
        setup = function()
            vim.g.matchup_matchparen_offscreen = { method = "popup" }
        end,
    },
    {
        "jbyuki/nabla.nvim",
        lazy = true,
        ft = { "markdown", "vimwiki", "tex", "pandoc" },
        keys = {
            {
                "<leader>na",
                function()
                    require("nabla").popup()
                end,
                desc = "Nabla popup",
            },
        },
    },
    {
        "GCBallesteros/jupytext.nvim",
        ft = { "markdown", "vimwiki", "pandoc" },
        opts = {
            style = "hydrogen",
            output_extension = "auto", -- don't change
            force_ft = nil, -- don't change
            custom_language_formatting = {
                python = {
                    extension = "qmd",
                    style = "quarto",
                    force_ft = "quarto",
                },
            },
        },
    },
    {
        "danymat/neogen",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        keys = {
            {
                "<Leader>nf",
                function()
                    require("neogen").generate()
                end,
                desc = "Neogen generate",
            },
        },
        opts = { snippet_engine = "luasnip" },
    },
    {
        "3rd/image.nvim",
        ft = { "markdown", "vimwiki", "pandoc" },
        dependencies = { "leafo/magick" },
        opts = {
            backend = "kitty",
            integrations = {
                markdown = {
                    enabled = true,
                    only_render_image_at_cursor = true,
                    filetypes = { "markdown", "vimwiki", "pandoc" },
                },
            },
            window_overlap_clear_enabled = true,
        },
    },
    {
        "HakonHarnes/img-clip.nvim",
        lazy = true,
        cmd = { "PasteImage" },
        opts = {
            default = {
                dir_path = "res",
                file_name = "%d.%m.%Y-%H-%M-%S",
                extension = "png",
            },
        },
        keys = {
            { "<leader>pp", ":PasteImage<CR>", desc = "Paste image from system clipboard" },
        },
    },
    {
        "hedyhli/outline.nvim",
        lazy = true,
        cmd = { "Outline", "OutlineOpen" },
        opts = {
            outline_window = {
                position = "right",
            },
            symbols = {
                icon_source = "lspkind",
            },
        },
    },
    {
        "iamcco/markdown-preview.nvim",
        lazy = true,
        cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
        ft = { "markdown" },
        build = function(plugin)
            if vim.fn.executable("npx") then
                vim.cmd("!cd " .. plugin.dir .. " && cd app && npx --yes yarn install")
            else
                vim.cmd([[Lazy load markdown-preview.nvim]])
                vim.fn["mkdp#util#install"]()
            end
        end,
        init = function()
            if vim.fn.executable("npx") then
                vim.g.mkdp_filetypes = { "markdown" }
            end
        end,
    },
    {
        "MeanderingProgrammer/render-markdown.nvim",
        ft = { "markdown", "vimwiki", "pandoc", "quarto" },
        dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
        ---@module 'render-markdown'
        ---@type render.md.UserConfig
        opts = {
            -- file_types = { "markdown", "vimwiki", "pandoc", "quarto" },
            render_modes = { "n", "c", "t" },
            code = {
                style = "language",
                border = "thick",
            },
        },
        init = function()
            if vim.fn.executable("ldconfig -p | grep -q libtexprintf") == 1 then
                vim.notify("render-markdown: libtexprintf not found.", vim.log.levels.WARN)
            end
            if vim.fn.executable("python3 -c 'import pylatexenc'") == 1 then
                vim.notify("render-markdown: pylatexenc not found.", vim.log.levels.WARN)
            end
        end,
    },
    {
        "jghauser/auto-pandoc.nvim",
        lazy = true,
        ft = "markdown",
        dependencies = { "nvim-lua/plenary.nvim" },
        config = function()
            vim.api.nvim_create_user_command("AutoPandoc", function()
                require("auto-pandoc").run_pandoc()
            end, {})
        end,
    },
    {
        "michaelb/sniprun",
        lazy = true,
        cmd = { "SnipRun" },
        cond = function()
            return vim.bo.filetype ~= "quarto"
        end,
        build = "sh ./install.sh",
        keys = {
            { "<leader>r", "<Plug>SnipRun", mode = "v", desc = "Run code" },
            { "<leader>rr", "<Plug>SnipRun", desc = "Run code" },
            { "<leader>rc", "<Plug>SnipClose", desc = "Close code" },
            {
                "<F3>",
                ":let b:caret=winsaveview() <CR> | :%SnipRun <CR>| :call winrestview(b:caret) <CR>",
                desc = "Run code",
            },
        },
    },
    {
        "catgoose/nvim-colorizer.lua",
        event = "BufReadPre",
        opts = {
            options = {
                parsers = {
                    css = true, -- preset: enables names, hex, rgb, hsl, oklch, css_var
                    css_fn = true, -- preset: enables rgb, hsl, oklch
                    names = {
                        enable = true, -- enable named colors (e.g. "Blue")
                        lowercase = true, -- match lowercase names
                        camelcase = true, -- match CamelCase names (e.g. "LightBlue")
                        uppercase = false, -- match UPPERCASE names
                        strip_digits = false, -- ignore names with trailing digits (e.g. "blue3")
                        custom = false, -- custom name-to-hex mappings; table|function|false
                        extra_word_chars = "-", -- extra chars treated as part of color name
                    },
                    hex = {
                        default = true, -- default value for unset format keys (see above)
                        rgb = true, -- #RGB (3-digit)
                        rgba = true, -- #RGBA (4-digit)
                        rrggbb = true, -- #RRGGBB (6-digit)
                        rrggbbaa = false, -- #RRGGBBAA (8-digit)
                        hash_aarrggbb = false, -- #AARRGGBB (QML-style, alpha first)
                        aarrggbb = false, -- 0xAARRGGBB
                        no_hash = false, -- hex without '#' at word boundaries
                    },
                    rgb = { enable = true }, -- rgb()/rgba() functions
                    hsl = { enable = true }, -- hsl()/hsla() functions
                    oklch = { enable = true }, -- oklch() function
                    hwb = { enable = true }, -- hwb() function (CSS Color Level 4)
                    lab = { enable = true }, -- lab() function (CIE Lab)
                    lch = { enable = true }, -- lch() function (CIE LCH)
                    css_color = { enable = true }, -- color() function (srgb, display-p3, a98-rgb, etc.)
                    tailwind = {
                        enable = true, -- parse Tailwind color names
                        update_names = false, -- feed LSP colors back into name parser (requires both enable + lsp.enable)
                        lsp = { -- accepts boolean, true is shortcut for { enable = true, disable_document_color = true }
                            enable = false, -- use Tailwind LSP documentColor
                            disable_document_color = true, -- auto-disable vim.lsp.document_color on attach
                        },
                    },
                    sass = {
                        enable = true, -- parse Sass color variables
                        parsers = { css = true }, -- parsers for resolving variable values
                        variable_pattern = "^%$([%w_-]+)", -- Lua pattern for variable names
                    },
                    xterm = { enable = true }, -- xterm 256-color codes (#xNN, \e[38;5;NNNm)
                    ls_colors = { enable = true }, -- LS_COLORS/SGR snippets (e.g. =38;5;196, =48;2;0;0;255)
                    xcolor = { enable = true }, -- LaTeX xcolor expressions (e.g. red!30)
                    hsluv = { enable = true }, -- hsluv()/hsluvu() functions
                    css_var_rgb = { enable = true }, -- CSS vars with R,G,B (e.g. --color: 240,198,198)
                    css_var = {
                        enable = true, -- resolve var(--name) references to their defined color
                        parsers = { css = true }, -- parsers for resolving variable values
                    },
                    custom = {}, -- list of custom parser definitions
                },
            },
        },
    },
    { "73/vim-klog" },
}
