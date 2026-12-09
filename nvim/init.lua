-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out,                            "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

vim.g.mapleader = " " -- Make sure to set `mapleader` before lazy so your mappings are correct

-- Disable netrw in favor of nvim-tree
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

require("lazy").setup({
  "nvim-lua/plenary.nvim", -- Utility
  "MunifTanjim/nui.nvim",  -- UI
  'b0o/schemastore.nvim',  -- JSON schema access
  {
    "folke/tokyonight.nvim",
    lazy = false,    -- make sure we load this during startup if it is your main colorscheme
    priority = 1000, -- make sure to load this before all the other start plugins
    config = function()
      -- load the colorscheme here
      vim.cmd([[colorscheme tokyonight-storm]])
    end,
  },
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    ---@type snacks.Config
    opts = {
      bigfile = { enabled = true },
      dashboard = { enabled = true },
      explorer = { enabled = false },
      image = { enabled = true },
      indent = { enabled = true },
      input = { enabled = true },
      notifier = {
        enabled = false,
        timeout = 3000,
      },
      notify = { enabled = true },
      picker = { enabled = false },
      profiler = { enabled = true },
      quickfile = { enabled = true },
      scope = { enabled = true },
      scroll = { enabled = false },
      statuscolumn = { enabled = true },
      terminal = { enabled = true },
      words = { enabled = true },
      styles = {
        notification = {
          -- wo = { wrap = true } -- Wrap notifications
        }
      },
    },
  },
  -- TreeSitter section
  {
    "nvim-treesitter/nvim-treesitter",
    branch = 'main', -- Using the main branch
    build = ":TSUpdate",
  },
  -- LSP section
  "neovim/nvim-lspconfig", -- Server definitions for vim.lsp.config
  {
    "rachartier/tiny-code-action.nvim",
    dependencies = {
      { "nvim-lua/plenary.nvim" },
      { "nvim-telescope/telescope.nvim" },
    },
    event = "LspAttach",
    config = function()
      require('tiny-code-action').setup()
    end
  },
  {
    'linrongbin16/lsp-progress.nvim',
    config = function()
      require('lsp-progress').setup()
    end
  },
  -- Editing support
  {
    'windwp/nvim-autopairs',
    event = "InsertEnter",
    opts = {} -- this is equalent to setup({}) function
  },
  {
    'echasnovski/mini.ai',
    version = false,
    opts = {},
  },
  {
    "hrsh7th/nvim-cmp",
    -- load cmp on InsertEnter
    event = { "InsertEnter", "CmdlineEnter" },
    -- these dependencies will only be loaded when cmp loads
    -- dependencies are always lazy-loaded unless specified otherwise
    dependencies = {
      'hrsh7th/cmp-nvim-lsp',                -- LSP completaion
      'hrsh7th/cmp-buffer',                  -- Buffer completion
      'hrsh7th/cmp-path',                    -- Path completion
      'hrsh7th/cmp-cmdline',                 -- Command line completion
      'hrsh7th/cmp-nvim-lsp-signature-help', --  Function signatures
      'petertriho/cmp-git',                  -- Git completion
      "L3MON4D3/LuaSnip",                    -- Snippet engine
      'saadparwaiz1/cmp_luasnip',            -- Snippets completion
      'ray-x/cmp-treesitter',                -- TreeSitter completion
      'quangnguyen30192/cmp-nvim-tags',      -- ctags completion
      'onsails/lspkind.nvim',                -- Show pictograms
      "xzbdmw/colorful-menu.nvim",           -- Colorful menu
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")
      cmp.setup({
        snippet = {
          -- REQUIRED - you must specify a snippet engine
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end
        },
        mapping = cmp.mapping.preset.insert({
          ['<C-b>'] = cmp.mapping.scroll_docs(-4),
          ['<C-f>'] = cmp.mapping.scroll_docs(4),
          ['<C-Space>'] = cmp.mapping.complete(),
          ['<C-e>'] = cmp.mapping.abort(),
          ['<CR>'] = cmp.mapping.confirm({ select = false }), -- Accept currently selected item. Set `select` to `false` to only confirm explicitly selected items.
          ['<C-k>'] = cmp.mapping(function(fallback)
            if luasnip.expand_or_jumpable() then
              luasnip.expand_or_jump()
            else
              fallback()
            end
          end, { "i", "s" })
        }),
        sources = cmp.config.sources({
          { name = 'nvim_lsp' },
          { name = 'luasnip' }, -- For ultisnips users.
          { name = 'nvim_lsp_signature_help' },
        }, {
          { name = 'treesitter' },
        }, {
          {
            name = 'buffer',
            option = {
              get_bufnrs = function()
                return vim.api.nvim_list_bufs()
              end
            }
          },
          { name = 'tags' },
          { name = 'lazydev', group_index = 0 }
        })
      })
      cmp.setup.filetype('ruby', {
        sources = cmp.config.sources({
          { name = 'nvim_lsp' },
          { name = 'luasnip' },
        }, {
          { name = 'treesitter' },
        }, {
          {
            name = 'buffer',
            option = {
              get_bufnrs = function()
                return vim.api.nvim_list_bufs()
              end
            }
          },
          { name = 'tags' },
        })
      })

      -- Set configuration for specific filetype.
      cmp.setup.filetype('gitcommit', {
        sources = cmp.config.sources({
          { name = 'cmp_git' }, -- You can specify the `cmp_git` source if you were installed it.
        }, {
          { name = 'buffer' },
        })
      })

      -- Use buffer source for `/` (if you enabled `native_menu`, this won't work anymore).
      cmp.setup.cmdline('/', {
        mapping = cmp.mapping.preset.cmdline(),
        sources = {
          { name = 'buffer' },
        }
      })

      -- Use cmdline & path source for ':' (if you enabled `native_menu`, this won't work anymore).
      cmp.setup.cmdline(':', {
        mapping = cmp.mapping.preset.cmdline(),
        sources = cmp.config.sources({
          { name = 'path' }
        }, {
          { name = 'cmdline' },
        })
      })

      cmp.setup {
        formatting = {
          fields = { "kind", "abbr", "menu" },

          format = function(entry, vim_item)
            local kind = require("lspkind").cmp_format({
              mode = "symbol_text",
            })(entry, vim.deepcopy(vim_item))
            local highlights_info = require("colorful-menu").cmp_highlights(entry)

            -- if highlight_info==nil, which means missing ts parser, let's fallback to use default `vim_item.abbr`.
            -- What this plugin offers is two fields: `vim_item.abbr_hl_group` and `vim_item.abbr`.
            if highlights_info ~= nil then
              vim_item.abbr_hl_group = highlights_info.highlights
              vim_item.abbr = highlights_info.text
            end
            local strings = vim.split(kind.kind, "%s", { trimempty = true })
            vim_item.kind = " " .. (strings[1] or "") .. " "
            vim_item.menu = ""

            return vim_item
          end,
        }
      }
    end
  },
  {
    "L3MON4D3/LuaSnip",
    version = "2.*",
    event = "InsertEnter",
    -- install jsregexp (optional!).
    build = "make install_jsregexp",
    dependencies = { "rafamadriz/friendly-snippets" },
    config = function()
      require('luasnip').filetype_extend("ruby", { "rails" })
      require("luasnip.loaders.from_vscode").lazy_load()
    end,
  },
  {
    'kevinhwang91/nvim-ufo', -- Folding
    dependencies = { 'kevinhwang91/promise-async' },
    config = function()
      -- Copied from its README
      local handler = function(virtText, lnum, endLnum, width, truncate)
        local newVirtText = {}
        local suffix = (' 󰁂 %d '):format(endLnum - lnum)
        local sufWidth = vim.fn.strdisplaywidth(suffix)
        local targetWidth = width - sufWidth
        local curWidth = 0
        for _, chunk in ipairs(virtText) do
          local chunkText = chunk[1]
          local chunkWidth = vim.fn.strdisplaywidth(chunkText)
          if targetWidth > curWidth + chunkWidth then
            table.insert(newVirtText, chunk)
          else
            chunkText = truncate(chunkText, targetWidth - curWidth)
            local hlGroup = chunk[2]
            table.insert(newVirtText, { chunkText, hlGroup })
            chunkWidth = vim.fn.strdisplaywidth(chunkText)
            -- str width returned from truncate() may less than 2nd argument, need padding
            if curWidth + chunkWidth < targetWidth then
              suffix = suffix .. (' '):rep(targetWidth - curWidth - chunkWidth)
            end
            break
          end
          curWidth = curWidth + chunkWidth
        end
        table.insert(newVirtText, { suffix, 'MoreMsg' })
        return newVirtText
      end
      require('ufo').setup {
        provider_selector = function(bufnr, filetype, buftype)
          return { 'treesitter', 'indent' }
        end,
        fold_virt_text_handler = handler,
        close_fold_kinds_for_ft = {
          default = { 'comment', 'imports' }
        }
      }
    end
  },
  -- Telescope
  {
    'nvim-telescope/telescope-fzf-native.nvim', -- Faster sort
    build = 'make'
  },
  {
    'nvim-telescope/telescope.nvim',
    branch = 'master',
    dependencies = {
      'nvim-lua/plenary.nvim',
      "debugloop/telescope-undo.nvim",
      {
        "nvim-telescope/telescope-live-grep-args.nvim",
        -- This will not install any breaking changes.
        -- For major updates, this must be adjusted manually.
        version = "^1.0.0",
      },
    },
    config = function()
      local telescope = require('telescope')
      telescope.setup {
        extensions = {
          fzf = {
            fuzzy = true,                   -- false will only do exact matching
            override_generic_sorter = true, -- override the generic sorter
            override_file_sorter = true,    -- override the file sorter
            case_mode = "smart_case",       -- or "ignore_case" or "respect_case"
            -- the default case_mode is "smart_case"
          },
          undo = {
            -- Configurations here
          }
        },
        pickers = {
          find_files = {
            find_command = function()
              return { "rg", "--files", "--hidden", "--glob", "!.git" }
            end
          }
        },
      }
      telescope.load_extension("undo")
      telescope.load_extension('fzf')
      telescope.load_extension("live_grep_args")
    end
  },
  -- UI section
  {
    "utilyre/barbecue.nvim", -- VSCode like winbar
    name = "barbecue",
    version = "*",
    dependencies = {
      "SmiteshP/nvim-navic",
      "nvim-tree/nvim-web-devicons", -- optional dependency
    },
    opts = {
      theme = 'tokyonight',
    },
  },
  {
    'nvim-lualine/lualine.nvim',     -- statusline
    dependencies = {
      "nvim-tree/nvim-web-devicons", -- optional dependency
      "okuramasafumi/rspec-current.vim",
      'AndreM222/copilot-lualine',
    },
    config = function()
      require("lualine").setup {
        sections = {
          lualine_c = {
            function()
              -- invoke `progress` here.
              return require('lsp-progress').progress()
            end,
          },
          lualine_x = { { 'copilot', show_colors = true }, 'filetype' },
        },
        options = {
          theme = 'tokyonight',
        }
      }
    end
  },
  {
    'akinsho/bufferline.nvim',
    version = "*",
    dependencies = 'nvim-tree/nvim-web-devicons'
  },
  {
    'rmagatti/goto-preview',
    config = function()
      require('goto-preview').setup {
        default_mappings = true
      }
    end
  },
  {
    'nvim-pack/nvim-spectre', -- Search and replace
    build = "build.sh",
    lazy = true,
    cmd = "Spectre",
    config = function()
      require('spectre').setup({
        default = {
          replace = {
            cmd = "oxi"
          }
        }
      })
    end,
  },
  {
    'petertriho/nvim-scrollbar',
    config = function()
      require('scrollbar').setup()
    end,
  },
  {
    'kevinhwang91/nvim-bqf',
    ft = { "qf" },
  },
  -- Debugging
  {
    "mfussenegger/nvim-dap",
    config = function()
      require("dapui").setup()
    end,
    ft = { "ruby", "javascript", "typescript" },
    dependencies = {
      "suketa/nvim-dap-ruby",
      "rcarriga/nvim-dap-ui",
      "theHamsta/nvim-dap-virtual-text",
    },
  },
  {
    "folke/trouble.nvim",
    opts = {},
    dependencies = { "nvim-tree/nvim-web-devicons" }
  },
  {
    "andrewferrier/debugprint.nvim",
    opts = {},
    version = "*", -- Remove if you DON'T want to use the stable version
  },
  -- Testing
  {
    'nvim-neotest/neotest',
    lazy = true,
    event = "VeryLazy",
    dependencies = {
      "nvim-neotest/nvim-nio",
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
      "antoinemadec/FixCursorHold.nvim",
      "olimorris/neotest-rspec",
      'zidhuss/neotest-minitest',
    },
    config = function()
      require('neotest').setup({
        adapters = {
          require("neotest-rspec"),
          require('neotest-minitest'),
        }
      })
    end
  },
  -- Ruby
  {
    "okuramasafumi/rspec-current.vim",
    ft = "ruby"
  },
  "pocke/rbs.vim",          -- Including filetype detector
  "slim-template/vim-slim", -- Slim template
  {
    'okuramasafumi/ruby-lsp.nvim',
    dependencies = {
      'nvim-lua/plenary.nvim',
    },
    branch = 'codelens-deprecation',
    opts = {
      use_launcher = false,
      autodetect_tools = true
    },
  },
  "hallison/vim-rdoc", -- RDoc syntax highlighting
  -- JavaScript/TypeScript
  "MaxMEllon/vim-jsx-pretty",
  { 'dmmulroy/ts-error-translator.nvim' }, -- Better TypeScript error message
  {
    "pmizio/typescript-tools.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
  },
  -- Git
  {
    'NeogitOrg/neogit', -- Git interface
    lazy = true,
    event = "VeryLazy",
    dependencies = {
      'nvim-lua/plenary.nvim',
      "sindrets/diffview.nvim"
    },
    opts = {
      integration = {
        diffview = true
      }
    }
  },
  {
    "lewis6991/gitsigns.nvim", -- Sign with Git status
    config = function()
      require("gitsigns").setup()
      require("scrollbar.handlers.gitsigns").setup()
    end,
  },
  {
    "esmuellert/codediff.nvim", -- Code review environment
    cmd = "CodeDiff",
  },
  {
    'ruifm/gitlinker.nvim', -- Permalink to GitHub and others
    dependencies = 'nvim-lua/plenary.nvim',
    config = function()
      require("gitlinker").setup()
    end
  },
  {
    "FabijanZulj/blame.nvim", -- Git blame, sidebar style
    config = function()
      require("blame").setup()
    end
  },
  -- AI
  {
    "olimorris/codecompanion.nvim",
    version = "^19.0.0",
    opts = {
      adapters = {
        acp = {
          codex = function()
            return require("codecompanion.adapters").extend("codex", {
              defaults = {
                auth_method = "chat-gpt",
              },
            })
          end,
        },
      },
      interactions = {
        chat = {
          adapter = "copilot",
        },
      },
    },
    config = function(_, opts)
      -- v19 resolves built-in aliases before custom prompts with the same alias.
      local library = require("codecompanion.prompt_library")
      local load_builtins = library.load_builtins
      library.load_builtins = function(context)
        local prompts = load_builtins(context)
        for _, prompt in ipairs(prompts) do
          if prompt.opts.alias == "explain" then
            prompt.opts.adapter = { name = "copilot", model = "claude-haiku-5.5" }
          end
        end
        return prompts
      end
      require("codecompanion").setup(opts)
    end,
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
  },
  {
    "zbirenbaum/copilot.lua", -- copilot
    cmd = "Copilot",
    event = "InsertEnter",
    config = function()
      require("copilot").setup({
        suggestion = {
          auto_trigger = true,
          keymap = {
            accept = "<Tab>"
          }
        },
        copilot_node_command = "/opt/homebrew/opt/node@24/bin/node",
      })
    end,
  },
  -- Misc section
  {
    "folke/which-key.nvim", -- Key bindings
    event = "VeryLazy",
    init = function()
      vim.o.timeout = true
      vim.o.timeoutlen = 300
    end
  },
  {
    "iamcco/markdown-preview.nvim",
    build = function() vim.fn["mkdp#util#install"]() end,
  },
  {
    "obsidian-nvim/obsidian.nvim",
    version = "*", -- recommended, use latest release instead of latest commit
    lazy = true,
    -- ft = "markdown",
    -- Replace the above line with this if you only want to load obsidian.nvim for markdown files in your vault:
    event = {
      -- If you want to use the home shortcut '~' here you need to call 'vim.fn.expand'.
      -- E.g. "BufReadPre " .. vim.fn.expand "~" .. "/my-vault/*.md"
      -- refer to `:h file-pattern` for more examples
      "BufReadPre " .. vim.fn.expand "~" .. "/Obsidian/*.md",
      "BufNewFile " .. vim.fn.expand "~" .. "/Obsidian/*.md",
    },
    dependencies = {
      -- Required.
      "nvim-lua/plenary.nvim",

      -- see above for full list of optional dependencies ☝️
    },
    ---@module 'obsidian'
    ---@type obsidian.config.ClientOpts
    opts = {
      workspaces = {
        {
          name = "main",
          path = "~/Obsidian/iCloudVault",
        },
      },

      picker = {
        -- Set your preferred picker. Can be one of 'telescope.nvim', 'fzf-lua', 'mini.pick' or 'snacks.pick'.
        name = "telescope.nvim",
        -- Optional, configure key mappings for the picker. These are the defaults.
        -- Not all pickers support all mappings.
        note_mappings = {
          -- Create a new note from your query.
          new = "<C-x>",
          -- Insert a link to the selected note.
          insert_link = "<C-l>",
        },
        tag_mappings = {
          -- Add tag(s) to current note.
          tag_note = "<C-x>",
          -- Insert a tag at the current location.
          insert_tag = "<C-l>",
        },
      },

      -- see below for full list of options 👇
    },
  },
  {
    'mrjones2014/smart-splits.nvim',
    version = '>=1.0.0',
    config = function()
      local ss = require("smart-splits")
      local wk = require("which-key")
      wk.add({
        { "<C-h>", ss.move_cursor_left,  desc = "Move cursor left" },
        { "<C-j>", ss.move_cursor_down,  desc = "Move cursor down" },
        { "<C-k>", ss.move_cursor_up,    desc = "Move cursor up" },
        { "<C-l>", ss.move_cursor_right, desc = "Move cursor right" },
      })
    end
  },
  "wsdjeg/vim-fetch",    -- Line number and column number
  'jghauser/mkdir.nvim', -- Create directory when it's missing
  {
    "kylechui/nvim-surround",
    version = "*", -- Use for stability; omit to use `main` branch for the latest features
    event = "VeryLazy",
    config = function()
      require("nvim-surround").setup({
        -- Configuration here, or leave empty to use defaults
      })
    end
  },
  {
    "ethanholz/nvim-lastplace", -- Restore last cursor position
    config = function()
      require("nvim-lastplace").setup {}
    end
  },
  {
    "m4xshen/hardtime.nvim", -- Good habits
    dependencies = { "MunifTanjim/nui.nvim", "nvim-lua/plenary.nvim" },
    opts = {},
  },
  {
    'stevearc/oil.nvim', -- File explorer
    opts = {},
    -- Optional dependencies
    dependencies = { "nvim-tree/nvim-web-devicons" },
  },
  "direnv/direnv.vim",   -- direnv integration
  {
    "uga-rosa/ccc.nvim", -- Color utility
    opts = {
      highlighter = {
        auto_enable = true,
        lsp = true,
      },
    }
  },
  -- {
  --   'Sam-programs/cmdline-hl.nvim', -- Highlight cmdline
  --   event = 'VimEnter',
  --   opts = {}
  -- },
  {
    "CRAG666/code_runner.nvim",
    config = function()
      require("code_runner").setup {}
      local wk = require("which-key")
      wk.add({
        { '<leader>rc', ':RunCode<CR>', desc = "Runs based on file type, first checking if belongs to project, then if filetype mapping exists" },
        { '<leader>rf', ':RunFile<CR>', desc = "Run the current file (optionally you can select an opening mode)." },
      })
    end
  },
  {
    "mistricky/codesnap.nvim", -- Take screenshots
    tag = "v1.6.3",
    opts = {
      bg_x_padding = 64,
      bg_y_padding = 32,
      save_path = "~/codesnap/"
    }
  },
  {
    "folke/lazydev.nvim", -- Lua development
    ft = "lua",           -- only load on lua files
    opts = {
      library = {
        -- See the configuration section for more details
        -- Load luvit types when the `vim.uv` word is found
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
      },
    },
  },
  {
    "folke/todo-comments.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {}
  },
  {
    "OXY2DEV/helpview.nvim", -- Nicer help
    lazy = false
  },
  {
    'google/vim-jsonnet', -- Jsonnet support
  }
})

-- Misc
vim.opt.termguicolors = true -- True color
vim.opt.number = true        -- Current line has 0 relative number so showing absolute number
vim.opt.foldenable = true
vim.opt.foldlevel = 99       -- For ufo
vim.opt.foldlevelstart = 99  -- For ufo
vim.opt.expandtab = true     -- Insert whitespaces with tabb key
vim.opt.tabstop = 2          -- Tab is 2 whitespaces
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.spelllang = "en,cjk"
vim.opt.undofile = true -- Persistent undo
vim.opt.laststatus = 3  -- always and ONLY the last window
vim.opt.grepprg = "rg --vimgrep"
vim.opt.grepformat = "%f:%l:%c:%m"
vim.opt.statuscolumn =
[[%C%s%=%{v:virtnum != 0 ? '' : (v:relnum == 0 ? v:lnum : (v:lnum < line('.') ? '+' : '-') . v:relnum)} ]] -- current line number and relative numbers with + and - signs

-- Treesitter

-- Ruby workaround
vim.cmd('autocmd FileType ruby setlocal indentkeys-=.')

local filetypes = { "ruby", "javascript", "typescript", "tsx", "vue", "html", "css", "scss", "lua", "c", "rust", "vim",
  "regex", "markdown", "markdown_inline", "json", "yaml", "vimdoc" }
require 'nvim-treesitter'.install(filetypes)
vim.api.nvim_create_autocmd('FileType', {
  pattern = filetypes,
  callback = function()
    vim.treesitter.start()
    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})

-- Editor
local npairs = require('nvim-autopairs')
npairs.add_rules(require('nvim-autopairs.rules.endwise-ruby'))

-- autocmd
local spell_group = vim.api.nvim_create_augroup('spell', { clear = false })
vim.api.nvim_create_autocmd({ 'BufEnter' }, {
  pattern = { '*.txt', '*.md', '*.markdown', 'NeogitCommitMessage' },
  group = spell_group,
  command = 'setlocal spell',
  desc = 'Set spell for text files'
})

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = "*rdoc_options",
  command = "set filetype=yaml",
  desc    = ".rdoc_options is YAML"
})

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = "Steepfile",
  command = "set filetype=ruby",
  desc    = "Steepfile is Ruby DSL"
})

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = "Dangerfile",
  command = "set filetype=ruby",
  desc    = "Dangerfile is Ruby DSL"
})

-- Easy quittng
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'qf', 'healthcheck', 'help', 'crunner' },
  callback = function()
    vim.keymap.set('n', 'q', '<cmd>bd<cr>', { silent = true, buffer = true })
  end,
})

-- Set conceallevel for Markdown
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'md', 'markdown' },
  command = "set conceallevel=2",
  desc = "Set conceallevel 2 for Markdown"
})

-- Set conceallevel=0 when entering insert mode in markdown, restore to 2 when leaving
vim.api.nvim_create_autocmd('InsertEnter', {
  pattern = { '*.md', '*.markdown' },
  command = "set conceallevel=0",
  desc = "Set conceallevel 0 when entering insert mode in Markdown"
})

vim.api.nvim_create_autocmd('InsertLeave', {
  pattern = { '*.md', '*.markdown' },
  command = "set conceallevel=2",
  desc = "Restore conceallevel 2 when leaving insert mode in Markdown"
})

-- Key mappings
local wk = require("which-key")
local builtin = require('telescope.builtin')
wk.add({
  {
    { "]<space>",    ":<C-u>call append(expand('.'), '')<Cr>j",                            desc = "Add one empty line to below" },
    { "<leader>g",   group = "git" },
    { "<leader>ga",  ":<C-u>!git add %<Cr>",                                               desc = "Add current file" },
    { "<leader>gcc", ":<C-u>Neogit commit<Cr>",                                            desc = "Git commit" },
    { "<leader>gg",  ":Neogit<Cr>",                                                        desc = "Open Neogit" },
    { "<leader>f",   group = "+file" },
    { "<leader>ff",  builtin.find_files,                                                   desc = "Find Files" },
    { "<leader>fo",  builtin.oldfiles,                                                     desc = "Find File from history" },
    { "<leader>fh",  builtin.help_tags,                                                    desc = "Help items" },
    { "<leader>r",   group = "+grep" },
    { "<leader>rr",  require("telescope-live-grep-args.shortcuts").grep_word_under_cursor, desc = "Grep string under cursor",          mode = "n" },
    { "<leader>rr",  require("telescope-live-grep-args.shortcuts").grep_visual_selection,  desc = "Grep string with visual selection", mode = "v" },
    { "<leader>rl",  require('telescope').extensions.live_grep_args.live_grep_args,        desc = "Live grep" },
    { "<leader>glc", builtin.git_commits,                                                  desc = "Git commits" },
    { "<leader>gb",  builtin.git_branches,                                                 desc = "Git branches" },
    { "<leader>gs",  builtin.git_status,                                                   desc = "Git status" },
    { "<leader>tb",  builtin.builtin,                                                      desc = "List builtin commands" },
    { "<leader>qf",  builtin.quickfix,                                                     desc = "Quickfix" },
    { "<leader>ts",  builtin.treesitter,                                                   desc = "treesitter" },
    { "<leader>u",   "<cmd>Telescope undo<cr>",                                            desc = "Undos" },
  }
})

-- LSP
-- Share completion capabilities with all native LSP clients, including Ruby and TypeScript.
vim.lsp.config('*', {
  capabilities = require('cmp_nvim_lsp').default_capabilities(),
})

vim.lsp.config('yamlls', {
  settings = {
    yaml = {
      format = { enable = false },
      schemaStore = { enable = false, url = "" },
      schemas = require('schemastore').yaml.schemas(),
    },
  },
})

vim.lsp.config('jsonls', {
  settings = {
    json = {
      schemas = require('schemastore').json.schemas(),
      validate = { enable = true },
    },
  },
})

-- ruby-lsp.nvim and typescript-tools.nvim configure and enable their own servers.
vim.lsp.enable({ 'herb_ls', 'lua_ls', 'jsonls', 'yamlls' })

-- listen lsp-progress event and refresh lualine
vim.api.nvim_create_augroup("lualine_augroup", { clear = true })
vim.api.nvim_create_autocmd("User", {
  group = "lualine_augroup",
  pattern = "LspProgressStatusUpdated",
  callback = require("lualine").refresh,
})

-- Global mappings.
-- See `:help vim.diagnostic.*` for documentation on any of the below functions
wk.add({
  { "<leader>T", "<cmd>Neotest run file<cr>",                                      desc = "Run file test" },
  { "<leader>t", "<cmd>Neotest run<cr>",                                           desc = "Run nearest test" },
  { "<leader>e", vim.diagnostic.open_float,                                        desc = "Open diagnostic float" },
  { "<leader>q", vim.diagnostic.setloclist,                                        desc = "Set loclist" },
  { "[d",        function() vim.diagnostic.jump({ count = -1, float = true }) end, desc = "Go to previous diagnostic" },
  { "]d",        function() vim.diagnostic.jump({ count = 1, float = true }) end,  desc = "Go to next diagnostic" },
})
-- Use LspAttach autocommand to only map the following keys
-- after the language server attaches to the current buffer
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('UserLspConfig', {}),
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)

    -- Enable completion triggered by <c-x><c-o>
    vim.bo[ev.buf].omnifunc = 'v:lua.vim.lsp.omnifunc'

    -- Buffer local mappings.
    -- See `:help vim.lsp.*` for documentation on any of the below functions
    wk.add({
      buffer = ev.buf,
      { "gD",         vim.lsp.buf.declaration,     desc = 'Go to declaration' },
      { "gd",         vim.lsp.buf.definition,      desc = 'Go to definition' },
      { "K",          vim.lsp.buf.hover,           desc = 'Hover' },
      { "gi",         vim.lsp.buf.implementation,  desc = 'Go to implementation' },
      { "<leader>k",  vim.lsp.buf.signature_help,  desc = 'Show signature help' },
      -- ['<space>wa'] = { vim.lsp.buf.add_workspace_folder, opts },
      -- ['<space>wr'] = { vim.lsp.buf.remove_workspace_folder, opts },
      -- ['<space>wl'] = { function()
      --   print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
      -- end, opts },
      { "TD",         vim.lsp.buf.type_definition, desc = 'Go to type definition' },
      { "<leader>rn", vim.lsp.buf.rename,          desc = 'Rename' },
      { "<leader>ca", vim.lsp.buf.code_action,     desc = 'Code action',          mode = { 'n', 'v' } },
      { "gr",         vim.lsp.buf.references,      desc = 'Go to references' },
      -- ['<space>f'] = { { function()
      --   vim.lsp.buf.format { async = true }
      -- end, 'Format' }, opts },
    })

    -- Auto formatting with LSP
    if client and client:supports_method('textDocument/formatting') then
      -- A buffer needs one save hook, even when multiple clients attach.
      vim.api.nvim_clear_autocmds({ group = 'UserLspConfig', event = 'BufWritePre', buffer = ev.buf })
      vim.api.nvim_create_autocmd("BufWritePre", {
        group = 'UserLspConfig',
        buffer = ev.buf,
        callback = function()
          vim.lsp.buf.format({ bufnr = ev.buf })
        end,
      })
    end
  end,
})

-- Rails specific settings

local function is_rails_project()
  local current_dir = vim.fn.expand('%:p:h')
  while current_dir ~= "/" do
    if vim.fn.filereadable(current_dir .. "/config/application.rb") == 1 then
      return true
    end
    current_dir = vim.fn.fnamemodify(current_dir, ":h")
  end
  return false
end


local rails_group = vim.api.nvim_create_augroup('rails', { clear = false })

vim.api.nvim_create_autocmd("BufReadPost", {
  pattern = "*.rb",
  callback = function()
    if is_rails_project() then
      vim.opt.path:append("app/models")
      vim.opt.suffixesadd:append(".rb")
    end
  end,
  group = rails_group,
})
