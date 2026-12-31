-- avante.lua
-- Neovim >= 0.11.0

if vim.g.vscode then return end

-- 環境変数からプロバイダ名,Hermesのホスト名を取得
local provider_name = vim.env.AVANTE_PROVIDER
local hermes_server = vim.env.HERMES_SERVER

-- 変数の値がなければエラー通知
if not provider_name then
	vim.notify("AVANTE_PROVIDER environment variable is not set", vim.log.levels.ERROR)
	return
else
	-- 起動時に変数の値を通知
	vim.notify("provider: " .. provider_name, vim.log.levels.INFO)
end

-- カスタムプロンプトを読み込み
local shortcuts = require("plugins.avante_shortcuts")

require('avante').setup {

	-- デフォルトのプロバイダ
	provider = provider_name,
	---@alias Mode "agentic" | "legacy"
	---@type Mode
	mode = "agentic",

	acp_providers = {

		["hermes-remote"] = {
			command = "ssh",
			args = {
				hermes_server,
				"hermes",
				"acp",
			},
		},

		["grok"] = {
			command = "grok",
			args = {
				"agent",
				"stdio",
			},
		},

		-- ======= 注意 ======
		-- `.dsh/profiles/acp/cordis.patch.yml`で`- id: acp`を定義しておく
		["dsh"] = {
			command = "dsh",
			args = {
				"--profile",
				"acp"
			},
		},
	},

	-- 各種自動設定
	behaviour = {
		auto_suggestions = false,
		auto_set_highlight_group = true,
		auto_set_keymaps = true,
		minimize_diff = true,
		auto_apply_diff_after_generation = false,
	},

	config = {
		-- 検索エンジン
		web_search_engine = {
			provider = "tavily",
			proxy = nil,
		}
	},

	windows = {
		width = 37,
		input = {
			prefix = "> ",
			height = 17,
		},
		ask = {
			start_insert = false,
			border = "rounded"
		},
	},

	suggestion = {
		debounce = 800,
	},

	selection = {
		enabled = false,
	},

	selector = {
		provider = "fzf_lua",
	},

	shortcuts = shortcuts,
}
