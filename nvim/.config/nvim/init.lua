-- Options {{{

-- Leader Settings
vim.g.mapleader = "\\"
vim.g.maplocalleader = "\\"

-- Theme
vim.opt.background = "dark"
vim.cmd.colorscheme("default")
vim.opt.guicursor = ""

-- Remove the background
vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })

-- Options

vim.opt.backup = false
vim.opt.writebackup = false
vim.opt.viminfo = ""
vim.opt.swapfile = false
vim.opt.wrap = false
vim.opt.spelllang = "en_us"
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true
vim.opt.smarttab = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.autoindent = true
vim.opt.smartindent = true
vim.opt.breakindent = true
vim.opt.nrformats:append({ "alpha", "octal", "hex", "bin", "blank" })
vim.opt.showmode = true
vim.opt.showcmd = true
vim.opt.showmatch = true
vim.opt.hlsearch = true
vim.opt.incsearch = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.autoread = true
vim.opt.backspace = { "indent", "eol", "start" }
vim.opt.termguicolors = true
vim.opt.encoding = "utf-8"
vim.opt.fileencoding = "utf-8"
vim.opt.ruler = true
vim.opt.smoothscroll = true
vim.opt.hidden = true
vim.opt.wildmenu = true
vim.opt.wildmode = "list:longest"
vim.opt.scrolloff = 10
vim.opt.sidescrolloff = 10
vim.opt.mouse = ""
vim.opt.errorbells = false
vim.opt.visualbell = false
vim.opt.path:append("**")
vim.opt.modeline = true
vim.opt.modelines = 5
vim.opt.numberwidth = 4
vim.opt.signcolumn = "yes"
vim.opt.updatetime = 50
vim.opt.viewoptions:remove("options")

-- Use Neovim's dedicated data directory to avoid conflicts with standard Vim
local undo_dir = vim.fn.stdpath("data") .. "/undo"

if vim.fn.isdirectory(undo_dir) == 0 then
	vim.fn.mkdir(undo_dir, "p", 448)
end
vim.opt.undodir = undo_dir
vim.opt.undofile = true

-- Keymaps
local map = vim.keymap.set

-- Escape shortcuts (Insert, Visual, Command)
local jk_modes = { "i", "v", "c" }
map(jk_modes, "jk", "<esc>")
map(jk_modes, "Jk", "<esc>")
map(jk_modes, "JK", "<esc>")
map(jk_modes, "jK", "<esc>")

-- Disable arrow keys
local no_arrows = { "n", "i", "v" }
map(no_arrows, "<Up>", "<Nop>")
map(no_arrows, "<Down>", "<Nop>")
map(no_arrows, "<Left>", "<Nop>")
map(no_arrows, "<Right>", "<Nop>")

-- Utilities
map("n", "<leader>d", ":r!date<CR>")
map("n", "<leader>i", "gg=G``")

-- Folds
vim.opt.foldenable = true
vim.opt.foldmethod = "marker"
vim.opt.foldmarker = { "{{{", "}}}" }
vim.opt.foldlevel = 0
vim.opt.foldlevelstart = 0
vim.opt.foldminlines = 1
vim.opt.foldcolumn = "2"

-- Autocmds
local group = vim.api.nvim_create_augroup("UserConfig", { clear = true })

-- Persist folds and cursor
vim.api.nvim_create_autocmd("BufWinLeave", {
	group = group,
	pattern = "*.*",
	command = "mkview",
})

vim.api.nvim_create_autocmd("BufWinEnter", {
	group = group,
	pattern = "*.*",
	command = "silent! loadview",
})

-- Remove trailing whitespace on save
vim.api.nvim_create_autocmd("BufWritePre", {
	group = group,
	pattern = "*",
	command = [[%s/\s\+$//e]],
})

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
	pattern = "*.nasm",
	callback = function()
		vim.cmd("set ft=asm")
	end,
	desc = "Treat .nasm files as .asm files",
})

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
	pattern = "*.dtrace",
	callback = function()
		vim.cmd("set ft=awk")
	end,
	desc = "Treat .dtrace files as .awk files",
})

-- Fix: Ensure foldmethod stays 'marker' even if plugins try to change it
-- vim.api.nvim_create_autocmd({ "FileType", "BufEnter" }, {
--     callback = function()
--         vim.opt_local.foldmethod = "marker"
--     end,
-- })

-- }}}

-- lazy.nvim {{{

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	local lazyrepo = "https://github.com/folke/lazy.nvim.git"
	local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
	if vim.v.shell_error ~= 0 then
		vim.api.nvim_echo({
			{ "Failed to clone lazy.nvim:\n", "ErrorMsg" },
			{ out, "WarningMsg" },
			{ "\nPress any key to exit..." },
		}, true, {})
		vim.fn.getchar()
		os.exit(1)
	end
end
vim.opt.rtp:prepend(lazypath)

-- Setup lazy.nvim
require("lazy").setup({
	spec = {
		{
			"zenbones-theme/zenbones.nvim",
			lazy = false,
			priority = 1000,
			config = function()
				vim.cmd([[colorscheme zenwritten]])
			end,
		},

		{ "rktjmp/lush.nvim" },

		{ "nvim-lualine/lualine.nvim", opts = {} },

		{ "nvim-tree/nvim-web-devicons", lazy = true },

		{ "lewis6991/gitsigns.nvim", opts = {} },

		{ "lukas-reineke/indent-blankline.nvim" },

		{
			"mason-org/mason.nvim",
			opts = {
				ensure_installed = {
					"stylua", -- Lua
					"clangd", -- C/C++
					"prettierd", -- JS/TS/CSS/JSON/MD
					"black", -- Python
					"isort", -- Python imports
					"rustfmt", -- Rust (via rustup, not Mason)
					"gofmt", -- Go
					"goimports", -- Go imports
					"shfmt", -- Shell
				},
			},
		},

		{ "mason-org/mason-lspconfig.nvim", opts = {} },

		{ "neovim/nvim-lspconfig" },

		{
			"nvim-mini/mini.pairs",
			opts = {
				modes = { insert = true, command = true, terminal = false },
				skip_next = [=[[%w%%%'%[%"%.%`%$]]=],
				skip_ts = { "string" },
				skip_unbalanced = true,
				markdown = true,
			},
		},

		{ "folke/which-key.nvim", opts = {
			preset = "helix",
			defaults = {},
		} },

		{
			"folke/trouble.nvim",
			cmd = { "Trouble" },
			opts = {
				modes = {
					lsp = {
						win = { position = "right" },
					},
				},
			},
		},

		{
			"folke/todo-comments.nvim",
			opts = {},
		},

		{
			"stevearc/conform.nvim",
			event = { "BufWritePre" },
			cmd = { "ConformInfo" },
			opts = {
				-- Per-filetype formatter chains
				formatters_by_ft = {
					lua = { "stylua" },
					python = { "isort", "black" },
					javascript = { "prettierd", stop_after_first = true },
					typescript = { "prettierd", stop_after_first = true },
					jsx = { "prettierd" },
					tsx = { "prettierd" },
					css = { "prettierd" },
					html = { "prettierd" },
					json = { "prettierd" },
					yaml = { "prettierd" },
					markdown = { "prettierd", "markdownlint" },
					rust = { "rustfmt", lsp_format = "fallback" },
					go = { "gofmt", "goimports" },
					sh = { "shfmt" },
					c = { "clangd" },
					cpp = { "clangd" },
					["_"] = { "trim_whitespace" },
				},

				-- Format on save (disable to use manual keymaps only)
				format_on_save = {
					timeout_ms = 500,
					lsp_format = "fallback",
				},

				-- Per-formatter config overrides
				formatters = {
					shfmt = {
						prepend_args = { "-i", "2" }, -- 2-space indent
					},
				},
			},

			-- Wire up a manual format keymap
			keys = {
				{
					"<leader>cf",
					function()
						require("conform").format({
							async = true,
							lsp_format = "fallback",
						})
					end,
					desc = "Format buffer",
				},
			},
		},
	},
	-- Configure any other settings here. See the documentation for more details.
	-- colorscheme that will be used when installing plugins.
	install = { colorscheme = { "zenwritten" } },
	-- automatically check for plugin updates
	checker = { enabled = true },
})

-- }}}
