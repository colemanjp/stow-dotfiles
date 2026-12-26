-- lazy.nvim plugin manager
local lazy = {}

lazy.path = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
lazy.opts = {
  change_detection = { notify = false },
  install = { colorscheme = { 'gruvbox-material' } },
}

function lazy.install(path)
  if not vim.uv.fs_stat(path) then
    print('Installing lazy.nvim....')
    vim.fn.system({
      'git',
      'clone',
      '--filter=blob:none',
      'https://github.com/folke/lazy.nvim.git',
      '--branch=stable', -- latest stable release
      path,
    })
  end
end

function lazy.setup(plugins)
  if vim.g.plugins_ready then
    return
  end

  -- You can "comment out" the line below after lazy.nvim is installed
  lazy.install(lazy.path)

  vim.opt.rtp:prepend(lazy.path)

  require('lazy').setup(plugins, lazy.opts)
  vim.g.plugins_ready = true
end

-- Install plugins with lazy.nvim
lazy.setup({
  {
    "obsidian-nvim/obsidian.nvim",
    version = "*", -- use latest release, remove to use latest commit
    ---@module 'obsidian'
    ---@type obsidian.config
    opts = {
      legacy_commands = false, -- this will be removed in 4.0.0
      ui = { enable = false },
      templates = { folder = "templates" },
      daily_notes = { template = "daily-note.md"},
      workspaces = {
        {
          name = "work",
          path = "~/Documents/vaults/work",
        },
        {
          name = "personal",
          path = "~/Documents/vaults/personal",
        },
        {
          name = "quartz",
          path = "~/Dropbox/colemanjp.github.io/content",
        },
      },
      note_id_func = function(title)
        if title ~= nil then
          return title
        end
        local suffix = ""
        for _ = 1, 4 do
          suffix = suffix .. string.char(math.random(65, 90))
        end
        return tostring(os.time()) .. "-" .. suffix
      end,
    },
  },
  {
    'MeanderingProgrammer/render-markdown.nvim',
    dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-mini/mini.nvim' },
    opts = {},
  },
  { "folke/snacks.nvim", opts = { image = { enabled = true } } },
  { 'rebelot/kanagawa.nvim' },
  { 'folke/tokyonight.nvim' },
  { 'ellisonleao/gruvbox.nvim' },
  { 'sainnhe/gruvbox-material' },
  {
    "zenbones-theme/zenbones.nvim",
    dependencies = "rktjmp/lush.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      vim.g.zenbones_darken_comments = 45
    end,
  },
  { 'nvim-lualine/lualine.nvim', dependencies = { 'nvim-tree/nvim-web-devicons' } },
  {
    'nvim-telescope/telescope.nvim',
    version = '*',
    dependencies = {
      'nvim-lua/plenary.nvim',
      -- optional but recommended
      { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
    },
  },
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup({})
    end,
  },
  {
    "lervag/vimtex",
    lazy = false,
    init = function()
      vim.g.vimtex_view_method = "zathura"
      vim.g.vimtex_compiler_method = "latexmk"
    end,
  },
  {
    "kevalin/mermaid.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("mermaid").setup({
        preview = {
          renderer = "beautiful-mermaid",
        },
      })
    end,
  },
})

require('lualine').setup()

-- settings
vim.opt.mouse = 'a'
vim.opt.number = true
vim.opt.wrap = true
vim.opt.breakindent = true
vim.opt.hlsearch = false
vim.opt.ignorecase = true
vim.opt.modeline = true
vim.opt.smartcase = true
vim.opt.inccommand = "split"
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.expandtab = true
vim.opt.termguicolors = true
vim.opt.exrc = true
vim.opt.secure = true -- exrc only runs autocmds/mappings/shell cmds from trusted files
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevelstart = 99
--vim.cmd.colorscheme('gruvbox-material')
vim.cmd.colorscheme('zenbones')
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "text", "org" },
  callback = function()
    vim.opt_local.textwidth = 80
    vim.opt_local.spell = true
  end,
})
-- Cleaner editor to reduce risk of bleed outside Cryptomator vaults
vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
  pattern = "*/Cryptomator/*", -- Adjust to match your mount path
  callback = function()
    vim.opt_local.swapfile = false
    vim.opt_local.backup = false
    vim.opt_local.writebackup = false
    vim.opt_local.undofile = false
    vim.opt.shada = "" -- Prevents saving yank registers/history globally
  end,
})

-- keymaps
vim.keymap.set('n', '<leader>D', 'a<C-R>=strftime("%Y-%m-%dT%H:%M:%S%z")<CR><Esc>', { desc = 'Append date' })
