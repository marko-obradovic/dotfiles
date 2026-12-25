# Install Advanced URI
In Obsidian:
    1. Open Settings → Community plugins.
    2. Browse and search for Advanced URI.
    3. Install and enable it.

# Create a lua module

```bash
~/.config/nvim/lua/config/obsidian_follow.lua
```

With this:
```lua
local M = {}

local vault = vim.fn.expand("~/Documents/math")
local vault_name = "math"

local enabled = true
local debounce_ms = 400
local update_id = 0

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

    local relative_path = vim.fs.relpath(vault, file)

    -- Ignore files outside the vault.
    if not relative_path then
        return
    end

    local line = vim.api.nvim_win_get_cursor(0)[1]

    local uri = string.format(
        "obsidian://adv-uri?vault=%s&filepath=%s&line=%d",
        encode(vault_name),
        encode(relative_path),
        line
    )

    vim.fn.jobstart({ "xdg-open", uri }, {
        detach = true,
    })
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

local group = vim.api.nvim_create_augroup(
    "ObsidianCursorFollow",
    { clear = true }
)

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
```

Now it should just work right off the bat.
