-- plugins.lua


-- キーマップの設定
-- ローカル変数を宣言
local vim_keymap = vim.keymap.set
local options = { noremap = true, silent = true }

-- 関数を宣言
local M = {}

-- vscode-neovimから呼び出した場合の設定
M.setup_vscode = function()
	-- キーマップ設定のテーブルを作成
	local kmaps = {

		-- vim-edgemotion
		-- 下キーで1つ下のコードブロック
		{ { 'n', 'v' }, '<C-j>',     '<Plug>(edgemotion-j)' },
		{ { 'n', 'v' }, '<C-Down>',  '<Plug>(edgemotion-j)' },
		-- 上キーで1つ上のコードブロック
		{ { 'n', 'v' }, '<C-l>',     '<Plug>(edgemotion-k)' },
		{ { 'n', 'v' }, '<C-Up>',    '<Plug>(edgemotion-k)' },

		-- 組み込みのコメントトグル (gcc / gc)
		-- コメントアウト (ノーマルモードは行, ビジュアルモードは選択範囲)
		{ 'n',          '<leader>g', 'gcc',                 { remap = true } },
		{ 'v',          '<leader>g', 'gc',                  { remap = true } },

		-- hop
		-- 全ウィンドウのすべての文字にラベルを付ける
		{ 'n',          '<leader>h', ':HopAnywhereMW<CR>' },

	}

	-- テーブルの内容をループし代入
	for _, kmap in ipairs(kmaps) do
		vim_keymap(kmap[1], kmap[2], kmap[3], kmap[4] or options)
	end
end

-- 通常のneovimから呼び出した場合の設定
M.setup_neovim = function()
	-- avanteのプロバイダー切り替え
	-- `AvanteSwitchProvider`は`vim.ui.select`で非同期に選択するため,
	-- コマンド連結(`:AvanteSwitchProvider<CR>:lua ...<CR>`)では選択前にnil化が走り,
	-- 後続の`:`コマンドがセレクトUIを妨げてコールバックが発火しない場合がある.
	-- 選択コールバック内で旧ACPクライアントの停止・破棄とセッションIDの破棄まで行う.
	local function switch_avante_provider()
		local Config = require("avante.config")
		local providers = vim.list_extend(vim.tbl_keys(Config.providers), vim.tbl_keys(Config.acp_providers))
		vim.ui.select(providers, { prompt = "Provider> " }, function(choice)
			if not choice then return end
			local sidebar = require("avante").get()
			if sidebar and sidebar.acp_client then
				pcall(sidebar.acp_client.stop, sidebar.acp_client)
			end
			require("avante.api").switch_provider(choice)
			-- 切り替え後にnilを保証し,旧セッションIDを使い回さない
			if sidebar then
				sidebar.acp_client = nil
				if sidebar.chat_history then sidebar.chat_history.acp_session_id = nil end
			end
		end)
	end

	-- キーマップ設定のテーブルを作成
	local kmaps = {

		-- vim-edgemotion
		-- 下キーで1つ下のコードブロック
		{ { 'n', 'v' }, '<C-j>',      '<Plug>(edgemotion-j)' },
		{ { 'n', 'v' }, '<C-Down>',   '<Plug>(edgemotion-j)' },
		-- 上キーで1つ上のコードブロック
		{ { 'n', 'v' }, '<C-k>',      '<Plug>(edgemotion-k)' },
		{ { 'n', 'v' }, '<C-Up>',     '<Plug>(edgemotion-k)' },

		-- jumpcursor
		{ { 'n', 'v' }, '<leader>h',  '<Plug>(jumpcursor-jump)' },

		-- 組み込みのコメントトグル (gcc / gc)
		-- コメントアウト (ノーマルモードは行, ビジュアルモードは選択範囲)
		{ 'n',          '<leader>g',  'gcc', { remap = true } },
		{ 'v',          '<leader>g',  'gc',  { remap = true } },

		-- vim-partedit
		-- ビジュアルモード時にコマンドを表示
		{ 'v',          '<leader>e',  ':Partedit -opener new -filetype ' },

		-- telescope
		-- 隠しファイルを含めず検索
		{ 'n',          '<leader>ff', ':Telescope find_files hidden=false previewer=false theme=get_dropdown<CR>' },
		-- 隠しファイルを含め検索
		{ 'n',          '<leader>fh', ':Telescope find_files hidden=true previewer=false theme=get_dropdown<CR>' },
		-- バッファを検索
		{ 'n',          '<leader>fb', ':Telescope buffers previewer=false theme=get_dropdown<CR>' },
		-- レジスタ一覧を検索
		{ 'n',          '<leader>fr', ':Telescope registers<CR>' },
		-- ファイル内文字列を検索
		-- "$ sudo apt install ripgrep -y"で使用可能
		{ 'n',          '<leader>fg', ':Telescope live_grep hidden=true previewer=true theme=get_dropdown<CR>' },
		-- カレントバッファ内文字列を検索
		{ 'n',          '<leader>fc', ':Telescope current_buffer_fuzzy_find hidden=true previewer=true theme=get_dropdown<CR>' },
		-- コマンドを検索
		{ 'n',          '<leader>fl', ':Telescope commands hidden=false previewer=false<CR>' },
		-- コマンド履歴
		{ 'n',          '<leader>fH', ':Telescope command_history theme=get_dropdown<CR>' },

		-- toggleterm
		-- 下方,右側,フロートウィンドウのターミナルのトグル
		{ 'n',          '<leader>tt', ':ToggleTerm size=20 direction=horizontal<CR>' },
		{ 'n',          '<leader>tv', ':ToggleTerm size=60 direction=vertical<CR>' },
		{ 'n',          '<leader>tf', ':ToggleTerm direction=float<CR>' },
		-- ノーマルモード時に現在カーソルのある行を,ビジュアルモード時に選択範囲をターミナルに送る
		{ 'n',          '<leader>ts', ':ToggleTermSendCurrentLine<CR>' },
		{ 'v',          '<leader>ts', ':ToggleTermSendVisualLines<CR>' },

		-- hop
		-- 全ウィンドウのすべての文字にラベルを付ける
		{ 'n',          '<leader>h',  ':HopAnywhereMW<CR>' },

		-- avante
		-- チャットバッファをトグル
		{ 'n',          '<leader>cc', ':Avante toggle<CR>' },
		-- プロバイダーを選択
		-- 選択コールバック内でACPクライアントを停止・破棄し,次回リクエストで再接続させる
		{ 'n',          '<leader>ap', switch_avante_provider },
		-- LLMを変更
		{ 'n',          '<leader>aP', ':AvanteModels<CR>' },
		-- チャット内容をクリア
		{ 'n',          '<leader>ar', ':AvanteClear<CR>' },

		-- mini.map
		-- ミニマップをトグル
		{ 'n',          '<leader>mm', ':lua require("mini.map").toggle()<CR>' },

		-- img-clip
		-- クリップボードの画像を貼り付ける
		{ 'n',          '<leader>p',  ':PasteImage<CR>' },
	}

	-- テーブルの内容をループし代入
	for _, kmap in ipairs(kmaps) do
		vim_keymap(kmap[1], kmap[2], kmap[3], kmap[4] or options)
	end
end

-- vscode-neovimから起動した際に真,それ以外で偽
if vim.g.vscode then
	M.setup_vscode()
else
	M.setup_neovim()
end
