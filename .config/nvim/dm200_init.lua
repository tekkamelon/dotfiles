-- dm200_init.lua

-- このファイルを "-u" で直接読み込んだ場合でも lua/ を require できるようにする
local config_dir = vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h')
vim.opt.runtimepath:prepend(config_dir)

-- ====== 標準プラグインの読込停止 ======
-- "vim.g"をテーブルで設定
local options = {

	did_install_default_menus = 1,
	loaded_2html_plugin = 1,
	loaded_getscript = 1,
	loaded_getscriptPlugin = 1,
	loaded_gzip = 1,
	loaded_man = 1,
	loaded_matchit = 1,
	loaded_remote_plugins = 1,
	loaded_rrhelper = 1,
	loaded_shada_plugin = 1,
	loaded_spellfile_plugin = 1,
	loaded_tarPlugin = 1,
	loaded_tutor_mode_plugin = 1,
	loaded_vimball = 1,
	loaded_vimballPlugin = 1,
	loaded_zipPlugin = 1,
	skip_loading_mswin = 1,

}

-- "options"内の左辺を"let",右辺を"status"にそれぞれ代入しループ
for let, status in pairs(options) do
	vim.g[let] = status
end
-- ====== 標準プラグインの読込停止ここまで ======


-- ヤンクした範囲のハイライト,ビジュアルモード時にオフ
vim.cmd([[

	au TextYankPost * silent! lua vim.highlight.on_yank {higroup = "IncSearch", timeout = 700 , on_visual = false}

]])

-- 行番号を表示
vim.opt.number = true

-- tabの幅を4に設定
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4

-- 背景色をダークモードに設定
vim.opt.background = 'dark'

-- 分割方向を下と右に設定
vim.opt.splitbelow = true
vim.opt.splitright = true

-- swapファイルを別ディレクトリに作成
vim.opt.directory = '/tmp'

-- カーソルラインをアンダーラインに設定
vim.opt.cursorline = true
vim.api.nvim_set_hl(0, 'CursorLine', { underline = true })

-- カラースキームをindustryに設定
vim.cmd([[colorscheme industry]])


-- ====== ターミナルの設定 ======
-- ターミナル用のキーマップは lua/keymaps/general.lua で設定

-- ターミナル起動時に行番号を非表示
vim.api.nvim_create_autocmd('TermOpen', { pattern = '*', command = 'setlocal norelativenumber', })
vim.api.nvim_create_autocmd('TermOpen', { pattern = '*', command = 'setlocal nonumber', })

-- "Bterm"コマンドの設定,ターミナルを下画面に高さを7行分下げた状態で起動
vim.api.nvim_create_user_command('Bterm', 'split | resize -7 | terminal', { nargs = 0 })

-- "Vterm"の設定,ターミナルを右半分に起動
vim.api.nvim_create_user_command('Vterm', 'vsplit | terminal', { nargs = 0 })
-- ====== ターミナルの設定の終了 ======


-- ====== leaderの設定 ======
-- leaderをspaceに設定
vim.g.mapleader = " "
-- 保存,終了,バッファ切り替え等のキーマップは lua/keymaps/general.lua で設定
-- ====== leaderの設定ここまで ======

-- ====== 外部モジュールの読込 ======
-- lua/keymaps/general.lua (キーマップ全般, 内部で features.float_netrw を読込)
require('keymaps.general')

-- ターミナルの起動 (Bterm/Vterm コマンドを使用)
vim.keymap.set('n', '<leader>tt', ':Bterm<CR>', { noremap = true })
vim.keymap.set('n', '<leader>tv', ':Vterm<CR>', { noremap = true })
-- ====== 外部モジュールの読込ここまで ======

-- コマンドラインの高さを設定
vim.opt.cmdheight = 0
-- VSCode環境の場合、コマンドラインの高さを1に設定
if vim.g.vscode then
	vim.opt.cmdheight = 1
end
