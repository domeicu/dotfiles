-- Dom's Config!
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = true

-- Options
vim.o.number = true
vim.o.relativenumber = true
vim.o.mouse = 'a'
vim.o.showmode = false
vim.o.breakindent = true
vim.o.undofile = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.signcolumn = 'yes'
vim.o.updatetime = 50
vim.o.timeoutlen = 300
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.inccommand = 'split'
vim.o.cursorline = true
vim.o.scrolloff = 10
vim.o.confirm = true
vim.o.list = true

vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.softtabstop = 4

vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)

-- Keymaps
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')
vim.keymap.set('i', 'jk', '<Esc>')

vim.keymap.set('n', '<C-d>', '<C-d>zz')
vim.keymap.set('n', '<C-u>', '<C-u>zz')
vim.keymap.set('n', 'n', 'nzzzv')
vim.keymap.set('n', 'N', 'Nzzzv')

vim.keymap.set('v', 'J', ":m '>+1<CR>gv=gv")
vim.keymap.set('v', 'K', ":m '<-2<CR>gv=gv")

vim.keymap.set('n', '<leader>v', '<C-w>v', { desc = 'Split side by side' });
vim.keymap.set('n', '<leader>x', '<C-w>s', { desc = 'Split up and down' });

vim.keymap.set('n', '<C-h>', '<C-w><C-h>')
vim.keymap.set('n', '<C-l>', '<C-w><C-l>')
vim.keymap.set('n', '<C-j>', '<C-w><C-j>')
vim.keymap.set('n', '<C-k>', '<C-w><C-k>')

vim.keymap.set('n', '<C-,>', ':vertical resize -2<CR>')
vim.keymap.set('n', '<C-.>', ':vertical resize +2<CR>')

-- Highlight on yank
vim.api.nvim_create_autocmd('TextYankPost', {
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function() vim.hl.on_yank() end,
})

-- Install lazy.nvim
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then error('Error cloning lazy.nvim:\n' .. out) end
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup({

  { -- Colorscheme
    name = 'domeicu',
    dir = vim.fn.stdpath('config'),
    priority = 1000,
    config = function()
      vim.cmd.colorscheme 'domeicu'
      vim.api.nvim_set_hl(0, "Normal",      { bg = "none" })
      vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
      vim.api.nvim_set_hl(0, "FloatBorder", { bg = "none" })
    end,
  },

  { -- Fuzzy finder
    'nvim-telescope/telescope.nvim',
    event = 'VimEnter',
    dependencies = {
      'nvim-lua/plenary.nvim',
      { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make', cond = function() return vim.fn.executable 'make' == 1 end },
      { 'nvim-tree/nvim-web-devicons', enabled = true },
    },
    config = function()
      require('telescope').setup {}
      pcall(require('telescope').load_extension, 'fzf')
      local builtin = require 'telescope.builtin'
      vim.keymap.set('n', '<leader>sf', builtin.find_files,  { desc = 'Search Files' })
      vim.keymap.set('n', '<leader>sg', builtin.live_grep,   { desc = 'Search Grep' })
      vim.keymap.set('n', '<leader>sr', builtin.oldfiles,    { desc = 'Search Recent' })
      vim.keymap.set('n', '<leader>sn', function() builtin.find_files { cwd = vim.fn.stdpath 'config' } end, { desc = 'Search Neovim files' })
      vim.keymap.set('n', '<leader>sb', builtin.buffers,     { desc = 'Search Buffers' })
      vim.keymap.set('n', '<leader>sh', builtin.help_tags,   { desc = 'Search Help' })
    end,
  },

  { -- Treesitter
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate',
    branch = 'main',
    config = function()
      local parsers = { 'bash', 'c', 'lua', 'markdown', 'markdown_inline', 'mermaid', 'vim', 'vimdoc' }
      require('nvim-treesitter').install(parsers)
      local function try_attach(buf, language)
        if not vim.treesitter.language.add(language) then return end
        vim.treesitter.start(buf, language)
      end
      local available = require('nvim-treesitter').get_available()
      vim.api.nvim_create_autocmd('FileType', {
        callback = function(args)
          local language = vim.treesitter.language.get_lang(args.match)
          if not language then return end
          local installed = require('nvim-treesitter').get_installed 'parsers'
          if vim.tbl_contains(installed, language) then
            try_attach(args.buf, language)
          elseif vim.tbl_contains(available, language) then
            require('nvim-treesitter').install(language):await(function() try_attach(args.buf, language) end)
          end
        end,
      })
    end,
  },

  { -- File tree
    'nvim-tree/nvim-tree.lua',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = function()
      vim.g.loaded_netrw = 1
      vim.g.loaded_netrwPlugin = 1

      require('nvim-tree').setup({
        view = {
          width = 30,
          side = 'left',
        },
        renderer = {
          group_empty = true,
        },
        filters = {
          dotfiles = false,
        },
      })

      -- Keymap to toggle the sidebar tree
      vim.keymap.set('n', '\\', ':NvimTreeToggle<CR>', { silent = true, desc = 'Toggle NvimTree' })
    end,
  },

  { -- Which key popup
    'folke/which-key.nvim',
    event = 'VimEnter',
    opts = {
      delay = 500,
      icons = { mappings = vim.g.have_nerd_font },
    },
  },

  { -- Mini utilities
    'nvim-mini/mini.nvim',
    config = function()
      require('mini.ai').setup { n_lines = 500 }
      require('mini.surround').setup()
      require('mini.pairs').setup()
      require('mini.trailspace').setup()
      local starter = require('mini.starter')
      starter.setup({
        evaluate_single = true,
        header = vim.fn.getcwd(),
        footer = table.concat({
          "Let us hold unswervingly to the hope we profess,",
          "for he who promised is faithful.",
        }, "\n"),
        items = {
          { name = "Find",   action = "Telescope find_files", section = "" },
          { name = "Config", action = "e ~/.config/nvim/init.lua", section = "" },
          { name = "Quit",   action = "qa", section = "" },
        },
        content_hooks = {
          starter.gen_hook.adding_bullet("  "),
          starter.gen_hook.padding(10, 0),
          starter.gen_hook.aligning("left", "center"),
        },
      })
      vim.api.nvim_create_autocmd("User", {
        pattern = "MiniStarterOpened",
        callback = function()
          vim.api.nvim_set_hl(0, "MiniStarterHeader", { fg = "#6B6B68" })
          vim.api.nvim_set_hl(0, "MiniStarterFooter", { fg = "#F1FFD9" })
          vim.api.nvim_set_hl(0, "MiniStarterItem",   { link = "Normal" })
          vim.api.nvim_set_hl(0, "MiniStarterItemPrefix",  { fg = "#F1FFD9" })
        end,
      })
      local statusline = require 'mini.statusline'
      statusline.setup { use_icons = true }
      statusline.section_location = function() return '%2l:%-2v' end
    end,
  },

  { -- LaTeX
    'lervag/vimtex',
    ft = 'tex',
    init = function()
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('latex-spellcheck', { clear = true }),
        pattern = { 'tex', 'plaintex', 'bib' },
        callback = function()
          vim.opt_local.spell = true
          vim.opt_local.spelllang = 'en_au'
        end,
      })
    end,
    config = function()
      vim.g.vimtex_view_method = 'skim'
      vim.g.vimtex_compiler_method = 'latexmk'
      vim.g.vimtex_compiler_latexmk = {
        aux_dir = 'build',
        out_dir = 'build',
      }
    end,
  },

  { -- Autocompletion
    'saghen/blink.cmp',
    event = 'VimEnter',
    version = '1.*',
    opts = {
      keymap = {
        preset = 'default',
        ['<Tab>'] = { 'select_and_accept', 'snippet_forward', 'fallback' },
        ['<CR>'] = { 'select_and_accept', 'fallback' },
      },
      appearance = { nerd_font_variant = 'mono' },
      completion = { documentation = { auto_show = false } },
      sources = { default = { 'lsp', 'path', 'snippets', 'buffer' } },
      fuzzy = { implementation = 'prefer_rust_with_warning' },
    },
  },

  { -- LSP
    'neovim/nvim-lspconfig',
    dependencies = {
      { 'mason-org/mason.nvim', opts = {} },
      'mason-org/mason-lspconfig.nvim',
      'saghen/blink.cmp',
    },
    config = function()
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
        callback = function(event)
          local map = function(keys, func, desc)
            vim.keymap.set('n', keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          local builtin = require 'telescope.builtin'
          map('gd', builtin.lsp_definitions, 'Goto Definition')
          map('gr', builtin.lsp_references, 'Goto References')
          map('gI', builtin.lsp_implementations, 'Goto Implementation')
          map('<leader>D', builtin.lsp_type_definitions, 'Type Definition')
          map('<leader>ds', builtin.lsp_document_symbols, 'Document Symbols')
          map('<leader>rn', vim.lsp.buf.rename, 'Rename')
          map('<leader>ca', vim.lsp.buf.code_action, 'Code Action')
          map('gD', vim.lsp.buf.declaration, 'Goto Declaration')
        end,
      })

      vim.lsp.config('*', {
        capabilities = require('blink.cmp').get_lsp_capabilities(),
      })

      vim.lsp.config('lua_ls', {
        settings = {
          Lua = {
            diagnostics = { globals = { 'vim' } },
          },
        },
      })

      require('mason-lspconfig').setup {
        ensure_installed = { 'lua_ls', 'pyright', 'clangd', 'texlab' },
      }
    end,
  },

  { 'NMAC427/guess-indent.nvim', opts = {} },
  { 'lewis6991/gitsigns.nvim', opts = {} },

}, {
  ui = {
    icons = vim.g.have_nerd_font and {} or {
      cmd = '⌘', config = '🛠', event = '📅', ft = '📂',
      init = '⚙', plugin = '🔌', start = '🚀', lazy = '💤 ',
    },
  },
})
