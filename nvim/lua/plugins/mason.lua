-- Customize Mason (AstroNvim v7)

---@type LazySpec
return {
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    opts = {
      ensure_installed = {
        "clangd",
        "pyright",
        "rust-analyzer",
        "lua-language-server",
        "tree-sitter-cli",
      },
    },
  },
}
