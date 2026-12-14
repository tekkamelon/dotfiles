-- after_set.lua
-- プラグインの起動後に読込


-- 改行時の自動コメントアウトをoff
vim.api.nvim_create_autocmd('FileType', { pattern = '*', command = 'setlocal formatoptions-=ro', })

-- APIをローカル変数にキャッシュ
local nvim_set_hl = vim.api.nvim_set_hl
local colors_name = vim.g.colors_name

-- カラースキームのハイライトグループから色を取得
-- (link = false でリンク先の実色を解決し, 24bit整数で返す)
local function hl_color(group, attr)
	local hl = vim.api.nvim_get_hl(0, { name = group, link = false, create = false })
	return hl[attr]
end

-- 候補グループの先頭から順に色を探し, 最初に見つかった値を返す
-- (カラースキームによって色の割り当てが異なるため複数の候補から解決)
local function pick_color(candidates, attr)
	for _, group in ipairs(candidates) do
		local color = hl_color(group, attr)
		if color then
			return color
		end
	end
	return nil
end

-- 現在のカラースキームから取得した色でハイライトを一括適用
local function apply_highlights()
	-- カーソルラインをアンダーラインに設定
	nvim_set_hl(0, 'CursorLine', { underline = true })

	-- Searchが選んだ文字色 (明るい強調色の上に載せる対抗色)
	local search_fg = hl_color('Search', 'fg')

	-- ハイライト設定をテーブルで一括管理
	-- 色は現在のカラースキームのグループから取得
	-- ('fg'/'bg'という文字列はNormalグループの前景色/背景色の別名)
	local highlight_groups = {

		-- ポップアップメニューの設定
		Pmenu = { fg = 'fg', bg = pick_color({ 'NormalFloat', 'Pmenu' }, 'bg') },
		-- 選択行は暗い文字色と明るい強調色で反転させる
		PmenuSel = { fg = search_fg, bg = hl_color('Search', 'bg') },

		-- eyelinerの設定
		EyelinerPrimary = { fg = 'red', bold = true, underline = true },
		EyelinerSecondary = { fg = 'orange', bold = true, underline = true },

		-- ステータスライン (features/statusline.lua) のモード表示
		StatusLineModeNormal = { fg = search_fg, bg = hl_color('MoreMsg', 'fg'), bold = true, underline = true },
		StatusLineModeInsert = { fg = search_fg, bg = pick_color({ 'Underlined', 'Identifier', 'DiagnosticInfo' }, 'fg'), bold = true, underline = true },
		StatusLineModeVisual = { fg = search_fg, bg = hl_color('Search', 'bg'), bold = true, underline = true },
		StatusLineModeCommand = { fg = search_fg, bg = hl_color('String', 'fg'), bold = true, underline = true },
		StatusLineModeReplace = { fg = search_fg, bg = pick_color({ 'WarningMsg', 'DiagnosticError' }, 'fg'), bold = true, underline = true },
		-- LSPクライアント数表示
		StatusLineLsp = { fg = search_fg, bg = pick_color({ 'Identifier', 'Constant' }, 'fg'), bold = true },

		-- simple_tabline (features/bufferline.lua) の設定
		-- 選択中のバッファ
		TabLineSel = { fg = search_fg, bg = hl_color('MoreMsg', 'fg'), bold = true, underline = true },
		-- 非アクティブのバッファ
		TabLine = { fg = hl_color('Comment', 'fg'), bg = 'bg', bold = false, underline = false },
		-- TabLine = { fg = 'grey', bg = 'bg', bold = false, underline = false },
		-- 余白の埋め立て
		TabLineFill = { fg = hl_color('Comment', 'fg'), bg = 'bg', bold = false, underline = false },
		-- 未保存: 選択中
		TabLineSelMod = { fg = search_fg, bg = pick_color({ 'WarningMsg', 'DiagnosticError' }, 'fg'), bold = true, underline = true },
		-- 未保存: 非アクティブ
		TabLineMod = { fg = hl_color('DiagnosticWarn', 'fg'), bg = 'bg', bold = false, underline = true },

		-- copilotの設定
		ComplHint = { fg = 'grey', italic = true },
		ComplHintMore = { fg = 'grey', bold = true },
	}

	-- テーブルからハイライトを一括設定
	for group, colors in pairs(highlight_groups) do
		-- 色が1つも解決できなかった場合は既定の定義を壊さないようスキップ
		if next(colors) then
			nvim_set_hl(0, group, colors)
		end
	end
end

-- 起動時のカラースキームに適用
if colors_name then
	apply_highlights()
end

-- ":colorscheme"での切替時にも追従
-- (colorscheme側の"hi clear"で独自グループが消えるため再適用が必要)
local hl_augroup = vim.api.nvim_create_augroup('AfterSetHighlights', { clear = true })
vim.api.nvim_create_autocmd('ColorScheme', {
	group = hl_augroup,
	pattern = '*',
	callback = function()
		apply_highlights()
	end,
})

-- カラースキームが"industry"であれば真
if colors_name == "industry" then
	local ts_start = vim.treesitter.start
	local bo = vim.bo

	-- 除外filetype
	local excluded_types = {

		help = true,
		python = true,
		bash = true,
		awk = true,
		html = true

	}

	-- 関数"vim.treesitter.start"をオーバーライド
	vim.treesitter.start = function(bufnr, lang)
		-- 現在のfiletypeを取得
		local ft = bo[bufnr or 0].filetype

		-- 除外filetypeが含まれていれば真
		if excluded_types[ft] or excluded_types[lang] then
			return
		end

		return ts_start(bufnr, lang)
	end
end
