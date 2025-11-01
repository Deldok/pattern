-- ================================
-- Neovim 0.11 – Python-Setup (optimiert für uv)
-- ================================

-- Leader ganz oben
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.keymap.set({ "n", "v" }, "<Space>", "<Nop>", { silent = true, remap = false })
vim.opt.timeout = true
vim.opt.timeoutlen = 800

-- Basics
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.termguicolors = true
vim.opt.updatetime = 250
vim.opt.signcolumn = "yes"
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.smartindent = true
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.cursorline = true

-- ================================
-- Lazy.nvim Bootstrap
-- ================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git", lazypath })
end
vim.opt.rtp:prepend(lazypath)

-- ================================
-- Plugins
-- ================================
require("lazy").setup({
  { "nvim-tree/nvim-tree.lua", dependencies = { "nvim-tree/nvim-web-devicons" } },
  { "nvim-treesitter/nvim-treesitter", build = ":TSUpdate" },
  "williamboman/mason.nvim",
  { "loctvl842/monokai-pro.nvim", priority = 1000, config = true },

  -- Autocompletion & Snippets
  "hrsh7th/nvim-cmp",
  "hrsh7th/cmp-nvim-lsp",
  "hrsh7th/cmp-buffer",
  "hrsh7th/cmp-path",
  "L3MON4D3/LuaSnip",
  "saadparwaiz1/cmp_luasnip",
  "rafamadriz/friendly-snippets",

  "stevearc/aerial.nvim",
  "MeanderingProgrammer/render-markdown.nvim",
  { "stevearc/conform.nvim" },
  { "nvim-telescope/telescope.nvim", dependencies = { "nvim-lua/plenary.nvim" } },
  "folke/which-key.nvim",

  -- ✅ uv-kompatible Venv-Erkennung
  { "linux-cultist/venv-selector.nvim" },

  -- ✅ schicke Statusleiste mit Venv & LSP-Anzeige
  { "nvim-lualine/lualine.nvim", dependencies = { "nvim-tree/nvim-web-devicons" } },
})

-- ================================
-- Treesitter
-- ================================
require("nvim-treesitter.configs").setup({
  ensure_installed = { "python", "lua", "json", "bash", "markdown", "markdown_inline", "toml" },
  highlight = { enable = true },
  indent = { enable = true },
})

-- ================================
-- NvimTree & Aerial
-- ================================
require("nvim-tree").setup()
vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>", { desc = "Dateibaum" })
vim.keymap.set("n", "<leader>a", "<cmd>AerialToggle!<CR>", { desc = "Aerial Browser" })
require("aerial").setup({ layout = { min_width = 35 }, show_guides = true })

-- ================================
-- Markdown-Renderer
-- ================================
require("render-markdown").setup({})
vim.keymap.set("n", "<leader>m", function()
  require("render-markdown").toggle()
end, { desc = "Markdown Inline Rendering" })

-- ================================
-- Mason Setup
-- ================================
require("mason").setup()

-- ================================
-- LSP neue API
-- ================================
local capabilities = vim.lsp.protocol.make_client_capabilities()
local ok_cmp, cmp_lsp = pcall(require, "cmp_nvim_lsp")
if ok_cmp then
  capabilities = cmp_lsp.default_capabilities(capabilities)
end

local function on_attach(client, bufnr)
  local map = function(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
  end
  map("n", "gd", vim.lsp.buf.definition, "Definition")
  map("n", "gr", vim.lsp.buf.references, "Referenzen")
  map("n", "K",  vim.lsp.buf.hover, "Hover")
  map("n", "<leader>rn", vim.lsp.buf.rename, "Rename")
  map("n", "<leader>ca", vim.lsp.buf.code_action, "Code Action")
end

vim.lsp.config("lua_ls", {
  on_attach = on_attach,
  capabilities = capabilities,
  settings = { Lua = { diagnostics = { globals = { "vim" } }, workspace = { checkThirdParty = false } } },
})
vim.lsp.config("pyright", { on_attach = on_attach, capabilities = capabilities })
vim.lsp.enable("lua_ls")
vim.lsp.enable("pyright")

-- ================================
-- Completion
-- ================================
local cmp = require("cmp")
local luasnip = require("luasnip")
require("luasnip.loaders.from_vscode").lazy_load()

cmp.setup({
  snippet = { expand = function(args) luasnip.lsp_expand(args.body) end },
  mapping = cmp.mapping.preset.insert({
    ["<C-b>"] = cmp.mapping.scroll_docs(-4),
    ["<C-f>"] = cmp.mapping.scroll_docs(4),
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<CR>"] = cmp.mapping.confirm({ select = true }),
    ["<Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then cmp.select_next_item()
      elseif luasnip.expand_or_jumpable() then luasnip.expand_or_jump()
      else fallback() end
    end, { "i", "s" }),
    ["<S-Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then cmp.select_prev_item()
      elseif luasnip.jumpable(-1) then luasnip.jump(-1)
      else fallback() end
    end, { "i", "s" }),
  }),
  sources = cmp.config.sources({ { name = "nvim_lsp" }, { name = "luasnip" } }, { { name = "buffer" }, { name = "path" } }),
})

-- ================================
-- Formatter (Conform)
-- ================================
require("conform").setup({
  formatters_by_ft = { python = { "isort", "black" }, lua = { "stylua" } },
  format_on_save = { lsp_fallback = true },
})
vim.keymap.set("n", "<leader>f", function() require("conform").format({ async = true }) end, { desc = "Formatieren" })

-- ================================
-- uv-kompatibler Venv Selector
-- ================================
require("venv-selector").setup({
  name = ".venv",
  search = true,
  auto_refresh = true,
  dap_enabled = true,
  notify_user_on_venv_activation = true,
})
vim.keymap.set("n", "<leader>v", ":VenvSelect<CR>", { desc = "uv venv wählen" })

-- ================================
-- lualine – Statusleiste mit Venv + LSP
-- ================================
require("lualine").setup({
  options = { theme = "auto", section_separators = "", component_separators = "|" },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch", "diff" },
    lualine_c = { { "filename", path = 1 } },
    lualine_x = {
      {
        function()
          local venv = vim.fn.getenv("VIRTUAL_ENV")
          if venv ~= "" then
            return "🐍 " .. vim.fn.fnamemodify(venv, ":t")
          else
            return ""
          end
        end,
        icon = "",
      },
      "diagnostics",
      "encoding",
      "filetype",
    },
    lualine_y = { "progress" },
    lualine_z = { "location" },
  },
})

-- ================================
-- Theme
-- ================================
vim.cmd.colorscheme("monokai-pro")

