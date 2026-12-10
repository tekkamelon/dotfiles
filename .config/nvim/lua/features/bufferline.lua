-- タブラインを常に表示(2 = 常に表示, 1 = 2つ以上のタブ時のみ)
vim.o.showtabline = 2

-- 現在のカラースキームの背景色を取得 (link = false でリンク先の実体を解決)
local normal_hl = vim.api.nvim_get_hl(0, { name = "Normal", link = false })

-- バッファ名以外の背景色
vim.api.nvim_set_hl(0, "TabLineFill", { bg = normal_hl.background })

local api = vim.api
local fn = vim.fn
local bo = vim.bo
local basename = vim.fs.basename

-- タブラインの描画関数
function _G.simple_tabline()
	local parts = {}
	local current_buf = api.nvim_get_current_buf()

	-- 1周目: 対象バッファ収集 + 同名ファイルの検出用カウント
	local listed = {}
	local name_counts = {}
	for _, buf in ipairs(api.nvim_list_bufs()) do
		-- バッファリストに表示すべきもの(buflisted)のみ対象
		if api.nvim_buf_is_valid(buf) and bo[buf].buflisted then
			local name = api.nvim_buf_get_name(buf)
			-- ファイル名のみ取得(無名バッファは [No Name])
			local filename = name ~= "" and basename(name) or "[No Name]"
			listed[#listed + 1] = { buf = buf, name = name, filename = filename }
			name_counts[filename] = (name_counts[filename] or 0) + 1
		end
	end

	-- 2周目: 描画
	for _, item in ipairs(listed) do
		local buf, name, filename = item.buf, item.name, item.filename
		-- 別ディレクトリかつ同名ファイルあり: ~/からのパスで表示
		local display = (name ~= "" and name_counts[filename] > 1)
			and fn.fnamemodify(name, ":~")
			or filename
		-- 未保存の変更があれば + を付ける(アクティブ/非アクティブ共通)
		local is_modified = bo[buf].modified
		local modified = is_modified and " +" or ""

		-- ハイライトを分ける
		-- 選択中 + 未保存 / 選択中 / 非アクティブ + 未保存 / 非アクティブ
		local hl
		if buf == current_buf then
			hl = is_modified and "TabLineSelMod" or "TabLineSel"
		else
			hl = is_modified and "TabLineMod" or "TabLine"
		end
		parts[#parts + 1] = "%#" .. hl .. "# " .. display .. modified .. " "
	end

	parts[#parts + 1] = "%#TabLineFill#"
	return table.concat(parts)
end

vim.o.tabline = "%!v:lua.simple_tabline()"
