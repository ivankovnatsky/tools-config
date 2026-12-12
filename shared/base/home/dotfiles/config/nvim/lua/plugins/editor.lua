require("nvim-lastplace").setup({})
require("nvim-autopairs").setup({})
require("illuminate").configure({
  filetypes_denylist = { "Outline", "TelescopePrompt", "alpha", "harpoon", "reason" },
  under_cursor = false,
})
-- kitty-scrollback.nvim would save its term:// buffer into the cwd session,
-- and restoring it later runs "kitty-scrollback.nvim" as a shell command.
require("auto-session").setup({ enabled = vim.env.KITTY_SCROLLBACK_NVIM ~= "true" })
if vim.fn.executable("gh") == 1 then
  require("octo").setup({})
end
require("obsidian").setup({
  frontmatter = { enabled = false },
  legacy_commands = false,
  ui = { enable = false },
  workspaces = { { name = "Notes", path = "~/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notes" } },
})
