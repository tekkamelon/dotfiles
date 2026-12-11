-- avante_pi_history.lua

-- ACP の一部プロバイダは rawInput/rawOutput を Lua の userdata として返す。
-- v0.0.29 の履歴レンダラはこれらを table として直接参照するため、
-- 表示時だけ非 table の値を隠して履歴全体を描画できるようにする。

local M = {}

local function sanitize_value(value, seen)
	-- vim.json.decode は空オブジェクト `{}` を userdata (vim.empty_dict()) で返す.
	-- pi-acp は rawInput/rawOutput に `{}` を送るため, avante 側の
	-- `update.rawInput.description` 等の table アクセスで
	-- `attempt to index field 'rawInput' (a userdata value)` となる. 再帰的に table へ戻す.
	if type(value) == "userdata" then return {} end
	if type(value) ~= "table" then return value end
	seen = seen or {}
	if seen[value] then return seen[value] end
	local copy = value
	-- History.Message 等のメタテーブル付きは触らない (params/update の plain table のみ複製)
	if getmetatable(copy) == nil then
		copy = {}
		seen[value] = copy
		for k, v in pairs(value) do
			copy[k] = sanitize_value(v, seen)
		end
	else
		seen[value] = copy
	end
	return copy
end

function M.setup()
	-- ACP 受信直後に正規化: llm.lua の add_tool_call_message 到達前に userdata を潰す
	pcall(function()
		local ACPClient = require("avante.libs.acp_client")
		if ACPClient._pi_history_patched then return end
		ACPClient._pi_history_patched = true
		local handle_session_update = ACPClient._handle_session_update
		if handle_session_update then
			function ACPClient:_handle_session_update(params, ...)
				return handle_session_update(self, sanitize_value(params), ...)
			end
		end
		local handle_request_permission = ACPClient._handle_request_permission
		if handle_request_permission then
			function ACPClient:_handle_request_permission(message_id, params, ...)
				return handle_request_permission(self, message_id, sanitize_value(params), ...)
			end
		end
	end)

	local Render = require("avante.history.render")

	-- pi-acp等は新規ファイルの差分で oldText/newText に空配列 [] を送る事がある.
	-- vim.json.decode後は table となるため render.lua の vim.splitで落ちる. 文字列へ正規化する.
	local function coerce_str(value)
		if type(value) == "string" then return value end
		if value == nil or value == vim.NIL then return "" end
		if type(value) == "table" and vim.tbl_isempty(value) then return "" end
		if type(value) == "table" then
			local ok, encoded = pcall(vim.json.encode, value)
			if ok and type(encoded) == "string" then return encoded end
			return ""
		end
		return tostring(value)
	end

	local function sanitize_content_list(list)
		if type(list) ~= "table" then return list end
		for _, item in ipairs(list) do
			if type(item) == "table" and item.type == "diff" then
				if item.oldText ~= nil and type(item.oldText) ~= "string" then
					item.oldText = coerce_str(item.oldText)
				end
				if item.newText ~= nil and type(item.newText) ~= "string" then
					item.newText = coerce_str(item.newText)
				end
			end
		end
		return list
	end

	local get_diff_lines = Render.get_diff_lines
	Render.get_diff_lines = function(old_str, new_str, ...)
		return get_diff_lines(coerce_str(old_str), coerce_str(new_str), ...)
	end

	local function sanitize_message(message)
		if type(message) ~= "table" then return message end
		-- diffのoldText/newTextがtableの場合に正規化 (保存済み履歴も描画時に修復)
		if type(message.acp_tool_call) == "table" then
			sanitize_content_list(message.acp_tool_call.content)
			local raw_output = message.acp_tool_call.rawOutput
			if type(raw_output) == "table" then
				sanitize_content_list(raw_output.content)
				if type(raw_output.metadata) == "table" then sanitize_content_list(raw_output.metadata.preview) end
			end
			local raw_input = message.acp_tool_call.rawInput
			if type(raw_input) == "table" then
				for _, key in ipairs({ "oldString", "newString", "oldText", "newText" }) do
					if raw_input[key] ~= nil and type(raw_input[key]) ~= "string" then
						raw_input[key] = coerce_str(raw_input[key])
					end
				end
			end
		end
		if type(message.acp_tool_call) ~= "table" then return message end

		local raw_input = message.acp_tool_call.rawInput
		local raw_output = message.acp_tool_call.rawOutput
		if (raw_input == nil or type(raw_input) == "table")
			and (raw_output == nil or type(raw_output) == "table") then
			return message
		end

		local sanitized = vim.tbl_extend("force", {}, message)
		sanitized.acp_tool_call = vim.tbl_extend("force", {}, message.acp_tool_call)
		if type(raw_input) ~= "table" then sanitized.acp_tool_call.rawInput = nil end
		if type(raw_output) ~= "table" then sanitized.acp_tool_call.rawOutput = nil end
		return sanitized
	end

	local message_to_lines = Render.message_to_lines
	Render.message_to_lines = function(message, messages, expanded)
		return message_to_lines(sanitize_message(message), messages, expanded)
	end

	local message_to_text = Render.message_to_text
	Render.message_to_text = function(message, messages)
		return message_to_text(sanitize_message(message), messages)
	end
end

return M
