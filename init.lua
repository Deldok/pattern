/-- ================================
-- Neovim 0.11 – komplette Minimal-Config
-- ================================

-- Leader
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Basics
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.termguicolors = true
vim.opt.updatetime = 250
vim.opt.timeoutlen = 400
vim.opt.signcolumn = "yes"
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.smartindent = true
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Keymaps
local map = vim.keymap.set
map({ "n", "v" }, "<Space>", "<Nop>", { silent = true })
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Save" })
map("n", "<leader>q", "<cmd>q<cr>", { desc = "Quit" })
map("n", "<leader>h", "<cmd>nohlsearch<cr>", { desc = "No HL" })

-- ================================
-- lazy.nvim Bootstrap
-- ================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath })
end
vim.opt.rtp:prepend(lazypath)

-- ================================
-- Plugins
-- ================================
require("lazy").setup({
  { "tpope/vim-sleuth" },
  { "nvim-lua/plenary.nvim", lazy = true },

  -- Theme
  {
    "ellisonleao/gruvbox.nvim",
    priority = 1000,
    config = function() vim.cmd.colorscheme("gruvbox") end,
  },

  -- Telescope (+ Aerial-Extension wird unten geladen)
  {
    "nvim-telescope/telescope.nvim",
    tag = "0.1.6",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("telescope").setup({})
      -- Aerial-Extension (geladen, falls installiert)
      pcall(require("telescope").load_extension, "aerial")

      local tb = require("telescope.builtin")
      map("n", "<leader>ff", tb.find_files, { desc = "Find files" })
      map("n", "<leader>fg", tb.live_grep,  { desc = "Live grep" })
      map("n", "<leader>fb", tb.buffers,    { desc = "Buffers" })
      map("n", "<leader>fh", tb.help_tags,  { desc = "Help tags" })
      map("n", "<leader>fs", "<cmd>Telescope aerial<CR>", { desc = "Search symbols (Aerial)" })
    end,
  },

  -- Treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup({
        ensure_installed = {
          "lua", "python", "bash", "json", "yaml",
          "markdown", "vim", "vimdoc", "html", "css", "javascript"
        },
        highlight = { enable = true },
        indent    = { enable = true },
      })
    end,
  },

  -- Dateibaum
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("nvim-tree").setup({
        hijack_netrw = true,
        sync_root_with_cwd = true,
        respect_buf_cwd = true,
        update_focused_file = { enable = true, update_root = true },
        view = { width = 35 },
        renderer = { group_empty = true, highlight_git = true },
        filters = { dotfiles = false },
        actions = { open_file = { resize_window = true } },
      })
      map("n", "<leader>e", ":NvimTreeToggle<CR>", { desc = "File tree toggle", silent = true })
      map("n", "<leader>E", ":NvimTreeFindFile<CR>", { desc = "File tree: locate file", silent = true })
    end,
  },

  -- Symbol-/Objekt-Browser (Outline)
  {
    "stevearc/aerial.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    config = function()
      require("aerial").setup({
        backends = { "lsp", "treesitter", "markdown" },
        attach_mode = "global",
        show_guides = true,
        layout = { default_direction = "right", max_width = { 40, 0.30 }, min_width = 28 },
        filter_kind = false,
        manage_folds = false,
      })
      map("n", "<leader>o", "<cmd>AerialToggle right<CR>", { desc = "Symbols/Outline toggle" })
      map("n", "]a", require("aerial").next, { desc = "Next symbol" })
      map("n", "[a", require("aerial").prev, { desc = "Prev symbol" })
    end,
  },

  -- LuaSnip + friendly-snippets
  {
    "L3MON4D3/LuaSnip",
    dependencies = { "rafamadriz/friendly-snippets" },
    config = function()
      local ls_ok, ls = pcall(require, "luasnip"); if not ls_ok then return end
      require("luasnip.loaders.from_vscode").lazy_load()

      local s,t,i,c = ls.snippet, ls.text_node, ls.insert_node, ls.choice_node
      local fmt = require("luasnip.extras.fmt").fmt

      ls.add_snippets("python", {
        s("def", fmt([=[
def {}({}):
    """{}"""
    {}
]=], { i(1, "func_name"), i(2), i(3, "summary"), i(0, "pass") })),

        s("cls", fmt([=[
class {}({}):
    def __init__(self, {}):
        {}
]=], { i(1, "ClassName"), c(2, { t("object"), i(nil, "Base") }), i(3), i(0, "pass") })),

        s("ifmain", fmt([=[
def main():
    {}

if __name__ == "__main__":
    main()
]=], { i(0, "pass") })),

        s("try", fmt([=[
try:
    {}
except {} as {}:
    {}
]=], { i(1, "pass"), i(2, "Exception"), i(3, "e"), i(0, "raise") })),

        s("with", fmt([=[
with open("{}", "{}", encoding="utf-8") as {}:
    {}
]=], { i(1, "file.txt"), i(2, "r"), i(3, "f"), i(0, "data = f.read()") })),

        s("fori", fmt([=[
for {} in {}:
    {}
]=], { i(1, "i"), i(2, "range(10)"), i(0, "pass") })),

        -- [=[ ... ]=] vermeidet Konflikte mit ']' am Ende
        s("comp", fmt([=[{} = [ {} for {} in {}{} ]]=],
          { i(1, "result"), i(2, "expr"), i(3, "x"), i(4, "iterable"),
            c(5, { t(""), fmt(" if {}", { i(1, "cond") }) }) })),

        s("dc", fmt([=[
from dataclasses import dataclass

@dataclass
class {}:
    {}: {} = {}
]=], { i(1, "Item"), i(2, "name"), i(3, "str"), i(0, '""') })),
      })

      -- Snippet-Jumps
      map({ "i", "s" }, "<C-j>", function() if ls.jumpable(1)  then ls.jump(1)  end end, { desc = "Snippet jump fwd" })
      map({ "i", "s" }, "<C-k>", function() if ls.jumpable(-1) then ls.jump(-1) end end, { desc = "Snippet jump back" })
    end,
  },

  -- nvim-cmp (Autocomplete) – inkl. Snippet-Quelle
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "hrsh7th/cmp-cmdline",
      "saadparwaiz1/cmp_luasnip",
    },
    config = function()
      local ok_cmp, cmp = pcall(require, "cmp"); if not ok_cmp then return end
      local ok_luasnip, luasnip = pcall(require, "luasnip"); if not ok_luasnip then return end

      vim.o.completeopt = "menu,menuone,noselect"

      cmp.setup({
        snippet = { expand = function(args) luasnip.lsp_expand(args.body) end },
        mapping = cmp.mapping.preset.insert({
          ["<C-b>"] = cmp.mapping.scroll_docs(-4),
          ["<C-f>"] = cmp.mapping.scroll_docs(4),
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<C-e>"] = cmp.mapping.abort(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
        }),
        sources = cmp.config.sources({
          { name = "luasnip" },   -- Snippets (def/ifmain etc.)
          { name = "nvim_lsp" },
          { name = "path" },
          { name = "buffer" },
        }),
      })

      -- Optional: Cmdline-Completion
      cmp.setup.cmdline({ "/", "?" }, {
        mapping = cmp.mapping.preset.cmdline(),
        sources = { { name = "buffer" } },
      })
      cmp.setup.cmdline(":", {
        mapping = cmp.mapping.preset.cmdline(),
        sources = cmp.config.sources({ { name = "path" } }, { { name = "cmdline" } }),
      })
    end,
  },

  -- Autopairs + cmp-Integration
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = function()
      require("nvim-autopairs").setup({ check_ts = true, fast_wrap = {} })
      local ok, cmp = pcall(require, "cmp")
      if ok then
        local cmp_autopairs = require("nvim-autopairs.completion.cmp")
        cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())
      end
    end,
  },

  -- Auto-close/-rename HTML/XML-Tags
  { "windwp/nvim-ts-autotag", event = "InsertEnter", config = true },

  -- Mason (Core)
  {
    "williamboman/mason.nvim",
    config = function()
      require("mason").setup({ ui = { border = "rounded" } })
    end,
  },
}, { ui = { border = "rounded" } })

-- Mini-Test
vim.api.nvim_create_user_command("Hello", function()
  print("Neovim & lazy.nvim laufen ✅")
end, {})

-- ================================
-- Diagnostics & LSP-UI
-- ================================
vim.diagnostic.config({
  virtual_text = { spacing = 2, prefix = "●" },
  severity_sort = true,
  float = { border = "rounded" },
})
-- (Hinweis: war früher auf <leader>e, das ist jetzt der Dateibaum)
map("n", "<leader>de", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "[d", vim.diagnostic.goto_prev, { desc = "Prev diagnostic" })
map("n", "]d", vim.diagnostic.goto_next, { desc = "Next diagnostic" })

-- =================================================
-- Gemeinsame LSP-Helfer und Utilities
-- =================================================
local function lsp_capabilities()
  local ok, cmp = pcall(require, "cmp_nvim_lsp")
  if ok then return cmp.default_capabilities() end
  return vim.lsp.protocol.make_client_capabilities()
end

local function on_attach(_, bufnr)
  vim.bo[bufnr].omnifunc = "v:lua.vim.lsp.omnifunc"
  local function bmap(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
  end
  bmap("n", "gd", vim.lsp.buf.definition, "Goto Definition")
  bmap("n", "gr", vim.lsp.buf.references, "References")
  bmap("n", "K",  vim.lsp.buf.hover, "Hover")
  bmap("n", "<leader>rn", vim.lsp.buf.rename, "Rename")
  bmap("n", "<leader>ca", vim.lsp.buf.code_action, "Code Action")
  bmap("n", "<leader>f", function() vim.lsp.buf.format({ async = true }) end, "Format buffer")
end

-- kleine Helfer
local function mason_bin(name)
  local bin = vim.fn.stdpath("data") .. "/mason/bin/" .. name
  if vim.fn.executable(bin) == 1 then return bin end
  return nil
end
local function first_existing(cmds)
  for _, c in ipairs(cmds) do if c and vim.fn.executable(c) == 1 then return c end end
  return nil
end
local function find_root(markers, fallback_cwd)
  local root = vim.fs.root(0, markers)
  if root then return root end
  return fallback_cwd or vim.loop.cwd()
end

-- ================================
-- LSP: Pyright (uv/.venv-Autodetect + expliziter pythonPath)
-- ================================
do
  local pyright_cmd = first_existing({ mason_bin("pyright-langserver"), "pyright-langserver" })
  if pyright_cmd then
    vim.api.nvim_create_autocmd("FileType", {
      pattern = { "python" },
      callback = function()
        local root = find_root({ "pyproject.toml", "uv.lock", ".git" })
        local venv_path = root .. "/.venv"

        if vim.fn.isdirectory(venv_path) == 0 and vim.fn.executable("uv") == 1 then
          local h = io.popen("uv venv --path 2>/dev/null")
          if h then
            local res = h:read("*l"); h:close()
            if res and vim.fn.isdirectory(res) == 1 then venv_path = res end
          end
        end

        local python_bin = venv_path .. "/bin/python3"
        if vim.fn.executable(python_bin) == 0 then python_bin = venv_path .. "/bin/python" end

        local venv_dir  = vim.fn.fnamemodify(venv_path, ":h")
        local venv_name = vim.fn.fnamemodify(venv_path, ":t")
        vim.g.nvim_venv_name = venv_name  -- für Statuszeile

        vim.lsp.start({
          name = "pyright",
          cmd = { pyright_cmd, "--stdio" },
          root_dir = root,
          capabilities = lsp_capabilities(),
          on_attach = on_attach,
          settings = {
            python = {
              venvPath = venv_dir,
              venv = venv_name,
              pythonPath = python_bin, -- <<< exakt dein venv-Python
              analysis = {
                autoImportCompletions = true,
                useLibraryCodeForTypes = true,
              },
            },
          },
        })
      end,
    })
  end
end

-- ================================
-- LSP: Lua (lua-language-server)
-- ================================
do
  local cmd = first_existing({ mason_bin("lua-language-server"), "lua-language-server" })
  if cmd then
    vim.api.nvim_create_autocmd("FileType", {
      pattern = { "lua" },
      callback = function()
        local root = find_root({ ".luarc.json", ".luarc.jsonc", ".git" })
        vim.lsp.start({
          name = "lua_ls",
          cmd = { cmd },
          root_dir = root,
          capabilities = lsp_capabilities(),
          on_attach = on_attach,
          settings = {
            Lua = {
              diagnostics = { globals = { "vim" } },
              workspace = { checkThirdParty = false },
              telemetry = { enable = false },
            },
          },
        })
      end,
    })
  end
end

-- ================================
-- LSP: Bash (bash-language-server)
-- ================================
do
  local cmd = first_existing({ mason_bin("bash-language-server"), "bash-language-server" })
  if cmd then
    vim.api.nvim_create_autocmd("FileType", {
      pattern = { "sh", "bash", "zsh" },
      callback = function()
        local root = find_root({ ".git" })
        vim.lsp.start({
          name = "bashls",
          cmd = { cmd, "start" },
          root_dir = root,
          capabilities = lsp_capabilities(),
          on_attach = on_attach,
        })
      end,
    })
  end
end

-- ================================
-- QoL
-- ================================
-- Cursorposition wiederherstellen
vim.api.nvim_create_autocmd("BufReadPost", {
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    local lcount = vim.api.nvim_buf_line_count(args.buf)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})
-- Terminal schneller verlassen
map("t", "<Esc>", [[<C-\><C-n>]], { desc = "Terminal normal mode" })

-- Komfort: :LspRestart & :LspInfo
vim.api.nvim_create_user_command("LspRestart", function()
  for _, c in pairs(vim.lsp.get_active_clients()) do vim.lsp.stop_client(c.id) end
  vim.cmd("edit")
  print("LSP neu gestartet ✅")
end, {})

vim.api.nvim_create_user_command("LspInfo", function()
  local lines = {}
  for _, c in ipairs(vim.lsp.get_clients()) do
    local py = (c.config.settings and c.config.settings.python) or {}
    table.insert(lines, ("• %s  root=%s"):format(c.name, c.config.root_dir or "?"))
    if c.name == "pyright" then
      table.insert(lines, ("    venvPath=%s  venv=%s  pythonPath=%s")
        :format(py.venvPath or "?", py.venv or "?", py.pythonPath or "n/a"))
    end
  end
  if #lines == 0 then lines = { "Keine aktiven LSP-Clients." } end
  vim.notify(table.concat(lines, "\n"), vim.log.levels.INFO, { title = "LSP Info" })
end, {})

-- Venv-Anzeige in der Statuszeile
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    if vim.g.nvim_venv_name then
      vim.opt.statusline:append(" [%{g:nvim_venv_name}]")
    end
  end
})

-- (Optional) Baum bei Ordner-Start automatisch öffnen
-- vim.api.nvim_create_autocmd("VimEnter", {
--   callback = function(data)
--     local directory = vim.fn.isdirectory(data.file) == 1
--     if directory then
--       vim.cmd.cd(data.file)
--       require("nvim-tree.api").tree.open()
--     end
--   end
-- })
--
--
--
