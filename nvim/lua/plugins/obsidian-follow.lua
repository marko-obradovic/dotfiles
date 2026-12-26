local M = {}

local vaults = {
	{
		name = "math",
		path = vim.fn.expand("~/Documents/math"),
	},
	{
		name = "lab",
		path = vim.fn.expand("~/Documents/lab"),
	},
	{
		name = "software-dev-notes",
		path = vim.fn.expand("~/Documents/software-dev-notes"),
	},
}

local enabled = true
local debounce_ms = 100
local update_id = 0
local last_uri = nil

-- Encode paths for use in a URI.
local function encode(str)
	return (str:gsub("([^%w%-_%.~/])", function(c)
		return string.format("%%%02X", string.byte(c))
	end))
end

local function sync_cursor()
	local file = vim.api.nvim_buf_get_name(0)

	-- Only track Markdown files.
	if vim.bo.filetype ~= "markdown" then
		return
	end

	if file == "" then
		return
	end

	-- Find which vault the current file belongs to.
	for _, vault in ipairs(vaults) do
		local relative_path = vim.fs.relpath(vault.path, file)

		if relative_path then
			local line = vim.api.nvim_win_get_cursor(0)[1]

			local uri = string.format(
				"obsidian://adv-uri?vault=%s&filepath=%s&line=%d",
				encode(vault.name),
				encode(relative_path),
				line
			)

			if uri == last_uri then
				return
			end

			last_uri = uri

			vim.fn.jobstart({ "xdg-open", uri }, {
				detach = true,
			})

			return
		end
	end
end

local function schedule_sync()
	if not enabled then
		return
	end

	update_id = update_id + 1
	local current_id = update_id

	vim.defer_fn(function()
		if current_id == update_id then
			sync_cursor()
		end
	end, debounce_ms)
end

local group = vim.api.nvim_create_augroup("ObsidianCursorFollow", { clear = true })

vim.api.nvim_create_autocmd({
	"CursorMoved",
	"CursorMovedI",
	"BufEnter",
}, {
	group = group,
	callback = schedule_sync,
})

vim.api.nvim_create_user_command("ObsidianFollowToggle", function()
	enabled = not enabled
	print("Obsidian follow: " .. (enabled and "ON" or "OFF"))
end, {})

return M
