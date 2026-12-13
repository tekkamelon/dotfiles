-- statusline.lua
-- Neovim >= 0.12
-- mini.statusline の代替として標準の 'statusline' 式で描画する
-- (vim.diagnostic.status() / vim.ui.progress_status() を使用)

local api = vim.api
local fn = vim.fn
local bo = vim.bo
local wo = vim.wo

-- 診断件数の有無を判定するための空テーブル
-- (vim.diagnostic.count() は診断が無いバッファで空テーブルを返す)
local empty = {}

-- 現在のウィンドウ/バッファの情報をステータスライン文字列に組み立てる
function _G.simple_statusline()
	local win = vim.g.actual_curwin or api.nvim_get_current_win()
	local buf = api.nvim_win_get_buf(win)

	-- ウィンドウが無効なバッファを参照している場合は空文字を返す
	if not api.nvim_win_is_valid(win) or not api.nvim_buf_is_valid(buf) then
		return ""
	end

	local parts = {}

	-- ファイルパス (バッファ名がなければ [No Name])
	local name = api.nvim_buf_get_name(buf)
	local filepath = name ~= "" and fn.fnamemodify(name, ":~:.") or "[No Name]"

	-- フラグ類: 修正済み / 読み取り専用 / ヘルプ / プレビュー
	local flags = ""
	if bo[buf].modified then
		flags = flags .. "+"
	end
	if bo[buf].readonly then
		flags = flags .. "RO"
	end
	if bo[buf].buftype == "help" then
		flags = flags .. "HELP"
	end
	if wo[win].previewwindow then
		flags = flags .. "PREVIEW"
	end

	-- ファイルタイプ
	local filetype = bo[buf].filetype

	-- エンコーディングと改行コード (バッファローカル値)
	local encoding = bo[buf].fileencoding ~= "" and bo[buf].fileencoding or vim.o.encoding
	local fileformat = bo[buf].fileformat

	-- 左側: パス + フラグ
	parts[#parts + 1] = "%#StatusLine# " .. filepath .. " "
	if flags ~= "" then
		parts[#parts + 1] = "%#WarningMsg#" .. flags .. "%* "
	end

	-- 右寄せ
	parts[#parts + 1] = "%="

	-- LSPの進捗表示 (Progress メッセージがある場合のみ)
	if package.loaded["vim.ui"] then
		local progress = vim.ui.progress_status()
		if progress ~= "" then
			parts[#parts + 1] = progress .. " "
		end
	end

	-- バッファがビジー状態の場合 (0.12+ の 'busy' オプション)
	if bo[buf].busy > 0 then
		parts[#parts + 1] = "◐ "
	end

	-- 診断情報 (診断があるバッファのみ)
	if next(vim.diagnostic.count(buf)) ~= empty then
		parts[#parts + 1] = vim.diagnostic.status(buf) .. " "
	end

	-- ファイルタイプ / エンコーディング / 改行コード
	parts[#parts + 1] = filetype .. " "
	parts[#parts + 1] = encoding .. "[" .. fileformat .. "] "

	-- カーソル位置と行割合
	parts[#parts + 1] = "%l,%c%V %P"

	return table.concat(parts)
end

vim.o.statusline = "%!v:lua.simple_statusline()"
