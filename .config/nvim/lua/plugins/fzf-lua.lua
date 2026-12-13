-- fzf-lua.lua
-- fzf実行ファイルが必要: `sudo apt install fzf -y` / `brew install fzf`
-- ripgrepがあるとlive_grep等が高速: `sudo apt install ripgrep -y`

if vim.g.vscode then return end

require("fzf-lua").setup({
	-- fzf-lua経由でvim.ui.selectを置き換える (telescope-ui-select相当)
	-- これによりコードアクション等の選択UIもfzfになる
	winopts = {
		height = 0.85,
		width = 0.80,
		backdrop = 60,
		preview = {
			-- dropdownテーマ相当: 小さな一覧ではプレビューを隠す場合は各呼び出し側でpreviewer=false相当を指定
			hidden = false,
			layout = "flex",
		},
	},
	files = {
		-- 隠しファイルを既定で含めない (<leader>fhでhidden=trueを指定)
		hidden = false,
		follow = true,
	},
	grep = {
		-- 隠しファイルを含めて検索 (<leader>fg相当)
		hidden = true,
		rg_opts = "--column --line-number --no-heading --color=always --smart-case --max-columns=4096 -g '!.git/'",
	},
})

-- vim.ui.selectをfzf-luaに登録
require("fzf-lua").register_ui_select()
