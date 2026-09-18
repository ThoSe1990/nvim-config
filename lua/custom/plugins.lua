-- lua language server: brew install lua-language-server
-- typescript language server: npm install -g typescript
--                             npm install -g typescript-language-server typescript
-- python langugae server: npm install -g pyright
-- editorconfig: brew install editorconfig 
-- riggrep for find strings in all files: brew install ripgrep

local plugins = {  
   {
    "MagicDuck/grug-far.nvim",
    cmd = "GrugFar",
    config = function()
      require("grug-far").setup({
        windowCreationCommand = "topleft vertical split",
        windowWidth = 40,
        openTargetWindow = {
          preferredLocation = "right",
        },
        keymaps = {
          -- <Tab>/<S-Tab> jump between fields in insert mode,
          -- <C-n>/<C-p> do the same in normal mode (leaving <Tab>/<S-Tab>
          -- free there for buffer-cycling keymaps)
          nextInput = { n = "<C-n>", i = "<Tab>" },
          prevInput = { n = "<C-p>", i = "<S-Tab>" },
        },
    })
    end,
  },
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "nvim-tree/nvim-web-devicons", -- optional, but recommended
    },
    lazy = false, -- neo-tree will lazily load itself
    opts = {
      window = {
        position = "left",
        width = 70,
      },
      event_handlers = {
        {
          event = "neo_tree_buffer_enter",
          handler = function(arg)
            vim.cmd [[
              setlocal relativenumber
            ]]
          end,
        },
      },
    },
  },
  {
    'numToStr/Comment.nvim',
    mappings = {
        basic = true,
        extra = true,
    },
  },
  {
    "stevearc/oil.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    lazy = false,
    config = function()
      require("oil").setup({
        default_file_explorer = true,
        use_default_keymaps = false,
        view_options = {
          show_hidden = true,
        },
        float = {
          padding = 2,
          max_width = 90,
          max_height = 30,
          border = "rounded",
        },
      })
    end,
  },
  {
    "mfussenegger/nvim-dap",
    config = function()
      require("custom.configs.dap")
    end,
  },
  {
    "rcarriga/nvim-dap-ui",
    dependencies = { "mfussenegger/nvim-dap" },
  },
  {
    "theHamsta/nvim-dap-virtual-text",
    dependencies = { "mfussenegger/nvim-dap" },
    config = true,
  },
  {
    "nvimtools/none-ls.nvim",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      local null_ls = require("null-ls")
      local augroup = vim.api.nvim_create_augroup("LspFormatting", { clear = true })

      null_ls.setup({
        sources = {
          null_ls.builtins.formatting.clang_format.with({
            filetypes = { "c", "cc", "cpp", "h", "hpp" },
          }),
        },
        on_attach = function(client, bufnr)
          if client.supports_method("textDocument/formatting") then
            vim.api.nvim_clear_autocmds({ group = augroup, buffer = bufnr })
            vim.api.nvim_create_autocmd("BufWritePre", {
              group = augroup,
              buffer = bufnr,
              callback = function()
                vim.lsp.buf.format({
                  bufnr = bufnr,
                  filter = function(c)
                    return c.name == "null-ls"
                  end,
                })
              end,
            })
          end
        end,
      })
    end,
  },
  {
    "sindrets/diffview.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    lazy = false,
    enabled = true,
  },
  {
    "tpope/vim-fugitive",
  },
  {
    -- install ripgrep: 
    -- https://github.com/BurntSushi/ripgrep#installation
    -- brew install ripgrep
    -- sudo apt-get install ripgrep
    "nvim-telescope/telescope.nvim"
  },
  {
    "rbong/vim-flog",
    lazy = true,
    cmd = { "Flog", "Flogsplit", "Floggit" },
    dependencies = {
      "tpope/vim-fugitive",
    },
  },
  {
    "akinsho/toggleterm.nvim",
        cmd = "ToggleTerm",
        config = function()
          require("toggleterm").setup{
            size = 20,
            open_mapping = [[<c-\>]],
            hide_numbers = true,
            shade_filetypes = {},
            shade_terminals = true,
            shading_factor = 2,
            start_in_insert = true,
            insert_mappings = true,
            terminal_mappings = true,
            persist_size = true,
            direction = 'horizontal',
            close_on_exit = true,
            shell = vim.o.shell,
            float_opts = {
              border = 'curved',
              winblend = 3,
              highlights = {
                border = "Normal",
                background = "Normal",
              },
            },
          }
        end
  },
  {
    "danielfalk/smart-open.nvim",
    branch = "0.2.x",
    config = function()
      require("telescope").load_extension("smart_open")
    end,
    dependencies = {
      {"kkharji/sqlite.lua"},
    }
  },
  {
    "nvim-neotest/nvim-nio",
  },
  {
    "neovim/nvim-lspconfig",
    config = function()
      require "plugins.configs.lspconfig"
      require "custom.configs.lspconfig"
    end,
    opts = {
      servers = {
        clangd = {
          mason = false,
        },
      },
    },
  },
  {
    "williamboman/mason.nvim",
    opts = {
      ensure_installed = {
        "clangd",
        "cpptools",
        "clang-format",
        "typescript-language-server",
        "qmljs",
        "javascript",
        "typescript",
      }
    }
  },
  {
    "folke/todo-comments.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    lazy = false,
    enabled = true,
    config = function()
        require("todo-comments").setup {
          keywords = {
            FIX = {
                icon = " ", -- icon used for the sign, and in search results
                color = "error", -- can be a hex color, or a named color (see below)
                alt = { "FIXME", "BUG", "FIXIT", "ISSUE" }, -- a set of other keywords that all map to this FIX keywords
                -- signs = false, -- configure signs for some keywords individually
            },
            TODO = { icon = " ", color = "info" },
            HACK = { icon = " ", color = "warning" },
            WARN = { icon = " ", color = "warning", alt = { "WARNING", "XXX" } },
            PERF = { icon = " ", alt = { "OPTIM", "PERFORMANCE", "OPTIMIZE" } },
            NOTE = { icon = " ", color = "hint", alt = { "INFO" } },
        },
      }
    end,
  },
  {
    "lewis6991/gitsigns.nvim",
    config = function()
      require('gitsigns').setup {
        signs = {
          add          = { text = '┃' },
          change       = { text = '┃' },
          delete       = { text = '_' },
          topdelete    = { text = '‾' },
          changedelete = { text = '~' },
          untracked    = { text = '┆' },
        },
        signs_staged = {
          add          = { text = '┃' },
          change       = { text = '┃' },
          delete       = { text = '_' },
          topdelete    = { text = '‾' },
          changedelete = { text = '~' },
          untracked    = { text = '┆' },
        },
        signs_staged_enable = true,
        signcolumn = true,  -- Toggle with `:Gitsigns toggle_signs`
        current_line_blame = true,
        sign_priority = 6,
        update_debounce = 100,
        status_formatter = nil,
      }
    end
  },
  {
    "gpanders/editorconfig.nvim"
  },
  {
    'shellRaining/hlchunk.nvim',
    lazy = false,
    config = function()
      require('hlchunk').setup({
        chunk = {
          enable = true,
          use_treesitter = false, -- enables treesitter integration
          duration = 0,
          delay = 0,
          style = {
            { fg = "#6082B6" },
            { fg = "#c21f30" },
          },
          chars = {
              horizontal_line = "─",
              vertical_line = "│",
              left_top = "╭",
              left_bottom = "╰",
              right_arrow = "─",
          },
        },
        indent = {
          enable = false, -- disables indent highlighting
        },
        line_num = {
          enable = true, -- disables line number highlighting
          style = {
            { fg = "#6082B6" },
            { fg = "#c21f30" },
          },
        },
        blank = {
          enable = false, -- disables blank line highlighting
        },
      })
    end
  },
  {
    "HiPhish/rainbow-delimiters.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      local rainbow_delimiters = require("rainbow-delimiters")

      vim.g.rainbow_delimiters = {
        strategy = {
          [""] = rainbow_delimiters.strategy.global,
        },
        query = {
          [""] = "rainbow-delimiters",
        },
        highlight = {
          "RainbowDelimiterRed",
          "RainbowDelimiterYellow",
          "RainbowDelimiterBlue",
          "RainbowDelimiterOrange",
          "RainbowDelimiterGreen",
          "RainbowDelimiterViolet",
          "RainbowDelimiterCyan",
        },
      }
    end,
  },
}
return plugins


