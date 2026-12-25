They way I'm currently using Obsidian and Nvim is to open the file in Nvim in a terminal next to Obsidian, and have obsidian help me see the markdown rendered.

# Install Advanced URI
In Obsidian:
    1. Open Settings → Community plugins.
    2. Browse and search for Advanced URI.
    3. Install and enable it.

`~/.config/nvim/lua/config/obsidian-follow.lua` will allow Obsidian to follow Nvim's cursor movement, so whenever you switch files and lines in Nvim, it will automatically do the same in Obsidian. It uses Advanced URI to do this.
