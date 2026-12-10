-- タブラインを常に表示（2 = 常に表示, 1 = 2つ以上のタブ時のみ）
vim.o.showtabline = 2

-- タブラインの描画関数
function _G.simple_tabline()
	local s = ""
	local current_buf = vim.api.nvim_get_current_buf()

	-- 1周目: 対象バッファ収集 + 同名ファイルの検出用カウント
	local listed = {}
	local name_counts = {}
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		-- バッファリストに表示すべきもの(buflisted)のみ対象
		if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted then
			local name = vim.api.nvim_buf_get_name(buf)
			-- ファイル名のみ取得(無名バッファは [No Name])
			local filename = name ~= "" and vim.fn.fnamemodify(name, ":t") or "[No Name]"
			table.insert(listed, { buf = buf, name = name, filename = filename })
			name_counts[filename] = (name_counts[filename] or 0) + 1
		end
	end

	-- 2周目: 描画
	for _, item in ipairs(listed) do
		local buf, name, filename = item.buf, item.name, item.filename
		local display = filename
		-- 別ディレクトリかつ同名ファイルあり: ~/からのパスで表示
		if name ~= "" and name_counts[filename] > 1 then
			display = vim.fn.fnamemodify(name, ":~")
		end
		-- 未保存の変更があれば + を付ける(アクティブ/非アクティブ共通)
		local is_modified = vim.bo[buf].modified
		local modified = is_modified and " +" or ""

		-- ハイライトを分ける
		-- 選択中 + 未保存 / 選択中 / 非アクティブ + 未保存 / 非アクティブ
		local hl
		if buf == current_buf then
			hl = is_modified and "TabLineSelMod" or "TabLineSel"
		else
			hl = is_modified and "TabLineMod" or "TabLine"
		end
		s = s .. "%#" .. hl .. "# " .. display .. modified .. " "
	end

	s = s .. "%#TabLineFill#"
	return s
end

vim.o.tabline = "%!v:lua.simple_tabline()"
